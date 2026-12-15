import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// Partner languages use the same canonical concept ID and one vetted WebP.
class CuratedWordMedia {
  CuratedWordMedia(this._client);

  static const _root =
      'https://raw.githubusercontent.com/moaz76943-creator/future-2035-productivity-os';
  static const _folder = 'content-packs/vocabulary';
  static const _index = '$_root/claude-dev/$_folder/app_media_index.json';
  static const _maxPack = 4 * 1024 * 1024;
  static const _maxPicture = 200000;
  static const _timeout = Duration(seconds: 12);
  final http.Client _client;
  Map<String, dynamic>? _indexJson;
  Future<Map<String, dynamic>?>? _indexLoading;
  final _archives = <String, Uint8List>{};
  final _loading = <String, Future<Uint8List?>>{};

  Future<Uint8List?> _get(String uri, int max) async {
    final request = http.Request('GET', Uri.parse(uri))
      ..followRedirects = false;
    final res = await _client.send(request).timeout(_timeout);
    if (res.statusCode != 200 || (res.contentLength ?? 0) > max) {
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

  Future<Map<String, dynamic>?> _readIndex() async {
    try {
      final bytes = await _get(_index, 512 * 1024);
      if (bytes == null) return null;
      final value = jsonDecode(utf8.decode(bytes));
      if (value is Map<String, dynamic> && value['format'] == 1)
        return _indexJson = value;
    } on Object {
      // Media is optional; a network or format error must not interrupt study.
    }
    return null;
  }

  Future<Uint8List?> _readPack(String uri, int size) async {
    if (_archives[uri] case final bytes?) {
      _archives.remove(uri);
      _archives[uri] = bytes;
      return bytes;
    }
    return _loading[uri] ??= _downloadPack(uri, size).whenComplete(() {
      _loading.remove(uri);
    });
  }

  Future<Uint8List?> _downloadPack(String uri, int size) async {
    final bytes = await _get(uri, size);
    if (bytes == null || bytes.length != size) return null;
    while (_archives.length >= 2) {
      _archives.remove(_archives.keys.first);
    }
    return _archives[uri] = bytes;
  }

  // The catalogue uses BCP 47 pack tags (some callers use underscores).
  static String _localeTag(String? tag) => (tag ?? '').trim().replaceAll('_', '-').toLowerCase();

  bool _isHeld(Object? policy, String key, String? front, String? back) {
    if (policy == null) return false; // Legacy format-1 index.
    if (policy is! Map) return true;
    final holds = <String>{};
    for (final entry in policy.entries) {
      final locale = entry.key;
      final keys = entry.value;
      if (locale is! String || keys is! List || keys.any((e) => e is! String)) {
        return true; // Invalid safety policy: hide optional media.
      }
      final tag = _localeTag(locale);
      if (tag.isEmpty) return true;
      if (keys.contains(key)) holds.add(tag);
    }
    if (holds.isEmpty) return false;

    for (final locale in [_localeTag(front), _localeTag(back)]) {
      // A missing language cannot establish that a known hold is inapplicable.
      if (locale.isEmpty) return true;
      if (holds.contains(locale) || holds.contains(locale.split('-').first)) {
        return true;
      }
    }
    return false;
  }

  /// The vetted catalog records exact ZIP member data ranges. No archive name,
  /// raw URL, directory path or arbitrary file type is accepted from a card.
  Future<Uint8List?> imageFor(String key, {String? frontLocale, String? backLocale}) async {
    try {
      final manifest =
          _indexJson ??
          await (_indexLoading ??= _readIndex().whenComplete(() {
            _indexLoading = null;
          }));
      if (_isHeld(manifest?['locale_holds'], key, frontLocale, backLocale)) {
        return null;
      }
      final entries = manifest?['items'];
      final files = manifest?['files'];
      final archives = manifest?['archives'];
      if (entries is! Map || files is! Map || archives is! Map) return null;
      final file = files[entries[key]];
      if (file is! Map) return null;
      final pack = archives[file['archive']];
      if (pack is! Map) return null;
      final ref = pack['ref'], name = pack['name'], max = pack['bytes'];
      final offset = file['offset'],
          length = file['length'],
          size = file['size'];
      final method = file['method'];
      if (ref is! String ||
          !RegExp(r'^(?:claude-dev|[0-9a-f]{40})$').hasMatch(ref) ||
          name is! String ||
          !RegExp(r'^deep-focus-vocabulary-webp-[a-z0-9-]+\.zip$')
              .hasMatch(name) ||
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
      final blob = await _readPack('$_root/$ref/$_folder/$name', max);
      if (blob == null) return null;
      final member = Uint8List.sublistView(blob, offset, offset + length);
      final decoded = method == 0
          ? member
          : ZLibDecoder(raw: true).convert(member);
      if (decoded.length != size ||
          ascii.decode(decoded.sublist(0, 4), allowInvalid: true) != 'RIFF' ||
          ascii.decode(decoded.sublist(8, 12), allowInvalid: true) != 'WEBP') {
        return null;
      }
      return Uint8List.fromList(decoded);
    } on Object {
      return null;
    }
  }
}

final curatedWordMediaProvider = Provider<CuratedWordMedia>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return CuratedWordMedia(client);
});

final curatedWordPictureProvider = FutureProvider.autoDispose
    .family<Uint8List?, ({String key, String? front, String? back})>(
      (ref, request) => ref
          .watch(curatedWordMediaProvider)
          .imageFor(request.key, frontLocale: request.front, backLocale: request.back),
    );
