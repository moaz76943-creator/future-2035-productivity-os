import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/features/languages/data/content_srs_repository.dart';
import 'package:sqlite3/sqlite3.dart';

/// Schema v13 -> v14 lets a treated item go back on the path.
///
/// The promise that matters here is narrower than "the rows survive": a state
/// written before the column existed has to read as exactly what it meant
/// then. Twelve lapses and no acknowledgement is a leech under the old rule
/// and under the new one, so nobody's queue changes because the app updated,
/// and no FSRS column moves at all.
void main() {
  test('upgrading a v13 database keeps every state and reads it as before', () async {
    final dir = await Directory.systemTemp.createTemp('fos_mig14');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    final seed = AppDatabase(NativeDatabase(file));
    await seed.customSelect('SELECT 1').get();
    await seed.close();

    final raw = sqlite3.open(file.path);
    final now = "'${DateTime.utc(2026, 12, 18).toIso8601String()}'";
    // Back to v13 exactly: the index, then the table it indexes, then the column.
    for (final s in [
      'DROP INDEX IF EXISTS idx_content_treatment_at',
      'DROP TABLE content_treatment_logs',
      'ALTER TABLE content_review_states DROP COLUMN leech_acknowledged_lapses',
    ]) {
      raw.execute(s);
    }
    raw.execute(
      'INSERT INTO content_review_states (language, section, item_id, facet, state, '
      'stability, difficulty, interval_days, repetitions, lapses, learning_step, '
      "due_at, last_review_at, suspended) VALUES ('de', 'verbs', 'V0005', "
      "'present|1sg', 'review', 12.5, 7.2, 12, 14, 12, 0, $now, $now, 0)",
    );
    raw.execute(
      'INSERT INTO content_review_states (language, section, item_id, facet, state, '
      'stability, difficulty, interval_days, repetitions, lapses, learning_step, '
      "due_at, last_review_at, suspended) VALUES ('de', 'words', 'W1', '', "
      "'review', 40.0, 4.0, 40, 6, 1, 0, $now, $now, 1)",
    );
    raw.execute('PRAGMA user_version = 13');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final rows = await db.select(db.contentReviewStates).get();
    expect(rows, hasLength(2));
    final verb = rows.firstWhere((r) => r.itemId == 'V0005');
    expect(verb.leechAcknowledgedLapses, 0);
    expect(verb.lapses, 12);
    expect(verb.stability, 12.5);
    expect(verb.difficulty, 7.2);
    expect(verb.repetitions, 14);
    expect(verb.facet, 'present|1sg');
    // The old derived rule and the new one agree about this row.
    expect(ContentSrsRepository.stateOf(verb).isLeech, isTrue);
    final word = rows.firstWhere((r) => r.itemId == 'W1');
    expect(word.suspended, isTrue);
    expect(ContentSrsRepository.stateOf(word).isLeech, isFalse);
    expect(await db.select(db.contentTreatmentLogs).get(), isEmpty);
    expect(AppDatabase.tablesAddedIn['content_treatment_logs'], 14);
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'),
      AppDatabase.currentSchemaVersion,
    );
  });

  test('an interrupted v14 upgrade runs again without complaint', () async {
    final dir = await Directory.systemTemp.createTemp('fos_mig14b');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    final seed = AppDatabase(NativeDatabase(file));
    await seed.customSelect('SELECT 1').get();
    await seed.close();
    final raw = sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 13');
    raw.close();
    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(await db.select(db.contentTreatmentLogs).get(), isEmpty);
    expect(await db.select(db.contentReviewStates).get(), isEmpty);
  });
}
