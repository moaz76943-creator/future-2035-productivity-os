import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'backup_errors.dart';
import 'backup_values.dart';

/// Row-level validation of a backup document, before any table is emptied.
///
/// The container checks prove the file is a backup; they say nothing about
/// the rows inside it. SQLite type affinity would otherwise store a string
/// in an integer column, a null primary key would be quietly replaced (or
/// accepted, for a composite key), a missing required column would surface
/// as a raw database error halfway through the restore transaction, and an
/// FSRS difficulty of 999 or a state the scheduler does not know would be
/// persisted and then misread as a new card. A hand-edited or corrupted
/// backup must be refused as corrupted, with the current data untouched,
/// exactly as unknown tables and columns already are.
///
/// Columns a row may omit are the ones an older schema did not have: a
/// column with a default, or a nullable one, restores with that default.
/// Only a column the insert itself requires must be present.
void validateBackupRows(AppDatabase db, Map<String, Object?> tables) {
  final known = {for (final t in db.allTables) t.actualTableName: t};
  for (final entry in tables.entries) {
    final rows = entry.value;
    if (rows is! List) throw const BackupException(BackupError.corrupted);
    final columns = {for (final c in known[entry.key]!.$columns) c.name: c};
    for (final raw in rows) {
      if (raw is! Map) throw const BackupException(BackupError.corrupted);
      final Map<String, Object?> row;
      try {
        row = Map<String, Object?>.from(raw);
      } on Object {
        throw const BackupException(BackupError.corrupted);
      }
      // An empty row would vanish while restore reported success.
      if (row.isEmpty) throw const BackupException(BackupError.corrupted);
      for (final key in row.keys) {
        // Unknown columns are rejected rather than silently ignored. A
        // future schema needs an explicit migration/backup version.
        if (!columns.containsKey(key)) {
          throw const BackupException(BackupError.corrupted);
        }
      }
      for (final column in columns.values) {
        if (!row.containsKey(column.name)) {
          if (column.requiredDuringInsert) {
            throw const BackupException(BackupError.corrupted);
          }
          continue;
        }
        _validateValue(entry.key, column, row[column.name]);
      }
    }
  }
}

void _validateValue(String table, GeneratedColumn column, Object? value) {
  if (value == null) {
    if (!column.$nullable) throw const BackupException(BackupError.corrupted);
    return;
  }
  final fits = switch (column.type) {
    DriftSqlType.int => value is int || value is bool,
    DriftSqlType.double => value is num && value.isFinite,
    DriftSqlType.string => value is String,
    // Booleans travel as the 0/1 integers SQLite stored.
    DriftSqlType.bool => value is bool || (value is int && (value == 0 || value == 1)),
    // Drift writes instants as integers; older backups carry ISO text,
    // which the reader also accepts, so both spellings stay valid.
    DriftSqlType.dateTime =>
      value is int || (value is String && DateTime.tryParse(value) != null),
    DriftSqlType.blob =>
      value is Map && value.length == 1 && value[r'$b64'] is String,
    _ => false,
  };
  if (!fits) throw const BackupException(BackupError.corrupted);
  // The value also has to be one backupVariable can bind at all.
  try {
    backupVariable(value);
  } on Object {
    throw const BackupException(BackupError.corrupted);
  }
  _validateFsrsRange(table, column.name, value);
}

/// The FSRS columns carry no CHECK constraints, so a restored row could
/// hold a difficulty the formulas turn into shrinking stability, negative
/// counts that break mastery and leech maths, or a state string the
/// scheduler reads as a brand-new card, erasing its history at the next
/// review. Refuse those rows here instead of storing them raw.
void _validateFsrsRange(String table, String column, Object value) {
  if (table != 'flashcards' && table != 'content_review_states') return;
  final ok = switch (column) {
    'state' => const {'new', 'learning', 'review', 'relearning'}.contains(value),
    'stability' => value is num && value >= 0,
    // 0 is the not-yet-reviewed marker; a reviewed card is 1..10.
    'difficulty' => value is num && (value == 0 || (value >= 1 && value <= 10)),
    'interval_days' || 'repetitions' || 'lapses' || 'learning_step' ||
    'leech_acknowledged_lapses' =>
      value is int && value >= 0,
    _ => true,
  };
  if (!ok) throw const BackupException(BackupError.corrupted);
}
