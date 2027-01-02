import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart';

import 'old_schema.dart';

/// Schema v11 -> v12 adds `reading_texts`; every existing row survives.
void main() {
  test('upgrading a v11 database adds the reading texts table and keeps old rows', () async {
    final dir = await Directory.systemTemp.createTemp('fos_mig12');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    final seed = AppDatabase(NativeDatabase(file));
    await seed.customSelect('SELECT 1').get();
    await seed.close();
    final raw = sqlite3.open(file.path);
    final now = "'${DateTime.utc(2026, 11).toIso8601String()}'";
    // v11 had none of v12, v13 or v14; dropping reading_texts alone
    // left the learning tables standing on a phone that never had them.
    dropV12AndLaterAdditions(raw);
    raw.execute(
      "INSERT INTO tasks (id, title, created_at, updated_at) VALUES ('t1', 'Old task', $now, $now)",
    );
    raw.execute('PRAGMA user_version = 11');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.tasks).getSingle()).title, 'Old task');
    expect(await db.select(db.readingTexts).get(), isEmpty);
    await db
        .into(db.readingTexts)
        .insert(
          ReadingTextsCompanion.insert(
            id: 'r1',
            createdAt: DateTime.utc(2026, 12),
            updatedAt: DateTime.utc(2026, 12),
          ),
        );
    final row = await db.select(db.readingTexts).getSingle();
    expect(row.position, 0);
    expect(row.bookmarks, '[]');
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'),
      AppDatabase.currentSchemaVersion,
    );
  });
}
