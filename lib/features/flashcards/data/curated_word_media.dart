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
  static const _timeout = Duration(seconds: 8);
  static const _recheckAfter = Duration(minutes: 30);
  static const _offlineIndexAge = Duration(days: 7);
  final http.Client _client;
  final CuratedMediaCache _cache;
  final _indexes = <bool, (Map<String, dynamic>?, DateTime)>{};
  final _indexLoading = <bool, Future<Map<String, dynamic>?>>{};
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

  Map<String, dynamic>? _parseIndex(Uint8List? bytes) {
    try {
      if (bytes == null) return null;
      final value = jsonDecode(utf8.decode(bytes));
      if (value is Map<String, dynamic> && value['format'] == 1) {
        return value;
      }
    } on Object {
      // A broken index cannot interrupt study, or supersede a verified cache.
    }
    return null;
  }

  Future<Map<String, dynamic>?> _readIndex(bool large) async {
    final id = large ? 'app_media_index_512' : 'app_media_index';
    try {
      final response = await _get('$_root/claude-dev/$_folder/$id.json');
      if (response.statusCode == 200) {
        final bytes = await _body(response, _maxIndex);
        final index = _parseIndex(bytes);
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
    return _parseIndex(await _cache.read(id, _maxIndex, maxAge: _offlineIndexAge, touch: false));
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

  Future<Uint8List?> _picture(Map<String, dynamic> manifest, String key) async {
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
        !RegExp(r'^(?:claude-dev|[0-9a-f]{40})$').hasMatch(ref) ||
        name is! String ||
        !RegExp(r'^deep-focus-vocabulary-webp-[a-z0-9-]{1,80}\.zip$').hasMatch(name) ||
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
      final primary = await _index(false);
      if (primary == null || _isHeld(primary['locale_holds'], key, frontLocale, backLocale)) {
        return null;
      }
      // Large media can never add or restore an item absent from the primary.
      if (primary['items'] is! Map || !(primary['items'] as Map).containsKey(key)) {
        return null;
      }
      if (large) {
        final high = await _index(true);
        if (_isHeld(high?['locale_holds'], key, frontLocale, backLocale)) {
          return null;
        }
        if (high != null) {
          final larger = await _picture(high, key);
          if (larger != null) return larger;
        }
      }
      return await _picture(primary, key);
    } on Object {
      return null;
    }
  }
}

class _BoundedBytes extends ByteConversionSinkBase {
  _BoundedBytes(this.limit);
  final int limit;
  final bytes = BytesBuilder(copy: true);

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
