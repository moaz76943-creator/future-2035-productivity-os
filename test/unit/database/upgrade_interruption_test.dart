import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/database/upgrade_snapshot.dart';
import 'package:sqlite3/sqlite3.dart';

import 'old_schema.dart';

/// The upgrade does not always finish. Android kills apps, batteries die,
/// and Drift does not wrap `onUpgrade` in a transaction by default, so a
/// phone can be left with some steps applied and `user_version` still old.
/// The next launch runs the steps again over that half-migrated file.
///
/// Each test here plants one such interruption exactly as the old build
/// would have left it, then opens the file with today's app and checks the
/// same pass mark as the scale test: nothing lost, nothing changed, and
/// the unfinished work actually finished — a guard that merely avoids
/// throwing while leaving derived values at their defaults is a silent
/// loss wearing a green tick.

String _t(int days) => DateTime.utc(2025).add(Duration(days: days)).toIso8601String();

Future<(Directory, File)> _currentFile(String prefix) async {
  final dir = await Directory.systemTemp.createTemp(prefix);
  addTearDown(() => dir.delete(recursive: true));
  final file = File('${dir.path}/db.sqlite');
  final seed = AppDatabase(NativeDatabase(file));
  await seed.customSelect('SELECT 1').get();
  await seed.close();
  return (dir, file);
}

/// 400 cards as a v5 phone holds them: SM-2 state, review history, no
/// FSRS columns yet.
void _seedV5Cards(Database raw) {
  raw.execute('BEGIN');
  raw.execute(
    "INSERT INTO decks (id, name, color, front_lang, back_lang, created_at, updated_at) "
    "VALUES ('d1', 'Words', 1, 'de', 'ar', '${_t(0)}', '${_t(300)}')",
  );
  const states = ['new', 'learning', 'review', 'relearning'];
  for (var i = 0; i < 400; i++) {
    raw.execute(
      'INSERT INTO flashcards (id, deck_id, front, back, state, ease, interval_days, '
      'repetitions, lapses, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      ['c$i', 'd1', 'كلمة $i', 'Wort $i', states[i % 4], 1300 + (i % 17) * 100, i % 90, i % 20, i % 12, _t(i % 300), _t(300)],
    );
    raw.execute(
      'INSERT INTO card_reviews (id, card_id, reviewed_at, rating, state_before, '
      'interval_before, interval_after, ease_before, ease_after) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      ['r$i', 'c$i', _t(i % 350), 1 + i % 4, states[i % 4], i % 60, i % 90, 2500, 2400],
    );
  }
  raw.execute('COMMIT');
}

int _underived(Database raw) => raw
    .select('''
      SELECT COUNT(*) FROM flashcards WHERE state <> 'new' AND (
        stability <> MAX(interval_days, 0.5) OR
        difficulty <> MIN(10.0, MAX(1.0, 5.0 + (2500 - ease) / 200.0)) OR
        last_review_at IS NOT (SELECT MAX(reviewed_at) FROM card_reviews r
                               WHERE r.card_id = flashcards.id))''')
    .single
    .values
    .first! as int;

void main() {
  test('killed after adding the stability column: derivation still happens', () async {
    final (_, file) = await _currentFile('fos_cut_v6a');
    var raw = sqlite3.open(file.path);
    _seedV5Cards(raw);
    rewindToV5(raw);
    // The old build got exactly one statement into step v6 before dying:
    // the column exists, every value is the default, version still says 5.
    raw.execute('ALTER TABLE flashcards ADD COLUMN stability REAL NOT NULL DEFAULT 0');
    raw.execute('PRAGMA user_version = 5');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    expect(await db.select(db.flashcards).get(), hasLength(400));
    await db.close();

    raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
    expect(_underived(raw), 0,
        reason: 'reviewed cards must not keep stability 0 because a '
            'previous attempt added the column and died');
    raw.close();
  });

  test('killed mid-derivation: finished cards keep theirs, the rest derive', () async {
    final (_, file) = await _currentFile('fos_cut_v6b');
    var raw = sqlite3.open(file.path);
    _seedV5Cards(raw);
    rewindToV5(raw);
    for (final s in [
      'ALTER TABLE flashcards ADD COLUMN stability REAL NOT NULL DEFAULT 0',
      'ALTER TABLE flashcards ADD COLUMN difficulty REAL NOT NULL DEFAULT 0',
      'ALTER TABLE flashcards ADD COLUMN last_review_at TEXT',
      'ALTER TABLE flashcards ADD COLUMN favorite INTEGER NOT NULL DEFAULT 0',
      // Half the reviewed cards already carry real FSRS state, as a
      // later build (or the person, through study) would have written.
      "UPDATE flashcards SET stability = 42.0, difficulty = 3.0, "
          "last_review_at = '${_t(320)}', favorite = 1 "
          "WHERE state <> 'new' AND CAST(substr(id, 2) AS INTEGER) % 2 = 0",
    ]) {
      raw.execute(s);
    }
    raw.execute('PRAGMA user_version = 5');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    await db.customSelect('SELECT 1').get();
    await db.close();

    raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
    final kept = raw.select(
      "SELECT COUNT(*) FROM flashcards WHERE state <> 'new' AND stability = 42.0 "
      "AND difficulty = 3.0 AND last_review_at = '${_t(320)}' AND favorite = 1",
    ).single.values.first;
    expect(kept, 100, reason: 'already-derived state is never recomputed');
    final rest = raw.select('''
      SELECT COUNT(*) FROM flashcards WHERE state <> 'new' AND stability <> 42.0 AND (
        stability <> MAX(interval_days, 0.5) OR
        difficulty <> MIN(10.0, MAX(1.0, 5.0 + (2500 - ease) / 200.0)) OR
        last_review_at IS NOT (SELECT MAX(reviewed_at) FROM card_reviews r
                               WHERE r.card_id = flashcards.id))''').single.values.first;
    expect(rest, 0, reason: 'the unfinished half derives on retry');
    raw.close();
  });

  test('a v1 file already holding later values keeps every one', () async {
    final (_, file) = await _currentFile('fos_cut_v1');
    var raw = sqlite3.open(file.path);
    raw.execute('BEGIN');
    raw.execute(
      "INSERT INTO decks (id, name, color, front_lang, back_lang, content_key, created_at, updated_at) "
      "VALUES ('d1', 'Downloaded', 1, 'de', 'ar', 'de:words', '${_t(0)}', '${_t(300)}')",
    );
    for (var i = 0; i < 500; i++) {
      raw.execute(
        'INSERT INTO flashcards (id, deck_id, front, back, extra, custom, position, '
        'suspended, favorite, content_key, content_version, created_at, updated_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        ['c$i', 'd1', 'كلمة $i', 'Wort $i', 'f.', '{"example":"مثال $i"}', i, i % 9 == 0 ? 1 : 0, i % 6 == 0 ? 1 : 0, 'de:words:W$i', 3, _t(i % 300), _t(300)],
      );
    }
    raw.execute(
      'INSERT INTO learning_progress (language, section, item_id, state, correct, total, updated_at) '
      "VALUES ('de', 'graded_texts', 'T-001', 'done', 4, 5, '${_t(320)}')",
    );
    raw.execute('COMMIT');
    // Only the version number is old; the steps already ran once.
    raw.execute('PRAGMA user_version = 1');
    final columns = columnsOf(raw, ['decks', 'flashcards', 'learning_progress']);
    final before = snapshotTables(raw, columns);
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    await db.customSelect('SELECT 1').get();
    await db.close();

    raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
    expect(snapshotMismatches(before, snapshotTables(raw, columns)), isEmpty,
        reason: 'guards skip what exists; they never reset it to defaults');
    raw.close();
  });

  test('failed upgrade at scale restores, then the retry loses nothing', () async {
    final (dir, file) = await _currentFile('fos_cut_fail');
    var raw = sqlite3.open(file.path);
    raw.execute('BEGIN');
    raw.execute(
      "INSERT INTO decks (id, name, color, created_at, updated_at) "
      "VALUES ('d1', 'Words', 1, '${_t(0)}', '${_t(300)}')",
    );
    for (var i = 0; i < 2000; i++) {
      raw.execute(
        'INSERT INTO flashcards (id, deck_id, front, back, state, ease, interval_days, '
        'created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        ['c$i', 'd1', 'كلمة $i', 'Wort $i', 'review', 2000 + i % 800, i % 90, _t(i % 300), _t(300)],
      );
      raw.execute(
        'INSERT INTO tasks (id, title, created_at, updated_at) VALUES (?, ?, ?, ?)',
        ['t$i', 'مهمة $i', _t(i % 300), _t(300)],
      );
    }
    raw.execute('COMMIT');
    rewindToV1(raw);
    raw.execute('PRAGMA user_version = 1');
    final columns = columnsOf(raw, ['decks', 'flashcards', 'tasks']);
    final before = snapshotTables(raw, columns);
    raw.close();

    final snap = await UpgradeSnapshot.prepare(
      dbFile: file,
      root: dir,
      targetVersion: AppDatabase.currentSchemaVersion,
    );
    expect(snap, isNotNull);
    // The upgrade went wrong and left the file unusable.
    await file.writeAsBytes(List<int>.filled(8192, 7));
    await snap!.restore();

    final db = AppDatabase(NativeDatabase(file));
    expect(await db.select(db.flashcards).get(), hasLength(2000));
    expect(await db.select(db.tasks).get(), hasLength(2000));
    await db.close();

    raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
    expect(snapshotMismatches(before, snapshotTables(raw, columns)), isEmpty);
    expect(raw.select('PRAGMA integrity_check').single.values.single, 'ok');
    raw.close();
  });

  test('rows still in the write-ahead log are in the snapshot', () async {
    final (dir, file) = await _currentFile('fos_cut_wal');
    final writer = sqlite3.open(file.path);
    writer.execute('PRAGMA journal_mode = WAL');
    writer.execute(
      "INSERT INTO tasks (id, title, created_at, updated_at) VALUES ('t1', 'In main', '${_t(0)}', '${_t(0)}')",
    );
    writer.select('PRAGMA wal_checkpoint(TRUNCATE)');
    // A reader whose snapshot predates t2: the checkpoint inside prepare
    // cannot fold t2 into the main file past the reader's mark, so the
    // copy must carry the log itself or restoring it would silently
    // drop t2.
    final reader = sqlite3.open(file.path, mode: OpenMode.readOnly);
    reader.execute('BEGIN');
    reader.select('SELECT COUNT(*) FROM tasks');
    writer.execute(
      "INSERT INTO tasks (id, title, created_at, updated_at) VALUES ('t2', 'Only in WAL', '${_t(0)}', '${_t(0)}')",
    );
    writer.execute('PRAGMA user_version = 9');

    final snap = await UpgradeSnapshot.prepare(
      dbFile: file,
      root: dir,
      targetVersion: AppDatabase.currentSchemaVersion,
    );
    expect(snap, isNotNull);
    reader.execute('ROLLBACK');
    reader.close();
    writer.close();

    // Upgrade fails, main file and log are gone, snapshot goes back.
    await file.writeAsBytes(List<int>.filled(4096, 7));
    for (final suffix in ['-wal', '-shm']) {
      final extra = File('${file.path}$suffix');
      if (extra.existsSync()) await extra.delete();
    }
    await snap!.restore();

    final raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
    final titles = [for (final r in raw.select('SELECT title FROM tasks ORDER BY id')) r['title']];
    expect(titles, ['In main', 'Only in WAL']);
    raw.close();
  });

  test('pruning keeps the newest copies, not the lexically largest names', () async {
    final (dir, file) = await _currentFile('fos_cut_prune');
    final raw = sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 9');
    raw.close();
    final folder = Directory('${dir.path}/pre_upgrade')..createSync(recursive: true);
    // 'db-v9...' sorts after 'db-v13...' as text, so name order would keep
    // the oldest copy and delete a newer one.
    final fakes = {
      'db-v9-to-v14-20260101-000000.bak': DateTime.utc(2026),
      'db-v12-to-v14-20260201-000000.bak': DateTime.utc(2026, 2),
      'db-v13-to-v14-20260301-000000.bak': DateTime.utc(2026, 3),
    };
    for (final e in fakes.entries) {
      File('${folder.path}/${e.key}')
        ..writeAsBytesSync([1, 2, 3])
        ..setLastModifiedSync(e.value);
    }
    final snap = await UpgradeSnapshot.prepare(
      dbFile: file,
      root: dir,
      targetVersion: AppDatabase.currentSchemaVersion,
      now: DateTime.utc(2026, 12, 28),
    );
    await snap!.commit();
    final left = folder.listSync().whereType<File>().map((f) => f.uri.pathSegments.last).toSet();
    expect(left, {
      'db-v13-to-v14-20260301-000000.bak',
      'db-v9-to-v${AppDatabase.currentSchemaVersion}-20261228-000000.bak',
    });
  });

  test('a leftover partial copy does not block the next snapshot', () async {
    final (dir, file) = await _currentFile('fos_cut_part');
    var raw = sqlite3.open(file.path);
    raw.execute(
      "INSERT INTO tasks (id, title, created_at, updated_at) VALUES ('t1', 'Keep me', '${_t(0)}', '${_t(0)}')",
    );
    raw.execute('PRAGMA user_version = 9');
    raw.close();
    // Killed while copying the snapshot, and again while restoring one.
    final folder = Directory('${dir.path}/pre_upgrade')..createSync(recursive: true);
    File('${folder.path}/db-v9-to-v${AppDatabase.currentSchemaVersion}-20261228-120000.bak.part')
        .writeAsBytesSync(List<int>.filled(100, 9));
    File('${file.path}.restoring').writeAsBytesSync(List<int>.filled(100, 9));

    final snap = await UpgradeSnapshot.prepare(
      dbFile: file,
      root: dir,
      targetVersion: AppDatabase.currentSchemaVersion,
      now: DateTime.utc(2026, 12, 28, 12),
    );
    expect(snap, isNotNull);
    expect(snap!.file.lengthSync(), file.lengthSync());
    await file.writeAsBytes(List<int>.filled(4096, 7));
    await snap.restore();
    raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
    expect(raw.select('SELECT title FROM tasks').single['title'], 'Keep me');
    raw.close();
  });
}
