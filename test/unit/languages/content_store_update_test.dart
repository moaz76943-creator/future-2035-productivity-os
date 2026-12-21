import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/time/clock.dart';
import 'package:future_os/features/languages/data/content_store.dart';
import 'package:future_os/features/languages/data/learning_repository.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/domain/content_records.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// T22 and T23 on a test source, never on the real one: the packs are
/// not published, so a live 404 says nothing about this code and must
/// not be read as a fault in it.
///
/// The section under test has two files on purpose. Every earlier test
/// used one, which is how a loop that renamed each file as it arrived
/// passed them all while a dropped connection could still leave verbs
/// half at one content version and half at the next.
void main() {
  late Directory dir;
  late Map<String, List<int>> served;
  late List<String> asked;

  List<int> gz(String id, String text) =>
      gzip.encode(utf8.encode('{"id":"$id","text":"$text"}\n'));

  Future<ContentFile> entryOf(List<int> bytes) async => ContentFile(
    records: 1,
    bytes: bytes.length,
    rawBytes: gzip.decode(bytes).length,
    sha256: (await Sha256().hash(bytes)).bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join(),
  );

  Future<SectionEntry> section(Map<String, List<int>> files) async => SectionEntry(
    section: ContentSection.verbs,
    records: files.length,
    files: {for (final e in files.entries) e.key: await entryOf(e.value)},
  );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('fos_content_update');
    served = {};
    asked = [];
  });
  tearDown(() => dir.delete(recursive: true));

  /// [status] answers everything, [failOn] drops one named file, and
  /// [free] is what the phone reports, -1 for a phone that will not say.
  ContentStore store({int status = 200, String? failOn, int free = -1}) => ContentStore(
    storage: () async => dir,
    freeBytes: () async => free,
    client: MockClient.streaming((request, _) async {
      final name = request.url.pathSegments.last;
      asked.add(name);
      if (failOn != null && name.startsWith(failOn)) {
        throw const SocketException('connection dropped');
      }
      if (status != 200) return http.StreamedResponse(const Stream.empty(), status);
      final body = served[name.replaceAll('.jsonl.gz', '')] ?? const <int>[];
      return http.StreamedResponse(Stream.value(body), 200, contentLength: body.length);
    }),
  );

  Future<(SectionEntry, Map<String, List<int>>)> installed(String tag) async {
    final files = {'verbs_index': gz('i', tag), 'verbs_tier1': gz('t', tag)};
    served = files;
    final entry = await section(files);
    await store().download('de', entry);
    asked.clear();
    return (entry, files);
  }

  Future<List<Object?>> texts(ContentStore s) async => [
    (await s.read('de', 'verbs_index')).single['text'],
    (await s.read('de', 'verbs_tier1')).single['text'],
  ];

  test('T23: a connection dropped mid-update leaves the old version whole', () async {
    final (_, _) = await installed('old');
    // A longer text, so the new files differ in size as well as content:
    // this test is about staging, not about the hash.
    served = {'verbs_index': gz('i', 'new and longer'), 'verbs_tier1': gz('t', 'new and longer')};
    final update = await section(served);
    await expectLater(
      store(failOn: 'verbs_tier1').download('de', update),
      throwsA(
        isA<ContentException>().having((e) => e.failure, 'failure', ContentFailure.network),
      ),
    );
    // The index arrived intact and was verified, and it still did not
    // land: half an update is the state no manifest ever described.
    expect(await texts(store()), ['old', 'old']);
    final leftovers = await Directory('${dir.path}/content_v2/de').list().toList();
    expect(leftovers.where((e) => e.path.endsWith('.tmp')), isEmpty);
  });

  test('T23: only the difference travels, and a same-size fix is a difference', () async {
    final (_, files) = await installed('old');
    // One character swapped for another. The gzip keeps its length, so
    // the old size-only check called this section already downloaded
    // and the correction could never reach anyone.
    // Found, not assumed: which one-character fix keeps the gzip's
    // length is the compressor's business, and the test needs one that
    // does on whatever platform runs it.
    final word = [
      for (var c = 97; c < 123; c++) 'ol${String.fromCharCode(c)}',
    ].firstWhere((w) => w != 'old' && gz('t', w).length == files['verbs_tier1']!.length);
    final fixed = gz('t', word);
    served = {'verbs_index': files['verbs_index']!, 'verbs_tier1': fixed};
    final update = await section(served);
    expect(await store().downloaded('de', update), {'verbs_index'});
    await store().download('de', update);
    expect(asked, ['verbs_tier1.jsonl.gz']); // the unchanged index was not bought again
    expect(await texts(store()), ['old', word]);
  });

  test('T23: a phone without room is told so before any data is spent', () async {
    served = {'verbs_index': gz('i', 'new'), 'verbs_tier1': gz('t', 'new')};
    final entry = await section(served);
    await expectLater(
      store(free: entry.bytes - 1).download('de', entry),
      throwsA(
        isA<ContentException>().having((e) => e.failure, 'failure', ContentFailure.storage),
      ),
    );
    expect(asked, isEmpty);
    expect(await store().filesOnDisk('de'), isEmpty);
    // Exactly enough room is enough, and a phone that will not report
    // its free space is not treated as a full one.
    await store(free: entry.bytes).download('de', entry);
    expect(await store().isComplete('de', entry), isTrue);
  });

  test('T23: the room asked for is the difference, not the section', () async {
    final (_, files) = await installed('old');
    served = {'verbs_index': files['verbs_index']!, 'verbs_tier1': gz('t', 'newer text')};
    final update = await section(served);
    // Less than the whole section, more than the one changed file.
    await store(free: served['verbs_tier1']!.length).download('de', update);
    expect(await texts(store()), ['old', 'newer text']);
  });

  test('T22: 404 with nothing cached is missing, and with a cache it reads', () async {
    await expectLater(
      store(status: 404).manifest(),
      throwsA(
        isA<ContentException>().having((e) => e.failure, 'failure', ContentFailure.missing),
      ),
    );
    // Seed the cache the way a successful day leaves it, then take the
    // index away. The two 404s in the study are separate addresses, and
    // this is the content one; the word-pack media index has no reader
    // left in the app at all.
    final root = Directory('${dir.path}/content_v2')..createSync(recursive: true);
    await File('${root.path}/manifest.json').writeAsString(
      jsonEncode({
        'schema': 'content-v2',
        'version': 7,
        'min_app_version': 1,
        'native_reviewed': false,
        'languages': <String, dynamic>{},
      }),
    );
    expect((await store(status: 404).manifest()).version, 7);
  });

  test('T22: the disk lists its sections with no manifest anywhere', () async {
    await installed('old');
    expect(await store().filesOnDisk('de'), {'verbs_index', 'verbs_tier1'});
    expect(await store().filesOnDisk('fr'), isEmpty);
    expect(await texts(store(status: 404)), ['old', 'old']);
  });

  test('removing a download leaves the card, the progress and the deck', () async {
    final (entry, _) = await installed('old');
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LearningRepository(db, FixedClock(DateTime(2026, 12, 21, 10)));
    final deckId = await repo.deckFor(
      contentCode: 'de',
      section: ContentSection.verbs,
      backCode: 'ar',
      name: 'German verbs',
      frontTag: 'de',
      backTag: 'ar',
      color: 1,
    );
    await repo.addToStudy(
      deckId: deckId,
      key: contentKey(contentCode: 'de', sectionId: 'verbs', itemId: 'V1', backCode: 'ar'),
      front: 'gehen',
      back: 'يذهب',
      contentVersion: 3,
    );
    await repo.record(
      contentCode: 'de',
      section: ContentSection.verbs,
      itemId: 'V1',
      state: 'done',
      correct: 1,
      total: 1,
      contentVersion: 3,
    );
    await store().remove('de', entry);
    expect(await store().filesOnDisk('de'), isEmpty);
    // The confirmation dialog promises exactly this, in 81 languages.
    // It was true by architecture and unproven by any test.
    expect(await db.select(db.flashcards).get(), hasLength(1));
    expect(await db.select(db.learningProgress).get(), hasLength(1));
    expect(await db.select(db.decks).get(), hasLength(1));
  });
}
