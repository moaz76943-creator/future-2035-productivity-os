import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart';

/// Schema v12 -> v13 gives downloaded content an identity and progress a
/// table. Every deck, card and review a person already had survives, with
/// '' and 0 where the new columns are, because that is the truth about
/// where those rows came from.
void main() {
  test('upgrading a v12 database keeps decks, cards and reviews', () async {
    final dir = await Directory.systemTemp.createTemp('fos_mig13');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    final seed = AppDatabase(NativeDatabase(file));
    await seed.customSelect('SELECT 1').get();
    await seed.close();

    final raw = sqlite3.open(file.path);
    final now = "'${DateTime.utc(2026, 11).toIso8601String()}'";
    // Back to v12 exactly: the indexes first, then what they index.
    for (final s in [
      'DROP INDEX IF EXISTS idx_cards_content',
      'DROP INDEX IF EXISTS idx_decks_content',
      'DROP INDEX IF EXISTS idx_learning_section',
      'DROP INDEX IF EXISTS idx_content_srs_due',
      'DROP INDEX IF EXISTS idx_content_reviews_at',
      'DROP TABLE learning_progress',
      'DROP TABLE content_review_states',
      'DROP TABLE content_review_logs',
      'ALTER TABLE flashcards DROP COLUMN content_key',
      'ALTER TABLE flashcards DROP COLUMN content_version',
      'ALTER TABLE decks DROP COLUMN content_key',
    ]) {
      raw.execute(s);
    }
    raw.execute(
      "INSERT INTO decks (id, name, color, front_lang, back_lang, created_at, updated_at) "
      "VALUES ('d1', 'My own deck', 1, 'de', 'ar', $now, $now)",
    );
    raw.execute(
      'INSERT INTO flashcards (id, deck_id, front, back, state, stability, difficulty, '
      "created_at, updated_at) VALUES ('c1', 'd1', 'die Tasse', 'كوب', 'review', 12.5, 5.0, "
      '$now, $now)',
    );
    raw.execute(
      'INSERT INTO card_reviews (id, card_id, reviewed_at, rating, state_before, '
      "interval_before, interval_after, ease_before, ease_after) VALUES "
      "('r1', 'c1', $now, 3, 'review', 9, 13, 2500, 2500)",
    );
    raw.execute('PRAGMA user_version = 12');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final deck = await db.select(db.decks).getSingle();
    expect(deck.name, 'My own deck');
    expect(deck.contentKey, '');
    final card = await db.select(db.flashcards).getSingle();
    expect(card.front, 'die Tasse');
    expect(card.stability, 12.5); // FSRS state is not the migration's to touch
    expect(card.contentKey, '');
    expect(card.contentVersion, 0);
    expect(await db.select(db.cardReviews).get(), hasLength(1));
    expect(await db.select(db.learningProgress).get(), isEmpty);
    expect(await db.select(db.contentReviewStates).get(), isEmpty);
    expect(await db.select(db.contentReviewLogs).get(), isEmpty);

    // The new table takes a row keyed by the content's own identity.
    await db
        .into(db.learningProgress)
        .insert(
          LearningProgressCompanion.insert(
            language: 'pa-Arab-PK',
            section: 'graded_texts',
            itemId: 'T-001',
            updatedAt: DateTime.utc(2026, 12),
          ),
        );
    final row = await db.select(db.learningProgress).getSingle();
    expect(row.state, 'opened');
    expect(row.data, '{}');

    // And the SRS tables take a verb cell and the answer that scheduled it,
    // with the defaults a new item should have.
    await db
        .into(db.contentReviewStates)
        .insert(
          ContentReviewStatesCompanion.insert(
            language: 'de',
            section: 'verbs',
            itemId: 'V0005',
            facet: const Value('imperative|1pl'),
          ),
        );
    final state = await db.select(db.contentReviewStates).getSingle();
    expect(state.state, 'new');
    expect(state.stability, 0);
    expect(state.suspended, isFalse);
    expect(state.dueAt, isNull);
    await db
        .into(db.contentReviewLogs)
        .insert(
          ContentReviewLogsCompanion.insert(
            id: 'l1',
            language: 'de',
            section: 'verbs',
            itemId: 'V0005',
            facet: const Value('imperative|1pl'),
            reviewedAt: DateTime.utc(2026, 12, 18),
            rating: 3,
            stateBefore: 'new',
            intervalBefore: 0,
            intervalAfter: 4,
          ),
        );
    expect((await db.select(db.contentReviewLogs).getSingle()).elapsedMs, isNull);
    // Older backups lack all three tables and restore them empty.
    for (final table in ['learning_progress', 'content_review_states', 'content_review_logs']) {
      expect(AppDatabase.tablesAddedIn[table], 13, reason: table);
    }
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'),
      AppDatabase.currentSchemaVersion,
    );
  });

  test('an interrupted upgrade runs again without complaint', () async {
    // _addColumn and _createTable are guarded, so a v13 file still marked
    // 12 (the app was killed mid-upgrade) must open rather than throw.
    final dir = await Directory.systemTemp.createTemp('fos_mig13b');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    final seed = AppDatabase(NativeDatabase(file));
    await seed.customSelect('SELECT 1').get();
    await seed.close();
    final raw = sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 12');
    raw.close();
    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(await db.select(db.learningProgress).get(), isEmpty);
    expect(await db.select(db.contentReviewStates).get(), isEmpty);
  });
}
