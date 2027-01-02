import 'dart:io';
import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';

/// Rewinds a database created at today's schema to an older one, one
/// migration at a time and newest first.
///
/// Every migration test builds its old database this way, because there is
/// no historical file to ship, and until 2026-12-19 each test kept its own
/// list of drops. That is exactly how they rotted: v13 and v14 landed, the
/// v12 test still said "back to v12 exactly" while leaving
/// `content_treatment_logs` standing, and every older test kept the reading
/// and learning tables outright. The guards in `onUpgrade` are good enough
/// that all of them still passed, which is the dangerous part — a test that
/// cannot fail is not evidence about a phone with somebody's data on it.
///
/// So the drops live here, in one place, and the next schema version adds
/// its function here and calls it from every older test in the same commit
/// that raises `currentSchemaVersion`. Indexes go before what they index,
/// because SQLite refuses to drop a column an index still names.
///
/// What a rewind is not: the tables that stay are today's definitions, not
/// the DDL a v9 build actually wrote. A rewound file proves the migration
/// steps add the right things to a file shaped like the old schema and keep
/// its rows. It does not prove anything about historical column order or
/// formatting, and nothing here should be read as claiming that.

/// Removes schema v14: the treatment log, its index, and the acknowledged
/// lapse count beside the FSRS columns.
void dropV14Additions(Database raw) {
  for (final s in [
    'DROP INDEX IF EXISTS idx_content_treatment_at',
    'DROP TABLE content_treatment_logs',
    'ALTER TABLE content_review_states DROP COLUMN leech_acknowledged_lapses',
  ]) {
    raw.execute(s);
  }
}

/// Removes schema v13: content identity on decks and cards, learning
/// progress, and the two content SRS tables. Call [dropV14Additions] first,
/// because v14's column lives in a table this drops.
void dropV13Additions(Database raw) {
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
}

/// Removes schema v12: the reading studio texts and their index.
void dropV12Additions(Database raw) {
  raw.execute('DROP INDEX IF EXISTS idx_reading_texts_read');
  raw.execute('DROP TABLE reading_texts');
}

/// Everything after v11, for the tests that start at v11 or older and have
/// no business knowing how many versions came since.
void dropV12AndLaterAdditions(Database raw) {
  dropV14Additions(raw);
  dropV13Additions(raw);
  dropV12Additions(raw);
}

/// Everything after v5, for the scale and interruption tests that start
/// from a phone that last updated before FSRS state existed. The drops
/// mirror `onUpgrade` in reverse: v6 memory state, v7 custom fields and
/// card media, v8 note pictures, v9 card order, v10/v11 colours, then
/// v12 and later above.
void rewindToV5(Database raw) {
  dropV12AndLaterAdditions(raw);
  for (final s in [
    'DROP INDEX IF EXISTS idx_card_media_card',
    'DROP TABLE card_media',
    'DROP INDEX IF EXISTS idx_note_images_note',
    'DROP TABLE note_images',
    'ALTER TABLE flashcards DROP COLUMN stability',
    'ALTER TABLE flashcards DROP COLUMN difficulty',
    'ALTER TABLE flashcards DROP COLUMN last_review_at',
    'ALTER TABLE flashcards DROP COLUMN favorite',
    'ALTER TABLE flashcards DROP COLUMN custom',
    'ALTER TABLE flashcards DROP COLUMN position',
    'ALTER TABLE tasks DROP COLUMN color',
    'ALTER TABLE goals DROP COLUMN color',
  ]) {
    raw.execute(s);
  }
}

/// Everything after v1: [rewindToV5] plus v2 card extras, v3 milestones,
/// v4 task status/archive and v5 suspension/deck languages. What remains
/// is the oldest shape a real phone can still be carrying, which makes it
/// the longest upgrade path there is.
void rewindToV1(Database raw) {
  rewindToV5(raw);
  for (final s in [
    'ALTER TABLE flashcards DROP COLUMN extra',
    'DROP INDEX IF EXISTS idx_milestones_project',
    'DROP TABLE milestones',
    'ALTER TABLE tasks DROP COLUMN status',
    'ALTER TABLE tasks DROP COLUMN archived_at',
    'ALTER TABLE flashcards DROP COLUMN suspended',
    'ALTER TABLE decks DROP COLUMN front_lang',
    'ALTER TABLE decks DROP COLUMN back_lang',
  ]) {
    raw.execute(s);
  }
}

final seedT0 = DateTime.utc(2026, 11, 2, 9, 30);
final seedT1 = DateTime.utc(2026, 12, 1, 18, 15);
String sqlTime(DateTime t) => "'${t.toIso8601String()}'";

List<String> schemaColumns(Database raw, String table) => [
  for (final r in raw.select("PRAGMA table_info('$table')")) r['name']! as String,
];

/// Raw values, in rowid order, for exactly [columns]. Comparing these
/// before and after is what "the migration did not touch your data" means;
/// Drift getters would only cover the columns somebody remembered.
List<List<Object?>> rawRows(Database raw, String table, List<String> columns) {
  final list = columns.map((c) => '"$c"').join(', ');
  return [
    for (final r in raw.select('SELECT $list FROM "$table" ORDER BY rowid'))
      [for (final c in columns) r[c]],
  ];
}

/// The columns each of [tables] has right now. Captured before an upgrade
/// and handed to [snapshotTables] after it, because `ALTER TABLE` appends
/// new columns at the end: comparing by position across an upgrade would
/// report every shifted column as changed data.
Map<String, List<String>> columnsOf(Database raw, Iterable<String> tables) => {
  for (final t in tables) t: schemaColumns(raw, t),
};

/// Every row of the tables in [columns], in exactly those columns, as
/// stored. Blobs are flattened to text so two snapshots compare by value,
/// not by object identity.
Map<String, List<List<Object?>>> snapshotTables(
  Database raw,
  Map<String, List<String>> columns,
) => {
  for (final e in columns.entries)
    e.key: [
      for (final row in rawRows(raw, e.key, e.value))
        [for (final v in row) v is Uint8List ? 'blob:${v.join(',')}' : v],
    ],
};

/// Human-readable first differences between two snapshots, capped so a
/// failure at scale prints a diagnosis instead of ten thousand rows.
/// Empty means zero rows lost, zero ids changed, zero values changed.
List<String> snapshotMismatches(
  Map<String, List<List<Object?>>> before,
  Map<String, List<List<Object?>>> after,
) {
  final out = <String>[];
  for (final t in before.keys) {
    final a = before[t]!;
    final b = after[t] ?? const [];
    if (a.length != b.length) out.add('$t: ${a.length} rows before, ${b.length} after');
    for (var i = 0; i < a.length && i < b.length && out.length < 10; i++) {
      for (var j = 0; j < a[i].length && j < b[i].length; j++) {
        if (a[i][j] != b[i][j]) {
          out.add('$t row $i column $j: ${a[i][j]} -> ${b[i][j]}');
          break;
        }
      }
    }
  }
  return out;
}

void seedV12Rows(Database raw) {
  final a = sqlTime(seedT0);
  final b = sqlTime(seedT1);
  raw.execute(
    "INSERT INTO projects (id, name, description, color, icon, goal, deadline, notes, archived, "
    "created_at, updated_at) VALUES ('p1', 'Thesis', 'Long one', 3, 'book', 'Finish', $b, "
    "'chapter 4', 0, $a, $b)",
  );
  raw.execute(
    'INSERT INTO tasks (id, title, description, notes, project_id, category, priority, done, '
    'status, due_at, due_has_time, estimate_minutes, sort_order, color, created_at, updated_at) '
    "VALUES ('t1', 'Draft chapter', 'd', 'n', 'p1', 'writing', 4, 0, 'inProgress', $b, 1, 90, 7, "
    '4283217368, $a, $b)',
  );
  // Two decks, one of them in the trash: a soft-deleted row is still the
  // user's row, and a migration that quietly cleaned it up would be a loss.
  raw.execute(
    'INSERT INTO decks (id, name, description, category, color, daily_new_limit, '
    'daily_review_target, front_lang, back_lang, created_at, updated_at) VALUES '
    "('d1', 'My own deck', 'kitchen words', 'home', 1, 12, 80, 'de', 'ar', $a, $b)",
  );
  raw.execute(
    'INSERT INTO decks (id, name, color, front_lang, back_lang, deleted_at, created_at, '
    "updated_at) VALUES ('d2', 'Old deck', 2, 'es', 'en', $b, $a, $b)",
  );
  // A reviewed card with real FSRS state, a new one, and a suspended
  // favourite with custom fields. Nothing in v13 or v14 may move any of it.
  raw.execute(
    'INSERT INTO flashcards (id, deck_id, front, back, tags, extra, position, state, ease, '
    'interval_days, repetitions, lapses, learning_step, due_at, suspended, stability, difficulty, '
    "last_review_at, favorite, custom, created_at, updated_at) VALUES ('c1', 'd1', 'die Tasse', "
    "'كوب', 'kitchen', 'f.', 3, 'review', 2380, 13, 9, 2, 0, $b, 0, 12.5, 6.25, $a, 1, "
    '\'{"example":"Die Tasse ist warm."}\', $a, $b)',
  );
  raw.execute(
    'INSERT INTO flashcards (id, deck_id, front, back, position, created_at, updated_at) '
    "VALUES ('c2', 'd1', 'der Löffel', 'ملعقة', 4, $a, $a)",
  );
  raw.execute(
    'INSERT INTO flashcards (id, deck_id, front, back, state, suspended, stability, difficulty, '
    "lapses, deleted_at, created_at, updated_at) VALUES ('c3', 'd2', 'la mesa', 'table', "
    "'relearning', 1, 0.5, 9.0, 11, $b, $a, $b)",
  );
  raw.execute(
    'INSERT INTO card_reviews (id, card_id, reviewed_at, rating, state_before, interval_before, '
    "interval_after, ease_before, ease_after) VALUES ('r1', 'c1', $a, 3, 'review', 9, 13, 2500, 2380)",
  );
  // reading_texts is v12's own table, so it is the newest thing this phone
  // has and the easiest to lose by accident.
  raw.execute(
    'INSERT INTO reading_texts (id, title, body, char_count, language, source, position, '
    'furthest, bookmarks, chapters, "loop", last_read_at, created_at, updated_at) VALUES '
    "('x1', 'A story', 'Once there was a workshop.', 27, 'en', 'paste', 12, 20, '[4,12]', '[]', "
    "'', $b, $a, $b)",
  );
  raw.execute("INSERT INTO key_values (\"key\", value) VALUES ('settings.theme', 'light')");
  raw.execute("INSERT INTO key_values (\"key\", value) VALUES ('study.streak', '41')");
}

/// The schema as SQLite itself reports it: tables, columns with type,
/// nullability, default and key position, foreign keys, indexes with their
/// SQL, and the version.
///
/// Column order is deliberately absent. `ALTER TABLE` appends
/// `content_key` at the end while a fresh install puts it before
/// `deleted_at`, so order differs between a migrated phone and a new one
/// by construction. Drift and the backup both address columns by name, so
/// that difference is real, known, and harmless; asserting it away would
/// only teach the next person to delete this test.
Set<String> schemaOf(File file) {
  final raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
  try {
    final out = <String>{};
    final tables = [
      for (final r in raw.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
      ))
        r['name']! as String,
    ];
    for (final t in tables) {
      out.add('table $t');
      for (final c in raw.select("PRAGMA table_info('$t')")) {
        out.add(
          "column $t.${c['name']} ${c['type']} notnull=${c['notnull']} "
          "default=${c['dflt_value']} pk=${c['pk']}",
        );
      }
      for (final f in raw.select("PRAGMA foreign_key_list('$t')")) {
        out.add(
          "fk $t.${f['from']} -> ${f['table']}.${f['to']} seq=${f['seq']} "
          "onDelete=${f['on_delete']} onUpdate=${f['on_update']}",
        );
      }
    }
    for (final i in raw.select(
      "SELECT name, tbl_name, sql FROM sqlite_master WHERE type = 'index'",
    )) {
      out.add("index ${i['name']} on ${i['tbl_name']}: ${i['sql']}");
    }
    out.add('user_version ${raw.select('PRAGMA user_version').single.values.first}');
    return out;
  } finally {
    raw.close();
  }
}
