import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/data/content_store.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Pack-update consistency: a manifest must never describe a mixture,
/// and a broken section must never pass for a missing or complete one.
///
/// The shapes below are the real ones: ms synonyms in the R2 window
/// (`status: error`, a reason, no file), si stories in the freeze
/// (`status: partial`, file present), letters in a Latin-script
/// language (`not_applicable`), and two manifests at version 1 whose
/// files differ.
void main() {
  late Directory dir;
  late Map<String, List<int>> served;
  late List<String> asked;

  List<int> gz(String id, String text) =>
      gzip.encode(utf8.encode('{"id":"$id","text":"$text"}\n'));

  Future<String> shaOf(List<int> bytes) async => (await Sha256().hash(bytes)).bytes
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();

  Future<ContentFile> entryOf(List<int> bytes) async => ContentFile(
    records: 1,
    bytes: bytes.length,
    rawBytes: gzip.decode(bytes).length,
    sha256: await shaOf(bytes),
  );

  Future<SectionEntry> verbs(Map<String, List<int>> files) async => SectionEntry(
    section: ContentSection.verbs,
    records: files.length,
    files: {for (final e in files.entries) e.key: await entryOf(e.value)},
  );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('fos_pack_consistency');
    served = {};
    asked = [];
  });
  tearDown(() => dir.delete(recursive: true));

  ContentStore store({String? failOn}) => ContentStore(
    storage: () async => dir,
    freeBytes: () async => -1,
    client: MockClient.streaming((request, _) async {
      final name = request.url.pathSegments.last;
      asked.add(name);
      if (failOn != null && name.startsWith(failOn)) {
        throw const SocketException('connection dropped');
      }
      final body = served[name.replaceAll('.jsonl.gz', '')] ?? const <int>[];
      return http.StreamedResponse(Stream.value(body), 200, contentLength: body.length);
    }),
  );

  Directory langDir(String code) => Directory('${dir.path}/content_v2/$code');

  Future<List<Object?>> texts(ContentStore s) async => [
    (await s.read('de', 'verbs_index')).single['text'],
    (await s.read('de', 'verbs_tier1')).single['text'],
  ];

  Map<String, dynamic> manifestJson(String wordsSha) => {
    'schema': 'content-v2',
    'version': 1,
    'min_app_version': 1,
    'native_reviewed': false,
    'languages': {
      'ms': {
        '_meta': {'status': 'error'},
        'words': {
          'records': 1,
          'bytes': 10,
          'raw_bytes': 20,
          'sha256': wordsSha,
          'status': 'present',
        },
        'synonyms_antonyms': {'status': 'error', 'reason': 'ValueError: note empty'},
        'letters': {'status': 'not_applicable'},
      },
      'si': {
        '_meta': {'status': 'partial'},
        'stories': {
          'records': 3,
          'bytes': 10,
          'raw_bytes': 20,
          'sha256': wordsSha,
          'status': 'partial',
        },
      },
    },
  };

  test('error and partial sections are carried, not dropped or hidden', () async {
    final sha = await shaOf(gz('w', 'x'));
    final m = ContentManifest.parse(manifestJson(sha));
    final broken = m.of('ms')[ContentSection.synonymsAntonyms];
    expect(broken, isNotNull, reason: 'an error section must not vanish');
    expect(broken!.status, SectionStatus.error);
    expect(broken.statusReason, contains('ValueError'));
    expect(broken.downloadable, isFalse);
    expect(m.of('ms')[ContentSection.letters]!.status, SectionStatus.notApplicable);
    expect(m.of('si')[ContentSection.stories]!.status, SectionStatus.partial);
    expect(m.of('si')[ContentSection.stories]!.downloadable, isTrue);
    expect(m.languageStatus, {'ms': 'error', 'si': 'partial'});
    // The loader refuses it outright instead of installing zero files.
    expect(await store().isComplete('ms', broken), isFalse);
    await expectLater(
      store().download('ms', broken),
      throwsA(isA<ContentException>().having((e) => e.failure, 'f', ContentFailure.missing)),
    );
    expect(asked, isEmpty);
  });

  test('contentId moves when a file does, even at the same version', () async {
    final a = ContentManifest.parse(manifestJson(await shaOf(gz('w', 'one'))));
    final b = ContentManifest.parse(manifestJson(await shaOf(gz('w', 'two'))));
    final again = ContentManifest.parse(manifestJson(await shaOf(gz('w', 'one'))));
    expect(a.version, b.version);
    expect(a.contentId, isNot(b.contentId));
    expect(a.contentId, again.contentId);
  });

  test('a new manifest over old files is incomplete, same size or not', () async {
    final old = {'verbs_index': gz('i', 'old'), 'verbs_tier1': gz('t', 'old')};
    served = old;
    await store().download('de', await verbs(old));
    // Same gzip length, different content: size alone called this done.
    final word = [
      for (var c = 97; c < 123; c++) 'ol${String.fromCharCode(c)}',
    ].firstWhere((w) => w != 'old' && gz('t', w).length == old['verbs_tier1']!.length);
    final update = await verbs({'verbs_index': old['verbs_index']!, 'verbs_tier1': gz('t', word)});
    expect(await store().downloaded('de', update), {'verbs_index'});
    expect(await store().isComplete('de', update), isFalse);
  });

  test('a crash mid-commit rolls forward to one whole version', () async {
    final old = {'verbs_index': gz('i', 'old'), 'verbs_tier1': gz('t', 'old')};
    served = old;
    await store().download('de', await verbs(old));
    // Simulate the crash the journal exists for: the new index already
    // landed, the new tier is still staged, the journal names both.
    final next = {'verbs_index': gz('i', 'new'), 'verbs_tier1': gz('t', 'new')};
    final d = langDir('de');
    await File('${d.path}/verbs_index.jsonl.gz').writeAsBytes(next['verbs_index']!);
    await File('${d.path}/verbs_tier1.jsonl.gz.staged').writeAsBytes(next['verbs_tier1']!);
    await File('${d.path}/.commit.json').writeAsString(
      jsonEncode({
        'files': {
          'verbs_index': await shaOf(next['verbs_index']!),
          'verbs_tier1': await shaOf(next['verbs_tier1']!),
        },
      }),
    );
    final entry = await verbs(next);
    expect(await store().isComplete('de', entry), isTrue);
    expect(await texts(store()), ['new', 'new']);
    expect(await File('${d.path}/.commit.json').exists(), isFalse);
  });

  test('a corrupted staged file is refused, never rolled forward', () async {
    final old = {'verbs_index': gz('i', 'old'), 'verbs_tier1': gz('t', 'old')};
    served = old;
    await store().download('de', await verbs(old));
    final next = {'verbs_index': gz('i', 'new'), 'verbs_tier1': gz('t', 'new')};
    final d = langDir('de');
    // Negative mutation: staged bytes that do not match the journal.
    await File('${d.path}/verbs_tier1.jsonl.gz.staged').writeAsBytes(gz('t', 'tampered'));
    await File('${d.path}/.commit.json').writeAsString(
      jsonEncode({
        'files': {'verbs_tier1': await shaOf(next['verbs_tier1']!)},
      }),
    );
    final entry = await verbs(next);
    expect(await store().isComplete('de', entry), isFalse);
    expect(await texts(store()), ['old', 'old']);
    expect(await File('${d.path}/verbs_tier1.jsonl.gz.staged').exists(), isFalse);
    expect(await File('${d.path}/.commit.json').exists(), isFalse);
  });

  test('an interruption mid-verbs leaves no journal and the old version', () async {
    final old = {'verbs_index': gz('i', 'old'), 'verbs_tier1': gz('t', 'old')};
    served = old;
    await store().download('de', await verbs(old));
    served = {'verbs_index': gz('i', 'newer'), 'verbs_tier1': gz('t', 'newer')};
    await expectLater(
      store(failOn: 'verbs_tier1').download('de', await verbs(served)),
      throwsA(isA<ContentException>()),
    );
    expect(await texts(store()), ['old', 'old']);
    final leftovers = await langDir('de').list().toList();
    expect(leftovers.where((e) => e.path.endsWith('.tmp')), isEmpty);
    expect(leftovers.where((e) => e.path.endsWith('.staged')), isEmpty);
    expect(leftovers.where((e) => e.path.endsWith('.commit.json')), isEmpty);
  });
});
