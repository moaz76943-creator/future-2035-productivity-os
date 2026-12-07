import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/database/upgrade_snapshot.dart';
import 'package:sqlite3/sqlite3.dart';

/// An update must never cost the user data: a copy is taken before an upgrade,
/// put back if the upgrade fails, newer data is never touched by an older app,
/// and an upgrade that runs twice changes nothing.
final _now = "'${DateTime.utc(2026, 11).toIso8601String()}'";

Future<(Directory, File)> _oldDb({int version = 9}) async {
  final dir = await Directory.systemTemp.createTemp('fos_safe');
  addTearDown(() => dir.delete(recursive: true));
  final file = File('${dir.path}/db.sqlite');
  final seed = AppDatabase(NativeDatabase(file));
  await seed.customSelect('SELECT 1').get();
  await seed.close();
  final raw = sqlite3.open(file.path);
  raw.execute(
    "INSERT INTO tasks (id, title, created_at, updated_at) VALUES ('t1', 'Keep me', $_now, $_now)",
  );
  raw.execute('PRAGMA user_version = $version');
  raw.close();
  return (dir, file);
}

void main() {
  test('a copy is made before an upgrade and nothing is copied when current', () async {
    final (dir, file) = await _oldDb();
    final snap = await UpgradeSnapshot.prepare(
      dbFile: file,
      root: dir,
      targetVersion: AppDatabase.currentSchemaVersion,
    );
    expect(snap, isNotNull);
    expect(snap!.file.path, contains('db-v9-to-v${AppDatabase.currentSchemaVersion}-'));
    expect(snap.file.lengthSync(), file.lengthSync());

    final raw = sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = ${AppDatabase.currentSchemaVersion}');
    raw.close();
    expect(
      await UpgradeSnapshot.prepare(
        dbFile: file,
        root: dir,
        targetVersion: AppDatabase.currentSchemaVersion,
      ),
      isNull,
      reason: 'already current',
    );
    expect(
      await UpgradeSnapshot.prepare(
        dbFile: File('${dir.path}/none.db'),
        root: dir,
        targetVersion: 11,
      ),
      isNull,
      reason: 'new install',
    );
  });

  test('a failed upgrade puts the original file back and it upgrades fine later', () async {
    final (dir, file) = await _oldDb();
    final snap = await UpgradeSnapshot.prepare(
      dbFile: file,
      root: dir,
      targetVersion: AppDatabase.currentSchemaVersion,
    );
    // The upgrade went wrong and left the file unusable.
    await file.writeAsBytes(List<int>.filled(4096, 7));
    await snap!.restore();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.tasks).getSingle()).title, 'Keep me');
  });

  test('only the newest copies are kept after a successful upgrade', () async {
    final (dir, file) = await _oldDb();
    UpgradeSnapshot? last;
    for (var i = 0; i < 4; i++) {
      last = await UpgradeSnapshot.prepare(
        dbFile: file,
        root: dir,
        targetVersion: 11,
        now: DateTime.utc(2026, 12, 1, 10, i),
      );
    }
    await last!.commit();
    final left = last.file.parent.listSync().whereType<File>().where((f) => f.path.endsWith('.bak'));
    expect(left, hasLength(UpgradeSnapshot.keepCount));
    expect(last.file.existsSync(), isTrue);
  });

  test('data written by a newer app is refused and left untouched', () async {
    final (_, file) = await _oldDb(version: 99);
    final db = AppDatabase(NativeDatabase(file));
    await expectLater(db.select(db.tasks).get(), throwsA(isA<DatabaseNewerThanAppException>()));
    await db.close();
    final raw = sqlite3.open(file.path);
    expect(raw.select('PRAGMA user_version').first.values.first, 99);
    expect(raw.select('SELECT title FROM tasks').single['title'], 'Keep me');
    raw.close();
  });

  test('running the upgrade steps twice changes nothing', () async {
    // Looks like v1 but already has every column (an interrupted earlier run).
    final (_, file) = await _oldDb(version: 1);
    final raw = sqlite3.open(file.path);
    raw.execute("INSERT INTO decks (id, name, color, created_at, updated_at) VALUES ('d', 'D', 1, $_now, $_now)");
    raw.execute(
      "INSERT INTO flashcards (id, deck_id, front, back, state, interval_days, stability, difficulty, created_at, updated_at) "
      "VALUES ('c', 'd', 'a', 'b', 'review', 9, 42.0, 3.0, $_now, $_now)",
    );
    raw.close();
    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final card = await db.select(db.flashcards).getSingle();
    expect(card.stability, 42.0, reason: 'memory state is not recomputed');
    expect(card.difficulty, 3.0);
    expect((await db.select(db.tasks).getSingle()).title, 'Keep me');
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'),
      AppDatabase.currentSchemaVersion,
    );
  });
}
