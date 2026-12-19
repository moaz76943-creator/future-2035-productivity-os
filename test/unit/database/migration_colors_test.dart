import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart';

import 'old_schema.dart';

/// Schema v9 -> v10 (tasks.color) -> v11 (goals.color): old rows survive and the
/// new colour is empty (the plain white card).
void main() {
  test('upgrading a v9 database adds the task colour, empty (white card)', () async {
    final dir = await Directory.systemTemp.createTemp('fos_mig10');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    final seed = AppDatabase(NativeDatabase(file));
    await seed.customSelect('SELECT 1').get();
    await seed.close();
    final raw = sqlite3.open(file.path);
    final now = "'${DateTime.utc(2026, 11).toIso8601String()}'";
    dropV12AndLaterAdditions(raw);
    raw.execute('ALTER TABLE tasks DROP COLUMN color');
    raw.execute('ALTER TABLE goals DROP COLUMN color');
    raw.execute(
      "INSERT INTO tasks (id, title, created_at, updated_at) VALUES ('t1', 'Old task', $now, $now)",
    );
    raw.execute('PRAGMA user_version = 9');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final task = await db.select(db.tasks).getSingle();
    expect(task.title, 'Old task');
    expect(task.color, isNull);
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'),
      AppDatabase.currentSchemaVersion,
    );
  });

  test('upgrading a v10 database adds the goal colour, empty (white card)', () async {
    final dir = await Directory.systemTemp.createTemp('fos_mig11');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    final seed = AppDatabase(NativeDatabase(file));
    await seed.customSelect('SELECT 1').get();
    await seed.close();
    final raw = sqlite3.open(file.path);
    final now = "'${DateTime.utc(2026, 11).toIso8601String()}'";
    dropV12AndLaterAdditions(raw);
    raw.execute('ALTER TABLE goals DROP COLUMN color');
    raw.execute(
      "INSERT INTO goals (id, title, period, created_at, updated_at) "
      "VALUES ('g1', 'Old goal', 'weekly', $now, $now)",
    );
    raw.execute('PRAGMA user_version = 10');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final goal = await db.select(db.goals).getSingle();
    expect(goal.title, 'Old goal');
    expect(goal.color, isNull);
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'),
      AppDatabase.currentSchemaVersion,
    );
  });
}
