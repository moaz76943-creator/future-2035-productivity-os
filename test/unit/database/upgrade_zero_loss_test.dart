import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/database/upgrade_snapshot.dart';
import 'package:sqlite3/sqlite3.dart';

import 'old_schema.dart';

/// Astra's question, planted at the size it was asked about: a person who
/// has used the app for years — thousands of cards, tasks, habit logs,
/// notes, reviews and progress rows — installs an update. What happens to
/// their data?
///
/// The migration tests beside this file seed a handful of rows per version
/// step, which proves each step's shape and nothing about scale: a step
/// that rewrote ids, truncated text, dropped soft-deleted rows or rounded
/// a real would pass them all. Here the whole old database is snapshotted
/// raw, column for column, before the upgrade and compared after it. The
/// pass mark is exact: zero rows lost, zero ids changed, zero values
/// changed, in every table the old version had. Columns the upgrade adds
/// must arrive at their documented defaults, and the one deliberate
/// transformation (v6 deriving FSRS state from SM-2 data) must match its
/// formula on every reviewed card, not just the seeded example.
///
/// Two starting points: v1, the longest path there is (every step runs),
/// and v13, the newest old phone, because learning progress only exists
/// from v13 and it is the data a learner would grieve most.

/// The 22 tables a v1 phone has. The other eight arrive in later steps
/// and must arrive empty.
const _v1Tables = [
  'projects', 'tasks', 'checklist_items', 'labels', 'task_labels',
  'task_dependencies', 'focus_sessions', 'events', 'notebooks', 'notes',
  'note_tags', 'note_task_links', 'decks', 'flashcards', 'card_reviews',
  'goals', 'goal_entries', 'goal_tasks', 'habits', 'habit_logs',
  'key_values', 'recent_searches',
];

const _v1Counts = {
  'projects': 100, 'tasks': 2000, 'checklist_items': 2000, 'labels': 50,
  'task_labels': 2000, 'task_dependencies': 1000, 'focus_sessions': 1500,
  'events': 800, 'notebooks': 30, 'notes': 1000, 'note_tags': 1500,
  'note_task_links': 500, 'decks': 40, 'flashcards': 4000,
  'card_reviews': 6000, 'goals': 200, 'goal_entries': 1000,
  'goal_tasks': 500, 'habits': 60, 'habit_logs': 3000, 'key_values': 200,
  'recent_searches': 300,
};

String _t(int days, [int minutes = 0]) =>
    DateTime.utc(2025).add(Duration(days: days, minutes: minutes)).toIso8601String();

void _insert(Database raw, String table, List<String> cols, Iterable<List<Object?>> rows) {
  final sql =
      'INSERT INTO $table (${cols.map((c) => '"$c"').join(',')}) '
      'VALUES (${List.filled(cols.length, '?').join(',')})';
  for (final r in rows) {
    raw.execute(sql, r);
  }
}

int _count(Database raw, String sql) => raw.select(sql).single.values.first! as int;

Future<File> _currentFile(String prefix) async {
  final dir = await Directory.systemTemp.createTemp(prefix);
  addTearDown(() => dir.delete(recursive: true));
  final file = File('${dir.path}/db.sqlite');
  final seed = AppDatabase(NativeDatabase(file));
  await seed.customSelect('SELECT 1').get();
  await seed.close();
  return file;
}

/// Years of use, in the columns v1 had. Values are deliberately awkward:
/// Arabic and German text, apostrophes, empty strings, nulls, soft-deleted
/// rows in the trash, fractional and negative amounts, long note bodies.
void _seedV1(Database raw) {
  raw.execute('BEGIN');
  _insert(raw, 'projects', ['id', 'name', 'description', 'color', 'icon', 'goal', 'deadline', 'notes', 'archived', 'deleted_at', 'created_at', 'updated_at'], [
    for (var i = 0; i < 100; i++)
      ['p$i', 'مشروع $i', i.isEven ? '' : "l'objectif $i", i * 7919, 'spark', 'هدف $i', i % 3 == 0 ? null : _t(i), 'ملاحظة $i', i % 5 == 0 ? 1 : 0, i % 7 == 6 ? _t(400 + i) : null, _t(i), _t(300 + i)],
  ]);
  _insert(raw, 'tasks', ['id', 'title', 'description', 'notes', 'project_id', 'parent_id', 'category', 'priority', 'done', 'completed_at', 'start_at', 'due_at', 'due_has_time', 'reminder_at', 'recurrence', 'estimate_minutes', 'sort_order', 'deleted_at', 'created_at', 'updated_at'], [
    for (var i = 0; i < 2000; i++)
      ['t$i', 'مهمة $i — Aufgabe', 'وصف $i', i % 4 == 0 ? '' : 'تفاصيل $i', 'p${i % 100}', i % 5 == 4 ? 't${i - 1}' : null, 'cat${i % 9}', i % 5, i % 3 == 0 ? 1 : 0, i % 3 == 0 ? _t(200 + i % 90) : null, i % 6 == 0 ? null : _t(i % 180), i % 3 == 0 ? null : _t(180 + i % 180, i % 60), i % 2, i % 8 == 0 ? _t(190 + i % 60) : null, i % 10 == 0 ? 'FREQ=WEEKLY' : null, i % 4 == 0 ? null : 15 + i % 240, i, i % 11 == 10 ? _t(420) : null, _t(i % 300), _t(300 + i % 60)],
  ]);
  _insert(raw, 'checklist_items', ['id', 'task_id', 'label', 'done', 'position'], [
    for (var i = 0; i < 2000; i++) ['ci$i', 't${i % 2000}', 'خطوة $i', i % 2, i % 7],
  ]);
  _insert(raw, 'labels', ['id', 'name', 'color'], [
    for (var i = 0; i < 50; i++) ['l$i', 'وسم $i', i * 104729],
  ]);
  _insert(raw, 'task_labels', ['task_id', 'label_id'], [
    for (var i = 0; i < 2000; i++) ['t$i', 'l${i % 50}'],
  ]);
  _insert(raw, 'task_dependencies', ['task_id', 'depends_on_id'], [
    for (var i = 1; i <= 1000; i++) ['t$i', 't${i - 1}'],
  ]);
  _insert(raw, 'focus_sessions', ['id', 'mode', 'phase', 'planned_seconds', 'active_seconds', 'started_at', 'ended_at', 'outcome', 'task_id', 'project_id', 'note'], [
    for (var i = 0; i < 1500; i++)
      ['fs$i', ['pomodoro', 'countdown', 'countup', 'open'][i % 4], i % 5 == 4 ? 'shortBreak' : 'work', i % 4 == 3 ? null : 1500, 600 + i % 3000, _t(i % 360, i % 720), _t(i % 360, 30 + i % 720), i % 6 == 5 ? 'interrupted' : 'completed', i % 3 == 0 ? null : 't${i % 2000}', 'p${i % 100}', i % 4 == 0 ? 'جلسة $i' : ''],
  ]);
  _insert(raw, 'events', ['id', 'title', 'description', 'start_at', 'end_at', 'all_day', 'time_zone', 'kind', 'recurrence', 'reminder_minutes', 'task_id', 'color', 'deleted_at', 'created_at', 'updated_at'], [
    for (var i = 0; i < 800; i++)
      ['e$i', 'حدث $i', '', _t(i % 365, i % 600), _t(i % 365, 60 + i % 600), i % 7 == 0 ? 1 : 0, 'Asia/Amman', 'event', i % 9 == 0 ? 'FREQ=DAILY' : null, i % 3 == 0 ? null : 30, i % 4 == 0 ? 't${i % 2000}' : null, i % 6 == 0 ? null : i * 31, i % 13 == 12 ? _t(430) : null, _t(i % 200), _t(200 + i % 100)],
  ]);
  _insert(raw, 'notebooks', ['id', 'name', 'color', 'created_at'], [
    for (var i = 0; i < 30; i++) ['nb$i', 'دفتر $i', i * 15485863, _t(i)],
  ]);
  _insert(raw, 'notes', ['id', 'title', 'body', 'notebook_id', 'project_id', 'category', 'pinned', 'favorite', 'archived', 'deleted_at', 'created_at', 'updated_at'], [
    for (var i = 0; i < 1000; i++)
      ['n$i', i % 8 == 0 ? '' : 'ملاحظة $i', 'نص طويل $i ${'كلمة ' * (i % 40)}', i % 5 == 0 ? null : 'nb${i % 30}', i % 6 == 0 ? null : 'p${i % 100}', 'cat${i % 7}', i % 9 == 0 ? 1 : 0, i % 7 == 0 ? 1 : 0, i % 12 == 0 ? 1 : 0, i % 11 == 10 ? _t(440) : null, _t(i % 300), _t(300 + i % 90)],
  ]);
  _insert(raw, 'note_tags', ['note_id', 'tag'], [
    for (var i = 0; i < 1500; i++) ['n${i % 1000}', 'tag${i % 30}'],
  ]);
  _insert(raw, 'note_task_links', ['note_id', 'task_id'], [
    for (var i = 0; i < 500; i++) ['n$i', 't${i * 2}'],
  ]);
  _insert(raw, 'decks', ['id', 'name', 'description', 'category', 'color', 'daily_new_limit', 'daily_review_target', 'deleted_at', 'created_at', 'updated_at'], [
    for (var i = 0; i < 40; i++)
      ['d$i', 'مجموعة $i', 'بطاقاتي $i', 'lang', i * 32452843, 5 + i % 30, 20 + i % 80, i % 9 == 8 ? _t(450) : null, _t(i), _t(300 + i)],
  ]);
  const states = ['new', 'learning', 'review', 'relearning'];
  _insert(raw, 'flashcards', ['id', 'deck_id', 'front', 'back', 'tags', 'state', 'ease', 'interval_days', 'repetitions', 'lapses', 'learning_step', 'due_at', 'deleted_at', 'created_at', 'updated_at'], [
    for (var i = 0; i < 4000; i++)
      ['c$i', 'd${i % 40}', 'كلمة $i', 'Wort $i — Straße', i % 3 == 0 ? '' : 'tag${i % 20}', states[i % 4], 1300 + (i % 17) * 100, i % 90, i % 20, i % 12, i % 3, i % 3 == 0 ? null : _t(360 + i % 60), i % 7 == 6 ? _t(460) : null, _t(i % 300), _t(300 + i % 60)],
  ]);
  _insert(raw, 'card_reviews', ['id', 'card_id', 'reviewed_at', 'rating', 'state_before', 'interval_before', 'interval_after', 'ease_before', 'ease_after'], [
    for (var i = 0; i < 6000; i++)
      ['r$i', 'c${i % 4000}', _t(i % 350, i % 600), 1 + i % 4, states[i % 4], i % 60, i % 90, 1300 + (i % 17) * 100, 1300 + ((i + 1) % 17) * 100],
  ]);
  _insert(raw, 'goals', ['id', 'title', 'description', 'period', 'target', 'unit', 'status', 'due_date', 'project_id', 'deleted_at', 'created_at', 'updated_at'], [
    for (var i = 0; i < 200; i++)
      ['g$i', 'هدف $i', '', ['daily', 'weekly', 'monthly', 'longTerm'][i % 4], i * 0.5 + 0.25, 'مرة', ['active', 'paused', 'achieved'][i % 3], i % 4 == 0 ? null : _t(400 + i), i % 5 == 0 ? null : 'p${i % 100}', i % 13 == 12 ? _t(470) : null, _t(i), _t(300 + i % 60)],
  ]);
  _insert(raw, 'goal_entries', ['id', 'goal_id', 'amount', 'at', 'note'], [
    for (var i = 0; i < 1000; i++) ['ge$i', 'g${i % 200}', (i % 41 - 20) / 3, _t(i % 360), i % 5 == 0 ? 'تقدم $i' : ''],
  ]);
  _insert(raw, 'goal_tasks', ['goal_id', 'task_id'], [
    for (var i = 0; i < 500; i++) ['g${i % 200}', 't$i'],
  ]);
  _insert(raw, 'habits', ['id', 'name', 'color', 'icon', 'weekdays', 'target_per_day', 'reminder_minute', 'paused', 'archived', 'created_at', 'updated_at'], [
    for (var i = 0; i < 60; i++)
      ['h$i', 'عادة $i', i * 49979693, 'spark', 1 + i % 127, 1 + i % 5, i % 3 == 0 ? null : (i * 37) % 1440, i % 8 == 0 ? 1 : 0, i % 10 == 0 ? 1 : 0, _t(i), _t(300 + i)],
  ]);
  _insert(raw, 'habit_logs', ['habit_id', 'day', 'count'], [
    for (var h = 0; h < 60; h++)
      for (var d = 0; d < 50; d++)
        ['h$h', 20250000 + (d ~/ 28 + 1) * 100 + (d % 28 + 1), (h + d) % 4],
  ]);
  _insert(raw, 'key_values', ['key', 'value'], [
    ['app.settings', '{"theme":"light","language":"ar"}'],
    ['study.streak', '214'],
    ['return.days', '[20260101,20260102,20260103]'],
    for (var i = 3; i < 200; i++) ['pref.$i', 'قيمة $i ${'x' * (i % 50)}'],
  ]);
  _insert(raw, 'recent_searches', ['query', 'at'], [
    for (var i = 0; i < 300; i++) ['بحث $i', _t(300 + i % 60, i)],
  ]);
  raw.execute('COMMIT');
}

void main() {
  test('a v1 phone with 27780 rows upgrades with zero loss', () async {
    final file = await _currentFile('fos_zero_v1');
    var raw = sqlite3.open(file.path);
    _seedV1(raw);
    rewindToV1(raw);
    raw.execute('PRAGMA user_version = 1');
    // Prove the plant: the old shape, at the promised size, before trusting
    // anything the upgrade then does.
    final planted = schemaOf(file);
    expect(planted.where((s) => s.startsWith('table ')), hasLength(22));
    for (final e in _v1Counts.entries) {
      expect(_count(raw, 'SELECT COUNT(*) FROM ${e.key}'), e.value, reason: e.key);
    }
    final columns = columnsOf(raw, _v1Tables);
    final before = snapshotTables(raw, columns);
    raw.close();

    // The real update path: snapshot first, then open with today's app.
    final snap = await UpgradeSnapshot.prepare(
      dbFile: file,
      root: file.parent,
      targetVersion: AppDatabase.currentSchemaVersion,
    );
    expect(snap, isNotNull);
    final db = AppDatabase(NativeDatabase(file));
    expect(await db.select(db.flashcards).get(), hasLength(4000));
    expect(await db.readValue('study.streak'), '214');
    await db.close();
    await snap!.commit();

    raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
    expect(snapshotMismatches(before, snapshotTables(raw, columns)), isEmpty,
        reason: 'zero rows, ids or values may change');
    expect(raw.select('PRAGMA integrity_check').single.values.single, 'ok');
    expect(raw.select('PRAGMA foreign_key_check'), isEmpty);
    expect(_count(raw, 'PRAGMA user_version'), AppDatabase.currentSchemaVersion);
    // Added columns arrive at their defaults on every one of the old rows.
    expect(_count(raw, "SELECT COUNT(*) FROM flashcards WHERE extra <> '' OR suspended <> 0 "
        "OR favorite <> 0 OR custom <> '' OR position <> 0 OR content_key <> '' "
        'OR content_version <> 0'), 0);
    expect(_count(raw, "SELECT COUNT(*) FROM decks WHERE front_lang <> '' "
        "OR back_lang <> '' OR content_key <> ''"), 0);
    expect(_count(raw, "SELECT COUNT(*) FROM tasks WHERE status <> 'notStarted' "
        'OR archived_at IS NOT NULL OR color IS NOT NULL'), 0);
    expect(_count(raw, 'SELECT COUNT(*) FROM goals WHERE color IS NOT NULL'), 0);
    for (final t in ['milestones', 'card_media', 'note_images', 'reading_texts',
        'learning_progress', 'content_review_states', 'content_review_logs',
        'content_treatment_logs']) {
      expect(_count(raw, 'SELECT COUNT(*) FROM $t'), 0, reason: '$t arrives empty');
    }
    // The one deliberate transformation, exact on all 3000 reviewed cards.
    expect(_count(raw, '''
      SELECT COUNT(*) FROM flashcards WHERE state <> 'new' AND (
        stability <> MAX(interval_days, 0.5) OR
        difficulty <> MIN(10.0, MAX(1.0, 5.0 + (2500 - ease) / 200.0)) OR
        last_review_at IS NOT (SELECT MAX(reviewed_at) FROM card_reviews r
                               WHERE r.card_id = flashcards.id))'''), 0);
    expect(_count(raw, "SELECT COUNT(*) FROM flashcards WHERE state = 'new' AND "
        '(stability <> 0 OR difficulty <> 0 OR last_review_at IS NOT NULL)'), 0);
    raw.close();

    // The pre-upgrade copy is itself the old database, row for row.
    final copy = sqlite3.open(snap.file.path, mode: OpenMode.readOnly);
    expect(snapshotMismatches(before, snapshotTables(copy, columns)), isEmpty);
    copy.close();

    // Opening again (the next launch, and every one after) changes nothing.
    final again = AppDatabase(NativeDatabase(file));
    await again.customSelect('SELECT 1').get();
    await again.close();
    raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
    expect(snapshotMismatches(before, snapshotTables(raw, columns)), isEmpty);
    raw.close();
  });

  test('a v13 phone with learning progress upgrades with zero loss', () async {
    final file = await _currentFile('fos_zero_v13');
    var raw = sqlite3.open(file.path);
    raw.execute('BEGIN');
    _insert(raw, 'decks', ['id', 'name', 'color', 'front_lang', 'back_lang', 'content_key', 'created_at', 'updated_at'], [
      for (var i = 0; i < 20; i++)
        ['d$i', 'مجموعة $i', i, 'de', 'ar', i.isEven ? 'de:words' : '', _t(i), _t(300 + i)],
    ]);
    _insert(raw, 'flashcards', ['id', 'deck_id', 'front', 'back', 'extra', 'position', 'state', 'ease', 'interval_days', 'repetitions', 'lapses', 'due_at', 'suspended', 'stability', 'difficulty', 'last_review_at', 'favorite', 'custom', 'content_key', 'content_version', 'created_at', 'updated_at'], [
      for (var i = 0; i < 2000; i++)
        ['c$i', 'd${i % 20}', 'كلمة $i', 'Wort $i', 'f.', i, 'review', 2000 + i % 800, i % 120, i % 30, i % 15, _t(360 + i % 30), i % 9 == 0 ? 1 : 0, i * 0.375 + 0.5, 1 + (i % 90) / 10, _t(i % 350), i % 6 == 0 ? 1 : 0, '{"example":"مثال $i"}', i.isEven ? 'de:words:W$i' : '', i.isEven ? 3 : 0, _t(i % 300), _t(300 + i % 60)],
    ]);
    _insert(raw, 'card_media', ['id', 'card_id', 'side', 'kind', 'mime', 'name', 'bytes', 'created_at'], [
      for (var i = 0; i < 300; i++)
        ['m$i', 'c${i * 3}', 'front', 'image', 'image/webp', 'img$i.webp', Uint8List.fromList([i % 256, 255 - i % 256, 7, 128]), _t(i % 300)],
    ]);
    _insert(raw, 'notes', ['id', 'title', 'body', 'created_at', 'updated_at'], [
      for (var i = 0; i < 500; i++) ['n$i', 'ملاحظة $i', 'نص $i', _t(i % 300), _t(300 + i % 60)],
    ]);
    _insert(raw, 'note_images', ['id', 'note_id', 'mime', 'bytes', 'created_at'], [
      for (var i = 0; i < 300; i++)
        ['ni$i', 'n${i % 500}', 'image/jpeg', Uint8List.fromList([255, 216, i % 256, 0]), _t(i % 300)],
    ]);
    _insert(raw, 'reading_texts', ['id', 'title', 'body', 'char_count', 'language', 'source', 'position', 'furthest', 'bookmarks', 'chapters', 'loop', 'last_read_at', 'created_at', 'updated_at'], [
      for (var i = 0; i < 500; i++)
        ['x$i', 'نص $i', 'جسم النص $i ${'كلمة ' * (i % 30)}', 100 + i, 'de', 'paste', i % 500, i % 900, '[$i]', '[]', '', _t(300 + i % 60), _t(i % 200), _t(200 + i % 100)],
    ]);
    _insert(raw, 'learning_progress', ['language', 'section', 'item_id', 'state', 'correct', 'total', 'data', 'content_version', 'updated_at'], [
      for (var i = 0; i < 3000; i++)
        ['de', ['words', 'sentences', 'verbs', 'graded_texts'][i % 4], 'item$i', i % 3 == 0 ? 'opened' : 'done', i % 11, 10, '{"pos":$i}', 3, _t(i % 360)],
    ]);
    _insert(raw, 'content_review_states', ['language', 'section', 'item_id', 'facet', 'state', 'stability', 'difficulty', 'interval_days', 'repetitions', 'lapses', 'learning_step', 'due_at', 'last_review_at', 'suspended'], [
      for (var i = 0; i < 3000; i++)
        ['de', 'words', 'W$i', i % 5 == 0 ? 'present|1sg' : '', 'review', i * 0.25 + 0.5, 1 + (i % 90) / 10, i % 180, i % 40, i % 20, 0, _t(360 + i % 60), _t(i % 350), i % 12 == 0 ? 1 : 0],
    ]);
    _insert(raw, 'content_review_logs', ['id', 'language', 'section', 'item_id', 'facet', 'reviewed_at', 'rating', 'state_before', 'interval_before', 'interval_after', 'stability_before', 'stability_after', 'difficulty_before', 'difficulty_after', 'elapsed_ms'], [
      for (var i = 0; i < 4000; i++)
        ['cl$i', 'de', 'words', 'W${i % 3000}', '', _t(i % 360, i % 600), 1 + i % 4, 'review', i % 90, i % 120, i * 0.125, i * 0.25, 5.5, 5.25, i % 7 == 0 ? null : 800 + i % 5000],
    ]);
    _insert(raw, 'tasks', ['id', 'title', 'status', 'color', 'created_at', 'updated_at'], [
      for (var i = 0; i < 1000; i++) ['t$i', 'مهمة $i', i.isEven ? 'inProgress' : 'notStarted', i % 3 == 0 ? null : 4283217368 - i, _t(i % 300), _t(300 + i % 60)],
    ]);
    _insert(raw, 'habits', ['id', 'name', 'color', 'created_at', 'updated_at'], [
      for (var i = 0; i < 30; i++) ['h$i', 'عادة $i', i, _t(i), _t(300 + i)],
    ]);
    _insert(raw, 'habit_logs', ['habit_id', 'day', 'count'], [
      for (var h = 0; h < 30; h++)
        for (var d = 0; d < 50; d++)
          ['h$h', 20250000 + (d ~/ 28 + 1) * 100 + (d % 28 + 1), (h + d) % 3],
    ]);
    _insert(raw, 'key_values', ['key', 'value'], [
      ['app.settings', '{"theme":"light"}'],
      ['study.streak', '214'],
      ['return.days', '[20260101,20260102]'],
    ]);
    raw.execute('COMMIT');
    dropV14Additions(raw);
    raw.execute('PRAGMA user_version = 13');
    const tables = [
      'decks', 'flashcards', 'card_media', 'notes', 'note_images',
      'reading_texts', 'learning_progress', 'content_review_states',
      'content_review_logs', 'tasks', 'habits', 'habit_logs', 'key_values',
    ];
    final columns = columnsOf(raw, tables);
    final before = snapshotTables(raw, columns);
    expect(before['learning_progress'], hasLength(3000));
    expect(before['content_review_states'], hasLength(3000));
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    expect(await db.select(db.learningProgress).get(), hasLength(3000));
    expect(await db.readValue('study.streak'), '214');
    await db.close();

    raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
    expect(snapshotMismatches(before, snapshotTables(raw, columns)), isEmpty,
        reason: 'progress, FSRS state and blobs survive byte for byte');
    expect(raw.select('PRAGMA integrity_check').single.values.single, 'ok');
    expect(raw.select('PRAGMA foreign_key_check'), isEmpty);
    expect(_count(raw, 'SELECT COUNT(*) FROM content_review_states '
        'WHERE leech_acknowledged_lapses <> 0'), 0);
    expect(_count(raw, 'SELECT COUNT(*) FROM content_treatment_logs'), 0);
    raw.close();
  });
}
