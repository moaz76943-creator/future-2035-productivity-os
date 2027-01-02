import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart';

import 'old_schema.dart';

/// The upgrade nobody planted: v12 straight to today, in one open.
///
/// `migration_learning_test.dart` covers v13's step and
/// `migration_leech_test.dart` v14's, and both are careful tests. What
/// neither planted is the phone that skipped the v13 build entirely, which
/// is most phones: v13 only ever existed in CI artifacts for a day. That
/// path is different in one load-bearing place. Step 13 creates
/// `content_review_states` from today's generated definition, so the table
/// arrives already carrying v14's `leech_acknowledged_lapses`, and step 14
/// then asks `_addColumn` for a column that is standing right there. The
/// `PRAGMA table_info` guard is the only thing between that phone and an
/// upgrade that throws on launch, and until this file it was covered by
/// reading the code and nodding.
///
/// Three things are asserted here that a nod is not: every seeded row comes
/// back column for column (compared as raw SQLite values, so a column this
/// file forgets to name is still covered), the four tables and three
/// identity columns arrive usable rather than merely present, and a v12
/// file, a v13 file and a fresh install end at the same schema.
///
/// Written 2026-12-19 without packages on the machine, so it was checked
/// statically and its SQL was run against a reconstructed schema in a
/// sandbox. Drift has not run it yet. It should be the first thing run once
/// `pub get` is allowed, before any APK reaches a phone with data on it.

/// Tables this file seeds at v12: the two v13 alters, the review history
/// hanging off them, and shared tables no step should touch at all.
const _seeded = [
  'projects',
  'tasks',
  'decks',
  'flashcards',
  'card_reviews',
  'reading_texts',
  'key_values',
];

Future<File> _currentFile(String prefix) async {
  final dir = await Directory.systemTemp.createTemp(prefix);
  addTearDown(() => dir.delete(recursive: true));
  final file = File('${dir.path}/db.sqlite');
  final seed = AppDatabase(NativeDatabase(file));
  await seed.customSelect('SELECT 1').get();
  await seed.close();
  return file;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('a real v12 database opens at today with every row intact', () async {
    final file = await _currentFile('fos_mig12_14');
    final raw = sqlite3.open(file.path);
    dropV14Additions(raw);
    dropV13Additions(raw);
    seedV12Rows(raw);
    raw.execute('PRAGMA user_version = 12');

    // Prove the plant before trusting the result. The old v12 test kept the
    // treatment log and still called itself exact, so this one checks.
    final planted = schemaOf(file);
    for (final t in [
      'learning_progress',
      'content_review_states',
      'content_review_logs',
      'content_treatment_logs',
    ]) {
      expect(planted, isNot(contains('table $t')), reason: '$t did not exist at v12');
    }
    expect(planted.where((s) => s.startsWith('table ')), hasLength(26));
    expect(schemaColumns(raw, 'decks'), isNot(contains('content_key')));
    expect(schemaColumns(raw, 'flashcards'), isNot(contains('content_key')));
    expect(schemaColumns(raw, 'flashcards'), isNot(contains('content_version')));
    final oldColumns = {for (final t in _seeded) t: schemaColumns(raw, t)};
    final before = {for (final t in _seeded) t: rawRows(raw, t, oldColumns[t]!)};
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    // The open itself is the guard test: step 14 asks for a column step 13
    // has just created, and an unguarded addColumn throws right here.
    final decks = await db.select(db.decks).get();
    expect(decks, hasLength(2));
    final deck = decks.firstWhere((d) => d.id == 'd1');
    expect(deck.name, 'My own deck');
    expect(deck.dailyNewLimit, 12);
    expect(deck.dailyReviewTarget, 80);
    expect(deck.frontLang, 'de');
    expect(deck.contentKey, '', reason: 'a deck a person made came from nowhere else');
    expect(decks.firstWhere((d) => d.id == 'd2').deletedAt, isNotNull);

    final cards = await db.select(db.flashcards).get();
    expect(cards, hasLength(3));
    final card = cards.firstWhere((c) => c.id == 'c1');
    expect(card.front, 'die Tasse');
    expect(card.stability, 12.5);
    expect(card.difficulty, 6.25);
    expect(card.repetitions, 9);
    expect(card.lapses, 2);
    expect(card.favorite, isTrue);
    expect(card.custom, contains('Die Tasse ist warm.'));
    expect(card.contentKey, '');
    expect(card.contentVersion, 0);
    expect(cards.firstWhere((c) => c.id == 'c3').suspended, isTrue);
    expect(await db.select(db.cardReviews).get(), hasLength(1));
    expect((await db.select(db.tasks).getSingle()).priority, 4);
    expect((await db.select(db.readingTexts).getSingle()).furthest, 20);
    expect(await db.readValue('study.streak'), '41');

    // All four tables arrive, empty, and take the rows they exist for.
    expect(await db.select(db.learningProgress).get(), isEmpty);
    expect(await db.select(db.contentReviewStates).get(), isEmpty);
    expect(await db.select(db.contentReviewLogs).get(), isEmpty);
    expect(await db.select(db.contentTreatmentLogs).get(), isEmpty);
    await db
        .into(db.learningProgress)
        .insert(
          LearningProgressCompanion.insert(
            language: 'de',
            section: 'words',
            itemId: 'W1',
            updatedAt: seedT1,
          ),
        );
    await db
        .into(db.contentReviewStates)
        .insert(
          ContentReviewStatesCompanion.insert(
            language: 'de',
            section: 'words',
            itemId: 'W1',
            lapses: const Value(12),
          ),
        );
    final state = await db.select(db.contentReviewStates).getSingle();
    expect(state.leechAcknowledgedLapses, 0, reason: 'the column step 13 created early');
    expect(state.state, 'new');
    await db
        .into(db.contentReviewLogs)
        .insert(
          ContentReviewLogsCompanion.insert(
            id: 'l1',
            language: 'de',
            section: 'words',
            itemId: 'W1',
            reviewedAt: seedT1,
            rating: 3,
            stateBefore: 'new',
            intervalBefore: 0,
            intervalAfter: 4,
          ),
        );
    // The rating check came with the table, not just its columns.
    await expectLater(
      db.customStatement(
        'INSERT INTO content_review_logs (id, language, section, item_id, reviewed_at, rating, '
        "state_before, interval_before, interval_after) VALUES ('l2', 'de', 'words', 'W1', "
        '${sqlTime(seedT1)}, 5, \'new\', 0, 4)',
      ),
      throwsA(anything),
    );
    await db
        .into(db.contentTreatmentLogs)
        .insert(
          ContentTreatmentLogsCompanion.insert(
            id: 'tr1',
            sessionId: 's1',
            language: 'de',
            section: 'words',
            itemId: 'W1',
            lapsesBefore: const Value(12),
            startedAt: seedT1,
          ),
        );
    final treatment = await db.select(db.contentTreatmentLogs).getSingle();
    expect(treatment.result, 'started');
    expect(treatment.finishedAt, isNull, reason: 'an unfinished sitting stays visible');

    // The identity columns are writable, and writing one moves nothing else.
    await db.customStatement(
      "UPDATE flashcards SET content_key = 'de:words:W1', content_version = 3 WHERE id = 'c2'",
    );
    final adopted = (await db.select(db.flashcards).get()).firstWhere((c) => c.id == 'c2');
    expect(adopted.contentKey, 'de:words:W1');
    expect(adopted.contentVersion, 3);
    expect(adopted.front, 'der Löffel');
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'),
      AppDatabase.currentSchemaVersion,
    );
    await db.close();

    // Column for column, as SQLite stored them, for every seeded table.
    final after = sqlite3.open(file.path, mode: OpenMode.readOnly);
    try {
      for (final t in _seeded) {
        expect(rawRows(after, t, oldColumns[t]!), before[t], reason: '$t rows changed');
      }
      final schema = schemaOf(file);
      expect(schema.where((s) => s.startsWith('table ')), hasLength(30));
      for (final i in [
        'idx_cards_content',
        'idx_decks_content',
        'idx_learning_section',
        'idx_content_srs_due',
        'idx_content_reviews_at',
        'idx_content_treatment_at',
      ]) {
        expect(schema.any((s) => s.startsWith('index $i ')), isTrue, reason: i);
      }
    } finally {
      after.close();
    }
  });

  test('a v12 file that already holds v13 values keeps them, not the defaults', () async {
    // The interrupted upgrade, with data in it. The existing interrupted
    // tests open an empty file, which proves the guards do not throw and
    // nothing about whether they preserve. Here the columns and a learning
    // row are already standing while the version still says 12, and only
    // the treatment log is missing, so a guard that reset instead of
    // skipped would be caught.
    final file = await _currentFile('fos_mig12_half');
    final raw = sqlite3.open(file.path);
    raw.execute('DROP INDEX IF EXISTS idx_content_treatment_at');
    raw.execute('DROP TABLE content_treatment_logs');
    raw.execute(
      'INSERT INTO decks (id, name, color, content_key, created_at, updated_at) '
      "VALUES ('d1', 'Downloaded', 1, 'de:words', ${sqlTime(seedT0)}, ${sqlTime(seedT0)})",
    );
    raw.execute(
      'INSERT INTO flashcards (id, deck_id, front, back, state, stability, content_key, '
      "content_version, created_at, updated_at) VALUES ('c1', 'd1', 'die Tasse', 'كوب', "
      "'review', 12.5, 'de:words:W1', 3, ${sqlTime(seedT0)}, ${sqlTime(seedT0)})",
    );
    raw.execute(
      'INSERT INTO learning_progress (language, section, item_id, state, correct, total, '
      "updated_at) VALUES ('de', 'graded_texts', 'T-001', 'done', 4, 5, ${sqlTime(seedT1)})",
    );
    raw.execute(
      'INSERT INTO content_review_states (language, section, item_id, facet, state, lapses, '
      "leech_acknowledged_lapses) VALUES ('de', 'words', 'W1', '', 'review', 12, 12)",
    );
    raw.execute('PRAGMA user_version = 12');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.decks).getSingle()).contentKey, 'de:words');
    final card = await db.select(db.flashcards).getSingle();
    expect(card.contentKey, 'de:words:W1');
    expect(card.contentVersion, 3);
    expect(card.stability, 12.5);
    final progress = await db.select(db.learningProgress).getSingle();
    expect(progress.state, 'done');
    expect(progress.correct, 4);
    final state = await db.select(db.contentReviewStates).getSingle();
    expect(state.leechAcknowledgedLapses, 12, reason: 'treated stays treated');
    expect(await db.select(db.contentTreatmentLogs).get(), isEmpty);
  });

  test('v12, v13 and a fresh install end at the same schema', () async {
    final fresh = await _currentFile('fos_mig_fresh');

    final fromV12 = await _currentFile('fos_mig_from12');
    var raw = sqlite3.open(fromV12.path);
    dropV14Additions(raw);
    dropV13Additions(raw);
    seedV12Rows(raw);
    raw.execute('PRAGMA user_version = 12');
    raw.close();

    final fromV13 = await _currentFile('fos_mig_from13');
    raw = sqlite3.open(fromV13.path);
    dropV14Additions(raw);
    // Populated, because adding a column to an empty table and to a table
    // with somebody's FSRS state in it are not the same operation.
    raw.execute(
      'INSERT INTO content_review_states (language, section, item_id, facet, state, stability, '
      "difficulty, lapses, suspended) VALUES ('de', 'verbs', 'V0005', 'present|1sg', 'review', "
      '12.5, 7.2, 12, 0)',
    );
    raw.execute(
      'INSERT INTO learning_progress (language, section, item_id, state, updated_at) '
      "VALUES ('de', 'words', 'W1', 'done', ${sqlTime(seedT1)})",
    );
    raw.execute('PRAGMA user_version = 13');
    raw.close();

    for (final file in [fromV12, fromV13]) {
      final db = AppDatabase(NativeDatabase(file));
      await db.customSelect('SELECT 1').get();
      expect(
        (await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'),
        AppDatabase.currentSchemaVersion,
      );
      await db.close();
    }

    final expected = schemaOf(fresh);
    expect(expected.where((s) => s.startsWith('table ')), hasLength(30));
    for (final (name, file) in [('v12', fromV12), ('v13', fromV13)]) {
      final got = schemaOf(file);
      // Named differences, because "sets are not equal" helps nobody at
      // the moment this goes red in CI.
      expect(got.difference(expected), isEmpty, reason: '$name has what a fresh install does not');
      expect(expected.difference(got), isEmpty, reason: '$name is missing part of the schema');
    }

    // And the v13 rows are still there, reading as they meant then.
    final db = AppDatabase(NativeDatabase(fromV13));
    addTearDown(db.close);
    final state = await db.select(db.contentReviewStates).getSingle();
    expect(state.lapses, 12);
    expect(state.leechAcknowledgedLapses, 0);
    expect(state.stability, 12.5);
    expect((await db.select(db.learningProgress).getSingle()).state, 'done');
  });
}
