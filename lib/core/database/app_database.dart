import 'package:drift/drift.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

/// Name of the SQL function registered on every connection that applies
/// [TextNormalizer.normalize]. See `database_connection.dart`.
const String kNormalizeSqlFunction = 'fos_normalize';

/// Thrown when the data on the phone was written by a newer app than this one.
class DatabaseNewerThanAppException implements Exception {
  const DatabaseNewerThanAppException(this.found, this.supported);
  final int found;
  final int supported;
  @override
  String toString() => 'DatabaseNewerThanAppException($found > $supported)';
}

@DriftDatabase(
  tables: [
    Projects,
    Tasks,
    ChecklistItems,
    Labels,
    TaskLabels,
    TaskDependencies,
    FocusSessions,
    Events,
    Notebooks,
    Notes,
    NoteTags,
    NoteTaskLinks,
    Decks,
    Flashcards,
    CardReviews,
    Goals,
    GoalEntries,
    GoalTasks,
    Habits,
    HabitLogs,
    KeyValues,
    RecentSearches,
    Milestones,
    CardMedia,
    NoteImages,
    ReadingTexts,
    LearningProgress,
    ContentReviewStates,
    ContentReviewLogs,
    ContentTreatmentLogs,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Bump when the schema changes and add a step in [migration].
  /// Never drop user tables to resolve a migration problem.
  @override
  int get schemaVersion => currentSchemaVersion;

  /// Also read by the app start (upgrade snapshot) and by tool/check_data_safety.py.
  static const int currentSchemaVersion = 14;

  /// Tables introduced after schema v1, by version. Older backups lack them and
  /// restore them empty instead of being rejected.
  static const tablesAddedIn = {
    'milestones': 3,
    'card_media': 7,
    'note_images': 8,
    'reading_texts': 12,
    'learning_progress': 13,
    'content_review_states': 13,
    'content_review_logs': 13,
    'content_treatment_logs': 14,
  };

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createIndexes();
    },
    onUpgrade: (m, from, to) async {
      // Never drop or recreate user tables here. Every step is guarded and can
      // be repeated safely (an interrupted upgrade simply runs again).
      // Data newer than this app is never touched or "downgraded": the app
      // refuses to open it and the file stays exactly as it is.
      if (from > to) throw DatabaseNewerThanAppException(from, to);
      // One transaction for the whole upgrade. Drift does not wrap
      // onUpgrade by itself, so without this a kill mid-upgrade leaves
      // some steps applied and the version still old. The guards below
      // already survive that, and stay for files an older build left
      // half-migrated, but a new interruption should roll back cleanly
      // and simply run again on the next launch.
      await transaction(() async {
        if (from < 2) {
          // v2: optional flashcard fields. Existing cards get '' (no extras).
          await _addColumn(m, flashcards, flashcards.extra);
        }
        if (from < 3) {
          // v3: project milestones.
          await _createTable(m, milestones);
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_milestones_project ON milestones (project_id, due_at)',
          );
        }
        if (from < 4) {
          // v4: task work status and archive. Existing tasks: not started, not archived.
          await _addColumn(m, tasks, tasks.status);
          await _addColumn(m, tasks, tasks.archivedAt);
        }
        if (from < 5) {
          // v5: suspended flashcards and per-deck speech languages.
          await _addColumn(m, flashcards, flashcards.suspended);
          await _addColumn(m, decks, decks.frontLang);
          await _addColumn(m, decks, decks.backLang);
        }
        if (from < 6) {
          // v6: FSRS-4.5 memory state and favourites. Reviewed cards get a
          // starting state from their SM-2 data: stability = current interval,
          // difficulty from the ease factor (2.5 → 5), last review from history.
          await _addColumn(m, flashcards, flashcards.stability);
          await _addColumn(m, flashcards, flashcards.difficulty);
          await _addColumn(m, flashcards, flashcards.lastReviewAt);
          await _addColumn(m, flashcards, flashcards.favorite);
          // Per row, not per column. Keying this on the column being new
          // lost the derivation for good on a phone killed after adding
          // `stability` but before this update: the retry saw the column,
          // skipped, and every reviewed card kept stability 0. A card
          // still at 0/0/null has never been derived, so derive it; a card
          // carrying any FSRS state is left exactly as it is.
          await customStatement('''
            UPDATE flashcards SET
              stability = MAX(interval_days, 0.5),
              difficulty = MIN(10.0, MAX(1.0, 5.0 + (2500 - ease) / 200.0)),
              last_review_at = (SELECT MAX(reviewed_at) FROM card_reviews r WHERE r.card_id = flashcards.id)
            WHERE state <> 'new' AND stability = 0 AND difficulty = 0
              AND last_review_at IS NULL
          ''');
        }
        if (from < 7) {
          // v7: custom field values and card images / audio.
          await _addColumn(m, flashcards, flashcards.custom);
          await _createTable(m, cardMedia);
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_card_media_card ON card_media (card_id)',
          );
        }
        if (from < 8) {
          // v8: pictures in notes.
          await _createTable(m, noteImages);
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_note_images_note ON note_images (note_id)',
          );
        }
        if (from < 9) {
          // v9: hand-made card order.
          await _addColumn(m, flashcards, flashcards.position);
        }
        if (from < 10) {
          // v10: optional card colour per task. Existing tasks keep the white card.
          await _addColumn(m, tasks, tasks.color);
        }
        if (from < 11) {
          // v11: optional card colour per goal.
          await _addColumn(m, goals, goals.color);
        }
        if (from < 12) {
          // v12: reading studio texts. A new table; nothing existing is touched.
          await _createTable(m, readingTexts);
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_reading_texts_read ON reading_texts (last_read_at)',
          );
        }
        if (from < 13) {
          // v13: downloaded language content gets an identity, progress that
          // is not a card gets a table, and so does when it is due again. Additive only: every card and
          // deck a person already has keeps '' and 0, which is the truth
          // about where it came from. The indexes are partial because most
          // rows will never carry a key, and the lookups that matter are
          // "is this item already in study" and "what has this section done".
          await _addColumn(m, flashcards, flashcards.contentKey);
          await _addColumn(m, flashcards, flashcards.contentVersion);
          await _addColumn(m, decks, decks.contentKey);
          await _createTable(m, learningProgress);
          await _createTable(m, contentReviewStates);
          await _createTable(m, contentReviewLogs);
          await customStatement(
            "CREATE INDEX IF NOT EXISTS idx_cards_content ON flashcards (content_key) "
            "WHERE content_key <> ''",
          );
          await customStatement(
            "CREATE INDEX IF NOT EXISTS idx_decks_content ON decks (content_key) "
            "WHERE content_key <> ''",
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_learning_section '
            'ON learning_progress (language, section, state)',
          );
          // The daily path asks one question of the states (what is due in
          // this language) and three of the log, all of them by date.
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_content_srs_due '
            'ON content_review_states (language, due_at)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_content_reviews_at '
            'ON content_review_logs (language, reviewed_at)',
          );
        }
        if (from < 14) {
          // v14: an item the learner has treated can go back on the path, and
          // the treatment itself leaves a record. Additive only. Every state a
          // person already has gets 0 acknowledged lapses, which is exactly
          // what the old rule derived from the lapse count alone, so nobody's
          // queue changes because this column arrived and no FSRS column is
          // touched at all. The log is a new table; nothing existing moves.
          await _addColumn(m, contentReviewStates, contentReviewStates.leechAcknowledgedLapses);
          await _createTable(m, contentTreatmentLogs);
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_content_treatment_at '
            'ON content_treatment_logs (language, started_at)',
          );
        }
      });
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Adds [column] unless the table already has it. True when it was added.
  Future<bool> _addColumn(Migrator m, TableInfo<Table, Object?> table, GeneratedColumn<Object> column) async {
    final rows = await customSelect('PRAGMA table_info(${table.actualTableName})').get();
    if (rows.any((r) => r.read<String>('name') == column.name)) return false;
    await m.addColumn(table, column);
    return true;
  }

  /// Creates [table] unless it already exists.
  Future<void> _createTable(Migrator m, TableInfo<Table, Object?> table) async {
    final rows = await customSelect(
      'SELECT 1 FROM sqlite_master WHERE type = ? AND name = ?',
      variables: [Variable.withString('table'), Variable.withString(table.actualTableName)],
    ).get();
    if (rows.isEmpty) await m.createTable(table);
  }

  Future<void> _createIndexes() async {
    const statements = [
      'CREATE INDEX IF NOT EXISTS idx_tasks_due ON tasks (due_at)',
      'CREATE INDEX IF NOT EXISTS idx_tasks_project ON tasks (project_id)',
      'CREATE INDEX IF NOT EXISTS idx_tasks_parent ON tasks (parent_id)',
      'CREATE INDEX IF NOT EXISTS idx_tasks_done ON tasks (done, deleted_at)',
      'CREATE INDEX IF NOT EXISTS idx_checklist_task ON checklist_items (task_id)',
      'CREATE INDEX IF NOT EXISTS idx_sessions_started ON focus_sessions (started_at)',
      'CREATE INDEX IF NOT EXISTS idx_sessions_task ON focus_sessions (task_id)',
      'CREATE INDEX IF NOT EXISTS idx_events_start ON events (start_at)',
      'CREATE INDEX IF NOT EXISTS idx_notes_updated ON notes (updated_at)',
      'CREATE INDEX IF NOT EXISTS idx_notes_notebook ON notes (notebook_id)',
      'CREATE INDEX IF NOT EXISTS idx_cards_deck_due ON flashcards (deck_id, due_at)',
      'CREATE INDEX IF NOT EXISTS idx_reviews_card ON card_reviews (card_id, reviewed_at)',
      'CREATE INDEX IF NOT EXISTS idx_reviews_at ON card_reviews (reviewed_at)',
      'CREATE INDEX IF NOT EXISTS idx_goal_entries_goal ON goal_entries (goal_id, at)',
      'CREATE INDEX IF NOT EXISTS idx_habit_logs_day ON habit_logs (day)',
      'CREATE INDEX IF NOT EXISTS idx_milestones_project ON milestones (project_id, due_at)',
      'CREATE INDEX IF NOT EXISTS idx_card_media_card ON card_media (card_id)',
      'CREATE INDEX IF NOT EXISTS idx_note_images_note ON note_images (note_id)',
      'CREATE INDEX IF NOT EXISTS idx_reading_texts_read ON reading_texts (last_read_at)',
      "CREATE INDEX IF NOT EXISTS idx_cards_content ON flashcards (content_key) WHERE content_key <> ''",
      "CREATE INDEX IF NOT EXISTS idx_decks_content ON decks (content_key) WHERE content_key <> ''",
      'CREATE INDEX IF NOT EXISTS idx_learning_section ON learning_progress (language, section, state)',
      'CREATE INDEX IF NOT EXISTS idx_content_srs_due ON content_review_states (language, due_at)',
      'CREATE INDEX IF NOT EXISTS idx_content_reviews_at ON content_review_logs (language, reviewed_at)',
      'CREATE INDEX IF NOT EXISTS idx_content_treatment_at ON content_treatment_logs (language, started_at)',
    ];
    for (final s in statements) {
      await customStatement(s);
    }
  }

  // ---------------------------------------------------------------------------
  // Key/value settings store
  // ---------------------------------------------------------------------------

  Future<String?> readValue(String key) async {
    final row = await (select(keyValues)..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Stream<String?> watchValue(String key) {
    return (select(
      keyValues,
    )..where((t) => t.key.equals(key))).watchSingleOrNull().map((r) => r?.value);
  }

  Future<void> writeValue(String key, String value) {
    return into(keyValues)
        .insertOnConflictUpdate(KeyValuesCompanion.insert(key: key, value: value));
  }

  Future<void> deleteValue(String key) {
    return (delete(keyValues)..where((t) => t.key.equals(key))).go();
  }

  /// Removes every row from every table inside a single transaction.
  /// Used by "erase all data" and by restore before re-inserting.
  Future<void> wipeAllUserData() async {
    await transaction(() async {
      await customStatement('PRAGMA defer_foreign_keys = ON');
      for (final table in allTables.toList().reversed) {
        await delete(table).go();
      }
    });
  }
}
