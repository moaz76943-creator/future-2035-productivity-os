import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/curated_word_media.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _version = '795c4a63a7427146';
const _ref = '795c4a63a7427146fef25bff30fd278e8b5fafd6';
final _small = Uint8List.fromList(ascii.encode('RIFF0000WEBP-small'));
final _large = Uint8List.fromList(ascii.encode('RIFF0000WEBP-large'));
const _fixtures = ['home.items.anchor', 'home.items.uncatalogued'];

Map<String, Object> _manifest(
  Map<String, String> items, {
  String name = 'deep-focus-legacy-dual-256-01.zip',
  int offset = 30,
  String? bucket,
  Uint8List? member,
  String generation = _version,
}) {
  final bytes = (member ?? _small).length;
  return {
    'format': 1,
    if (bucket != null) 'generation': generation,
    if (bucket != null) 'bucket': bucket,
    'items': items,
    'files': {
      for (final id in items.values)
        id: {'archive': 'arc', 'offset': offset, 'length': bytes, 'size': bytes, 'method': 0},
    },
    'archives': {
      'arc': {'ref': _ref, 'name': name, 'bytes': 4000},
    },
    'locale_holds': <String, List<String>>{},
  };
}

http.Response _bytes(Uint8List bytes) => http.Response.bytes(bytes, 206,
  headers: {'content-range': 'bytes 30-${29 + bytes.length}/4000'});

void main() {
  test('30,000 entries use bounded roots and only their requested shards', () async {
    final keys = {
      for (var i = 0; i < 30000; i++)
        'home.items.fixture_${i.toString().padLeft(5, '0')}': 'id-$i',
    };
    final groups = <String, Map<String, String>>{};
    for (final MapEntry(:key, :value) in keys.entries) {
      groups.putIfAbsent(CuratedWordMedia.bucketFor(key), () => {})[key] = value;
    }
    expect(jsonEncode(_manifest(keys)).length, greaterThan(1024 * 1024));
    expect(groups.length, 256);
    final root = jsonEncode({
      'format': 2, 'generation': _version, 'shards': groups.keys.toList(),
    });
    expect(root.length, lessThan(16 * 1024));
    final paths = <String>[];
    final media = CuratedWordMedia(MockClient((request) async {
      final name = request.url.pathSegments.last;
      paths.add(name);
      if (name == 'app_media_index.json' || name == 'app_media_index_512.json') {
        return http.Response(root, 200);
      }
      if (name.endsWith('.json')) {
        final bucket = name.substring(name.length - 7, name.length - 5);
        final zoom = name.startsWith('app_media_index_512-');
        final items = groups[bucket]!;
        expect(items.length, lessThanOrEqualTo(512));
        final body = jsonEncode(_manifest(items,
          bucket: bucket, member: zoom ? _large : _small,
          name: 'deep-focus-legacy-dual-${zoom ? 512 : 256}-01.zip',
        ));
        expect(body.length, lessThan(256 * 1024));
        return http.Response(body, 200);
      }
      return _bytes(name.contains('512') ? _large : _small);
    }));
    final key = keys.keys.last;
    final bucket = CuratedWordMedia.bucketFor(key);
    expect(await media.imageFor(key, frontLocale: 'ar', backLocale: 'de'), _small);
    expect(paths, [
      'app_media_index.json',
      'app_media_index-$_version-$bucket.json',
      'deep-focus-legacy-dual-256-01.zip',
    ]);
    expect(await media.imageFor(key, frontLocale: 'en', backLocale: 'ar', large: true), _large);
    expect(paths.skip(3), [
      'app_media_index_512.json',
      'app_media_index_512-$_version-$bucket.json',
      'deep-focus-legacy-dual-512-01.zip',
    ]);
    final other = keys.keys.firstWhere((k) => CuratedWordMedia.bucketFor(k) != bucket);
    expect(await media.imageFor(other), _small);
    expect(paths.length, 8);
  });

  test('invalid paths, unrelated filenames, wrong scale and invalid ZIP ranges do not fetch', () async {
    for (final (name, offset) in [
      ('../deep-focus-legacy-dual-256-01.zip', 30),
      ('deep-focus-dfs-approved-20261222-256.zip?x=y', 30),
      ('deep-focus-legacy-dual-256-001.zip', 30),
      ('another-project.zip', 30),
      ('deep-focus-legacy-dual-512-01.zip', 30),
      ('deep-focus-dfs-approved-20261222-256.zip', 3996),
      ('deep-focus-legacy-dual-256-01.zip', 0),
    ]) {
      var calls = 0;
      final media = CuratedWordMedia(MockClient((request) async {
        calls++;
        return http.Response(jsonEncode(_manifest({_fixtures.first: 'pic'},
          name: name, offset: offset)), 200);
      }));
      expect(await media.imageFor(_fixtures.first), isNull, reason: name);
      expect(calls, 1, reason: name);
    }
  });

  test('a shard from another generation or physical bucket cannot fetch media', () async {
    final key = _fixtures.first;
    final bucket = CuratedWordMedia.bucketFor(key);
    final anotherBucket = bucket == '00' ? '01' : '00';
    for (final (version, slot) in [('1122334455667788', bucket), (_version, anotherBucket)]) {
      var calls = 0;
      final media = CuratedWordMedia(MockClient((request) async {
        calls++;
        if (calls == 1) {
          return http.Response(jsonEncode({'format': 2, 'generation': _version, 'shards': [bucket]}), 200);
        }
        return http.Response(jsonEncode(_manifest({key: 'pic'},
          generation: version, bucket: slot)), 200);
      }));
      expect(await media.imageFor(key), isNull);
      expect(calls, 2);
    }
  });

  test('oversized shard is refused even when the requested key is present', () async {
    final key = _fixtures.first;
    final bucket = CuratedWordMedia.bucketFor(key);
    var calls = 0;
    final media = CuratedWordMedia(MockClient((request) async {
      calls++;
      if (calls == 1) {
        return http.Response(jsonEncode({'format': 2, 'generation': _version, 'shards': [bucket]}), 200);
      }
      return http.Response(jsonEncode({
        ..._manifest({key: 'pic'}, bucket: bucket), 'padding': 'x' * (256 * 1024),
      }), 200);
    }));
    expect(await media.imageFor(key), isNull);
    expect(calls, 2);
  });
}
