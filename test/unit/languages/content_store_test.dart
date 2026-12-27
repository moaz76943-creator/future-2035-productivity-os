import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/data/content_store.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The loader's promises, each one a thing the old packs got wrong or a
/// thing a learner on mobile data is entitled to.
void main() {
  late Directory dir;
  late List<int> section;
  late Map<String, dynamic> manifest;

  Future<Map<String, dynamic>> fileEntry(List<int> gz, int records) async => {
    'records': records,
    'bytes': gz.length,
    'raw_bytes': gzip.decode(gz).length,
    'sha256': (await Sha256().hash(gz)).bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join(),
  };

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('fos_content');
    section = gzip.encode(
      utf8.encode('{"sentence_id":"S0001","text":"Ich wohne hier."}\n'
          '{"sentence_id":"S0002","text":"Der Zug ist pünktlich."}\n'),
    );
    manifest = {
      'schema': 'content-v2',
      'version': 3,
      'min_app_version': 1,
      'native_reviewed': false,
      'explanation_langs': {
        'sentences': <String>[],
        'common_errors': ['ar'],
      },
      'shared': {'concepts': await fileEntry(section, 2)},
      'languages': {
        'de': {
          'sentences': await fileEntry(section, 2),
          'common_errors': await fileEntry(section, 2),
          'idioms': null,
        },
        'en_GB': {'sentences': await fileEntry(section, 2)},
      },
    };
  });
  tearDown(() => dir.delete(recursive: true));

  ContentStore store({bool offline = false, bool corrupt = false}) => ContentStore(
    storage: () async => dir,
    client: MockClient.streaming((request, _) async {
      if (offline) throw const SocketException('no network');
      final path = request.url.path;
      final body = path.endsWith('manifest.json')
          ? utf8.encode(jsonEncode(manifest))
          : corrupt
          ? ([...section]..[10] = section[10] ^ 0xFF)
          : section;
      return http.StreamedResponse(Stream.value(body), 200, contentLength: body.length);
    }),
  );

  test('the manifest says what a section costs before it is downloaded', () async {
    final m = await store().manifest();
    expect(m.version, 3);
    expect(m.nativeReviewed, isFalse);
    expect(m.of('de')[ContentSection.sentences]!.records, 2);
    expect(m.of('de').containsKey(ContentSection.idioms), isFalse); // absent, not empty
    expect(m.of('en_GB'), isNotEmpty); // a variety is its own language
    expect(m.of('de')[ContentSection.commonErrors]!.explainedIn('ar'), isTrue);
    expect(m.of('de')[ContentSection.commonErrors]!.explainedIn('de'), isFalse);
    expect(m.of('de')[ContentSection.sentences]!.explainedIn('de'), isTrue);
  });

  test('a section downloads, verifies, and reads back offline', () async {
    final s = store();
    final m = await s.manifest();
    final entry = m.of('de')[ContentSection.sentences]!;
    var progress = 0.0;
    await s.download('de', entry, onProgress: (f) => progress = f);
    expect(progress, 1);
    expect(await s.isComplete('de', entry), isTrue);

    final offline = store(offline: true);
    // The manifest comes from the phone, so the section keeps its count.
    expect((await offline.manifest()).of('de')[ContentSection.sentences]!.records, 2);
    final rows = await offline.read('de', 'sentences');
    expect(rows.map((r) => r['sentence_id']), ['S0001', 'S0002']);
  });

  test('a file that did not arrive intact changes nothing', () async {
    final s = store();
    final entry = (await s.manifest()).of('de')[ContentSection.sentences]!;
    await s.download('de', entry);
    final before = await s.read('de', 'sentences');

    final bad = store(corrupt: true);
    await bad.remove('de', entry);
    await expectLater(
      bad.download('de', entry),
      throwsA(
        isA<ContentException>().having((e) => e.failure, 'failure', ContentFailure.checksum),
      ),
    );
    expect(await bad.downloaded('de', entry), isEmpty);
    expect(before, hasLength(2)); // the good copy was only gone because we removed it
  });

  test('nothing is pruned behind the learner\'s back', () async {
    final s = store();
    final m = await s.manifest();
    await s.download('de', m.of('de')[ContentSection.sentences]!);
    await s.download('en_GB', m.of('en_GB')[ContentSection.sentences]!);
    final storage = await s.storageByLanguage();
    expect(storage.keys, containsAll(['de', 'en_GB']));
    await s.remove('de', m.of('de')[ContentSection.sentences]!);
    expect((await s.storageByLanguage()).keys, ['en_GB']);
  });

  test('a section that shipped written pronunciation reads back without it', () async {
    // A builder mistake, checksummed and all: the manifest honestly
    // describes a dirty file. The store must not rewrite the gz, because
    // its size is how completeness is judged, so the reader strips every
    // record instead and no screen or card ever sees the fields.
    section = gzip.encode(
      utf8.encode(
        '{"sentence_id":"S0001","text":"Ich wohne hier.","pron":"/x/",'
        '"cells":[{"pronoun":"ich","form":"wohne","IPA":"x",'
        '"nested":{"Transliteration":"x","reading":"bleibt"}}]}\n'
        '{"sentence_id":"S0002","text":"pronoun","phonetics":{"a":"x"}}\n',
      ),
    );
    (manifest['languages'] as Map)['de'] = {'sentences': await fileEntry(section, 2)};
    final s = store();
    final entry = (await s.manifest()).of('de')[ContentSection.sentences]!;
    await s.download('de', entry);
    expect(await s.isComplete('de', entry), isTrue); // the gz was not rewritten
    final rows = await s.read('de', 'sentences');
    expect(rows, hasLength(2));
    expect(rows[0].containsKey('pron'), isFalse);
    final cell = (rows[0]['cells'] as List).single as Map;
    expect(cell['pronoun'], 'ich'); // a teaching field, not pronunciation
    expect(cell.containsKey('IPA'), isFalse);
    expect((cell['nested'] as Map), {'reading': 'bleibt'});
    expect(rows[1], {'sentence_id': 'S0002', 'text': 'pronoun'});
  });

  test('content that needs a newer app says so', () async {
    manifest['min_app_version'] = 99;
    await expectLater(
      store().manifest(),
      throwsA(
        isA<ContentException>().having(
          (e) => e.failure,
          'failure',
          ContentFailure.needsNewerApp,
        ),
      ),
    );
  });
}
