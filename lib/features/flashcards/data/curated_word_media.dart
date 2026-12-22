import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'curated_media_cache.dart';

/// Locale pairs share one canonical concept, one member and one cache entry.
class CuratedWordMedia {
  CuratedWordMedia(
    this._client, {
    Future<Directory?> Function()? cacheDirectory,
    int cacheMaxBytes = 50 * 1024 * 1024,
  }) : _cache = CuratedMediaCache(cacheDirectory ?? _noCache, cacheMaxBytes);

  static Future<Directory?> _noCache() async => null;

  static const _root =
      'https://raw.githubusercontent.com/moaz76943-creator/future-2035-productivity-os';
  static const _folder = 'content-packs/vocabulary';
  static const _maxPack = 4 * 1024 * 1024;
  static const _maxPicture = 200000;
  static const _maxIndex = 1024 * 1024;
  static const _maxRoot = 16 * 1024;
  static const _maxShard = 256 * 1024;
  static const _maxShardItems = 512;
  static const _maxMemoryShards = 8;
  static final _archiveRef = RegExp(r'^(?:claude-dev|[0-9a-f]{40})$');
  static final _legacyName = RegExp(r'^deep-focus-vocabulary-webp-[a-z0-9-]{1,80}\.zip$');
  static final _datedName = RegExp(r'^deep-focus-dfs-approved-[0-9]{8}-(256|512)\.zip$');
  static final _dualName = RegExp(r'^deep-focus-legacy-dual-(256|512)-[0-9]{2}\.zip$');
  static final _generation = RegExp(r'^[a-f0-9]{16}$');
  static final _bucket = RegExp(r'^[a-f0-9]{2}$');
  static final _concept = RegExp(r'^[a-z0-9_-]+(?:\.[a-z0-9_-]+){2,5}$');

  static bool _validArchiveName(String name, bool large) {
    if (_legacyName.hasMatch(name)) return true;
    final match = _datedName.firstMatch(name) ?? _dualName.firstMatch(name);
    return match?.group(1) == (large ? '512' : '256');
  }

  /// Low byte of FNV-1a (all canonical keys use ASCII).
  static String bucketFor(String key) {
    var value = 0xc5; // Low byte of the 32-bit offset basis.
    for (final unit in key.codeUnits) {
      value = ((value ^ unit) * 0x93) & 0xff;
    }
    return value.toRadixString(16).padLeft(2, '0');
  }
  static const _timeout = Duration(seconds: 8);
  static const _recheckAfter = Duration(minutes: 30);
  static const _offlineIndexAge = Duration(days: 7);
  final http.Client _client;
  final CuratedMediaCache _cache;
  final _indexes = <bool, (Map<String, dynamic>?, DateTime)>{};
  final _indexLoading = <bool, Future<Map<String, dynamic>?>>{};
  final _shards = <String, Map<String, dynamic>>{};
  final _shardLoading = <String, Future<Map<String, dynamic>?>>{};
  final _archives = <String, Uint8List>{};
  final _loading = <String, Future<Uint8List?>>{};
  final _loadingImages = <String, Future<Uint8List?>>{};

  Future<Uint8List?> _body(http.StreamedResponse res, int max) async {
    if ((res.contentLength ?? 0) > max) {
      await res.stream.listen(null).cancel();
      return null;
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in res.stream.timeout(_timeout)) {
      if (bytes.length + chunk.length > max) return null;
      bytes.add(chunk);
    }
    return bytes.takeBytes();
  }

  Future<http.StreamedResponse> _get(String uri, {String? range}) {
    final request = http.Request('GET', Uri.parse(uri))..followRedirects = false;
    if (range != null) request.headers['Range'] = range;
    return _client.send(request).timeout(_timeout);
  }

  Map<String, dynamic>? _parseIndex(
    Uint8List? bytes, {
    String? generation,
    String? bucket,
  }) {
    try {
      if (bytes == null) return null;
      final value = jsonDecode(utf8.decode(bytes));
      if (value is! Map<String, dynamic>) return null;
      if (value['format'] == 1) {
        if (value['items'] is! Map ||
            value['files'] is! Map ||
            value['archives'] is! Map) {
          return null;
        }
        if (generation != null) {
          final items = value['items'] as Map;
          if (value['generation'] != generation ||
              value['bucket'] != bucket ||
              value['locale_holds'] is! Map ||
              items.length > _maxShardItems ||
              (value['files'] as Map).length > _maxShardItems ||
              (value['archives'] as Map).length > _maxShardItems ||
              !items.keys.every((key) =>
                  key is String && _validKey(key) && bucketFor(key) == bucket)) {
            return null;
          }
        }
        return value;
      }
      if (value['format'] == 2 && generation == null && bytes.length <= _maxRoot) {
        final version = value['generation'];
        final shards = value['shards'];
        if (value.length == 3 &&
            version is String && _generation.hasMatch(version) &&
            shards is List && shards.length <= 256 &&
            shards.every((entry) => entry is String && _bucket.hasMatch(entry)) &&
            shards.toSet().length == shards.length) {
          return value;
        }
      }
    } on Object {
      // A broken index cannot interrupt study, or supersede a verified cache.
    }
    return null;
  }

  static bool _validKey(String key) => key.length <= 160 && _concept.hasMatch(key);

  Future<Map<String, dynamic>?> _readCatalog(
    String id,
    int max, {
    String? generation,
    String? bucket,
    bool cacheFirst = false,
  }) async {
    Map<String, dynamic>? parse(Uint8List? bytes) =>
        _parseIndex(bytes, generation: generation, bucket: bucket);
    Future<Map<String, dynamic>?> cached() async =>
        parse(await _cache.read(id, max, maxAge: _offlineIndexAge, touch: false));
    if (cacheFirst) {
      final disk = await cached();
      if (disk != null) return disk;
    }
    try {
      final response = await _get('$_root/claude-dev/$_folder/$id.json');
      if (response.statusCode == 200) {
        final bytes = await _body(response, max);
        final index = parse(bytes);
        if (index != null) {
          await _cache.write(id, bytes!);
          return index;
        }
      } else {
        await response.stream.listen(null).cancel();
        // An explicit removal must not resurrect old entries while online.
        if (response.statusCode == 404 || response.statusCode == 410) return null;
      }
    } on Object {
      // Offline: briefly reuse a previously verified catalog.
    }
    if (cacheFirst) return null;
    return cached();
  }

  String _indexId(bool large) => large ? 'app_media_index_512' : 'app_media_index';

  Future<Map<String, dynamic>?> _readIndex(bool large) =>
      _readCatalog(_indexId(large), _maxIndex);

  Future<Map<String, dynamic>?> _resolve(
    Map<String, dynamic> index,
    String key,
    bool large,
  ) async {
    if (index['format'] == 1) return index;
    final bucket = bucketFor(key);
    final buckets = index['shards'] as List;
    if (!buckets.contains(bucket)) return null;
    final generation = index['generation'] as String;
    final id = '${_indexId(large)}-$generation-$bucket';
    if (_shards.remove(id) case final cached?) {
      _shards[id] = cached;
      return cached;
    }
    return _shardLoading[id] ??= _readCatalog(
      id,
      _maxShard,
      generation: generation,
      bucket: bucket,
      cacheFirst: true,
    ).then((shard) {
      if (shard == null) return null;
      while (_shards.length >= _maxMemoryShards) {
        _shards.remove(_shards.keys.first);
      }
      return _shards[id] = shard;
    }).whenComplete(() {
      _shardLoading.remove(id);
    });
  }

  Future<Map<String, dynamic>?> _index(bool large) async {
    if (_indexes[large] case (final index, final time)
        when DateTime.now().difference(time) < _recheckAfter) {
      return index;
    }
    return _indexLoading[large] ??= _readIndex(large)
        .then((index) {
          _indexes[large] = (index, DateTime.now());
          return index;
        })
        .whenComplete(() {
          _indexLoading.remove(large);
        });
  }

  Future<Uint8List?> _legacyPack(String uri, int size, http.StreamedResponse response) async {
    final existing = _loading[uri];
    if (existing != null) {
      await response.stream.listen(null).cancel();
      return existing;
    }
    return _loading[uri] = _body(response, size)
        .then((bytes) {
          if (bytes == null || bytes.length != size) return null;
          while (_archives.length >= 2) {
            _archives.remove(_archives.keys.first);
          }
          return _archives[uri] = bytes;
        })
        .whenComplete(() {
          _loading.remove(uri);
        });
  }

  Future<Uint8List?> _member(String uri, int max, int offset, int length) async {
    if (_archives.remove(uri) case final cached?) {
      _archives[uri] = cached;
      return Uint8List.sublistView(cached, offset, offset + length);
    }
    final end = offset + length - 1;
    final response = await _get(uri, range: 'bytes=$offset-$end');
    if (response.statusCode == 206) {
      if (response.headers['content-range'] != 'bytes $offset-$end/$max') {
        await response.stream.listen(null).cancel();
        return null;
      }
      final bytes = await _body(response, length);
      return bytes?.length == length ? bytes : null;
    }
    if (response.statusCode == 200) {
      // Legacy host/proxy that ignores Range. Limit the fallback and never
      // persist the whole ZIP to the device.
      final archive = await _legacyPack(uri, max, response);
      return archive == null ? null : Uint8List.sublistView(archive, offset, offset + length);
    }
    await response.stream.listen(null).cancel();
    return null;
  }

  static String _localeTag(String? tag) => (tag ?? '').trim().replaceAll('_', '-').toLowerCase();

  bool _isHeld(Object? policy, String key, String? front, String? back) {
    if (policy == null) return false;
    if (policy is! Map) return true;
    final holds = <String>{};
    for (final entry in policy.entries) {
      final locale = entry.key;
      final keys = entry.value;
      if (locale is! String || keys is! List || keys.any((e) => e is! String)) {
        return true;
      }
      final tag = _localeTag(locale);
      if (tag.isEmpty) return true;
      if (keys.contains(key)) holds.add(tag);
    }
    if (holds.isEmpty) return false;
    return [_localeTag(front), _localeTag(back)].any(
      (locale) =>
          locale.isEmpty || holds.contains(locale) || holds.contains(locale.split('-').first),
    );
  }

  bool _isWebp(Uint8List? bytes, int size) =>
      bytes != null &&
      bytes.length == size &&
      ascii.decode(bytes.sublist(0, 4), allowInvalid: true) == 'RIFF' &&
      ascii.decode(bytes.sublist(8, 12), allowInvalid: true) == 'WEBP';

  Future<Uint8List?> _picture(
    Map<String, dynamic> manifest, String key, {required bool large}
  ) async {
    final entries = manifest['items'];
    final files = manifest['files'];
    final archives = manifest['archives'];
    if (entries is! Map || files is! Map || archives is! Map) return null;
    final file = files[entries[key]];
    if (file is! Map) return null;
    final pack = archives[file['archive']];
    if (pack is! Map) return null;
    final ref = pack['ref'], name = pack['name'], max = pack['bytes'];
    final offset = file['offset'], length = file['length'], size = file['size'];
    final method = file['method'];
    if (ref is! String ||
        !_archiveRef.hasMatch(ref) ||
        name is! String ||
        !_validArchiveName(name, large) ||
        max is! int ||
        max < 1 ||
        max > _maxPack ||
        offset is! int ||
        offset < 30 ||
        length is! int ||
        length <= 0 ||
        offset + length > max ||
        size is! int ||
        size < 12 ||
        size > _maxPicture ||
        (method != 0 && method != 8)) {
      return null;
    }
    final uri = '$_root/$ref/$_folder/$name';
    final identity = '${ref}_${name}_${max}_${offset}_${length}_${size}_$method';
    return _loadingImages[identity] ??=
        _loadPicture(
          identity,
          uri,
          max,
          offset,
          length,
          size,
          method as int,
          mutableRef: ref == 'claude-dev',
        ).whenComplete(() {
          _loadingImages.remove(identity);
        });
  }

  Future<Uint8List?> _loadPicture(
    String id,
    String uri,
    int max,
    int offset,
    int length,
    int size,
    int method, {
    required bool mutableRef,
  }) async {
    try {
      final cached = await _cache.read(
        id,
        size,
        maxAge: mutableRef ? _recheckAfter : null,
        touch: !mutableRef,
      );
      if (_isWebp(cached, size)) return cached;
      final member = await _member(uri, max, offset, length);
      if (member == null) return null;
      // Bound the decoded size too; do not decompress an unlimited ZIP member.
      final sink = _BoundedBytes(size);
      if (method == 8) {
        final decoder = ZLibDecoder(raw: true).startChunkedConversion(sink);
        const chunk = 256;
        for (var i = 0; i < member.length; i += chunk) {
          final end = i + chunk < member.length ? i + chunk : member.length;
          decoder.addSlice(member, i, end, end == member.length);
        }
      } else {
        sink.add(member);
      }
      final decoded = sink.bytes.takeBytes();
      if (!_isWebp(decoded, size)) return null;
      await _cache.write(id, decoded);
      return decoded;
    } on Object {
      return null;
    }
  }

  Future<Uint8List?> imageFor(
    String key, {
    String? frontLocale,
    String? backLocale,
    bool large = false,
  }) async {
    try {
      if (!_validKey(key)) return null;
      final primaryRoot = await _index(false);
      if (primaryRoot == null) return null;
      final primary = await _resolve(primaryRoot, key, false);
      if (primary == null || _isHeld(primary['locale_holds'], key, frontLocale, backLocale)) {
        return null;
      }
      // Large media can never add or restore an item absent from the primary.
      final primaryItem = (primary['items'] as Map)[key];
      if (primaryItem is! String) return null;
      if (large) {
        final highRoot = await _index(true);
        if (highRoot != null &&
            highRoot['format'] == primaryRoot['format'] &&
            highRoot['generation'] == primaryRoot['generation']) {
          final high = await _resolve(highRoot, key, true);
          if (high != null && (high['items'] as Map)[key] == primaryItem) {
            if (_isHeld(high['locale_holds'], key, frontLocale, backLocale)) {
              return null;
            }
            final larger = await _picture(high, key, large: true);
            if (larger != null) return larger;
          }
        }
      }
      return await _picture(primary, key, large: false);
    } on Object {
      return null;
    }
  }
}

class _BoundedBytes extends ByteConversionSinkBase {
  _BoundedBytes(this.limit);
  final int limit;
  final bytes = BytesBuilder();

  @override
  void add(List<int> chunk) {
    if (bytes.length + chunk.length > limit) throw const FormatException();
    bytes.add(chunk);
  }

  @override
  void close() {}
}

final curatedWordMediaProvider = Provider<CuratedWordMedia>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return CuratedWordMedia(
    client,
    cacheDirectory: () async {
      final base = await getTemporaryDirectory();
      return Directory('${base.path}/approved-study-pictures-v1');
    },
  );
});

typedef CuratedPictureRequest = ({String key, String? front, String? back});

final curatedWordPictureProvider = FutureProvider.autoDispose
    .family<Uint8List?, CuratedPictureRequest>(
      (ref, request) => ref
          .watch(curatedWordMediaProvider)
          .imageFor(request.key, frontLocale: request.front, backLocale: request.back),
    );
