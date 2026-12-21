import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/data/content_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The size on a download button is the size of the tap. The levels file
/// rides along with the first section a language downloads, so its bytes
/// belong in that size until the phone holds exactly the file the
/// manifest describes — and the number is the manifest's, never a
/// constant somebody typed when the packs were smaller.
void main() {
  late Directory dir;
  late List<int> words;
  late List<int> levels;
  late Map<String, dynamic> manifest;

  Future<Map<String, dynamic>> entry(List<int> gz) async => {
    'records': 1,
    'bytes': gz.length,
    'raw_bytes': gzip.decode(gz).length,
    'sha256': (await Sha256().hash(gz)).bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join(),
  };

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('fos_levels_size');
    words = gzip.encode(utf8.encode('{"id":"W00001","value":"Buch"}\n'));
    levels = gzip.encode(
      utf8.encode('{"id":"W00001","section":"words","level":1,"order":1}\n' * 40),
    );
    manifest = {
      'schema': 'content-v2',
      'version': 1,
      'min_app_version': 1,
      'native_reviewed': false,
      'languages': {
        'de': {'words': await entry(words), 'levels': await entry(levels)},
        'ar': {'words': await entry(words)},
      },
    };
  });
  tearDown(() => dir.delete(recursive: true));

  ContentStore store() => ContentStore(
    storage: () async => dir,
    freeBytes: () async => -1,
    client: MockClient.streaming((request, _) async {
      final path = request.url.path;
      final body = path.endsWith('manifest.json')
          ? utf8.encode(jsonEncode(manifest))
          : path.endsWith('levels.jsonl.gz')
          ? levels
          : words;
      return http.StreamedResponse(Stream.value(body), 200, contentLength: body.length);
    }),
  );

  test('missing levels add the manifest bytes, current levels add none', () async {
    final s = store();
    final m = await s.manifest();
    expect(await s.pendingLevelsBytes('de', m), levels.length);
    expect(await s.pendingLevelsBytes('ar', m), 0,
        reason: 'a language without a levels file owes nothing');
    await s.downloadLevels('de', m.levelFiles['de']!);
    expect(await s.pendingLevelsBytes('de', m), 0);
  });

  test('a stale levels file counts again, because the tap replaces it', () async {
    final s = store();
    final m = await s.manifest();
    await s.downloadLevels('de', m.levelFiles['de']!);
    final f = File('${dir.path}/content_v2/de/levels.jsonl.gz');
    await f.writeAsBytes(words); // an older, shorter copy
    expect(await s.pendingLevelsBytes('de', m), levels.length);
  });
}
