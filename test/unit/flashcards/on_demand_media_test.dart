import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/curated_word_media.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const words = 'home.furniture.chair';
const sentence = 'phrases.station.find_platform';
const verb = 'study.verbs_daily.grow';
const pin = '377f67b2fe29670447f22fe942e6dfb7d4b86bb2';
final small = Uint8List.fromList(ascii.encode('RIFF0000WEBP-small'));
final large = Uint8List.fromList(ascii.encode('RIFF0000WEBP-large'));

http.Response manifest(
  Uint8List picture, {
  required bool zoom,
  Iterable<String> keys = const [words, sentence, verb],
  Map<String, List<String>>? holds,
  int? method,
  int? memberLength,
}) => http.Response(
  jsonEncode({
    'format': 1,
    if (holds != null) 'locale_holds': holds,
    'items': {for (final key in keys) key: 'entry'},
    'archives': {
      'a': {
        'ref': pin,
        'name': 'deep-focus-vocabulary-webp-assets-${zoom ? '512' : '256'}.zip',
        'bytes': 4000,
      },
    },
    'files': {
      'entry': {
        'archive': 'a',
        'offset': 100,
        'length': memberLength ?? picture.length,
        'size': picture.length,
        'method': method ?? 0,
      },
    },
  }),
  200,
);

http.Response range(Uint8List picture, {String? invalidRange}) => http.Response.bytes(
  picture,
  206,
  headers: {'content-range': invalidRange ?? 'bytes 100-${99 + picture.length}/4000'},
);

void main() {
  test('word, phrase and verb share their exact catalog member across locales', () async {
    final requested = <http.Request>[];
    final directory = await Directory.systemTemp.createTemp();
    addTearDown(() => directory.delete(recursive: true));
    final media = CuratedWordMedia(
      MockClient((request) async {
        requested.add(request);
        if (request.url.path.endsWith('.json')) return manifest(small, zoom: false);
        expect(request.headers['range'], 'bytes=100-${99 + small.length}');
        return range(small);
      }),
      cacheDirectory: () async => directory,
    );
    for (final key in [words, sentence, verb]) {
      for (final pair in [('ar', 'en'), ('de', 'tr')]) {
        expect(await media.imageFor(key, frontLocale: pair.$1, backLocale: pair.$2), small);
      }
    }
    expect(requested, hasLength(2));
    expect(await media.imageFor('phrases.station.unknown'), isNull);
    expect(requested, hasLength(2));
  });

  test('512 is lazy; missing large entry falls back to the primary', () async {
    final paths = <String>[];
    final media = CuratedWordMedia(
      MockClient((request) async {
        final path = request.url.path;
        paths.add(path);
        if (path.endsWith('index.json')) return manifest(small, zoom: false);
        if (path.endsWith('index_512.json')) {
          return manifest(large, zoom: true, keys: [sentence]);
        }
        return range(path.endsWith('512.zip') ? large : small);
      }),
    );
    expect(await media.imageFor(sentence), small);
    expect(paths.any((p) => p.contains('512')), isFalse);
    expect(await media.imageFor(sentence, large: true), large);
    expect(await media.imageFor(verb, large: true), small);
  });

  test('an ambiguous locale never consults 512 for a primary-held key', () async {
    var calls = 0;
    final media = CuratedWordMedia(
      MockClient((request) async {
        calls++;
        return manifest(
          small,
          zoom: false,
          holds: {
            'de': [sentence],
          },
        );
      }),
    );
    expect(
      await media.imageFor(sentence, frontLocale: 'DE_de', backLocale: 'ar', large: true),
      isNull,
    );
    expect(calls, 1);
  });

  test('network loss after restart reuses only cached approved members', () async {
    final directory = await Directory.systemTemp.createTemp();
    addTearDown(() => directory.delete(recursive: true));
    final online = CuratedWordMedia(
      MockClient(
        (r) async => r.url.path.endsWith('.json')
            ? manifest(small, zoom: false, keys: [words])
            : range(small),
      ),
      cacheDirectory: () async => directory,
    );
    expect(await online.imageFor(words), small);
    final offline = CuratedWordMedia(
      MockClient((_) async => throw const SocketException('Offline')),
      cacheDirectory: () async => directory,
    );
    expect(await offline.imageFor(words), small);
    expect(await offline.imageFor(sentence), isNull);
  });

  test('a malformed HTTP byte range cannot show another picture', () async {
    final media = CuratedWordMedia(
      MockClient(
        (r) async => r.url.path.endsWith('.json')
            ? manifest(small, zoom: false)
            : range(small, invalidRange: 'bytes 101-117/4000'),
      ),
    );
    expect(await media.imageFor(words), isNull);
  });

  test('corrupt ZIP member that expands past its declared size is rejected', () async {
    final compressed = Uint8List.fromList(ZLibEncoder(raw: true).convert(List.filled(120000, 65)));
    final media = CuratedWordMedia(
      MockClient(
        (r) async => r.url.path.endsWith('.json')
            ? manifest(small, zoom: false, method: 8, memberLength: compressed.length)
            : range(compressed),
      ),
    );
    expect(await media.imageFor(words), isNull);
  });

  test('LRU cache obeys a small cap under writes, including its indexes', () async {
    final directory = await Directory.systemTemp.createTemp();
    addTearDown(() => directory.delete(recursive: true));
    const cap = 550;
    final media = CuratedWordMedia(
      MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('index.json')) return manifest(small, zoom: false);
        if (path.endsWith('index_512.json')) return manifest(large, zoom: true);
        return range(path.endsWith('512.zip') ? large : small);
      }),
      cacheDirectory: () async => directory,
      cacheMaxBytes: cap,
    );
    expect(await media.imageFor(words), small);
    expect(await media.imageFor(words, large: true), large);
    final files = await directory.list().where((e) => e is File).cast<File>().toList();
    expect(files, isNotEmpty);
    var used = 0;
    for (final f in files) {
      used += await f.length();
    }
    expect(used, lessThanOrEqualTo(cap));
  });
}
