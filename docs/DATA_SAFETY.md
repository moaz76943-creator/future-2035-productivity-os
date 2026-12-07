# User data safety — an update must never cost the user anything

Users keep tasks, goals, notes, decks, cards, edited/removed words, chosen sounds and settings on
their phone, in the encrypted database (`lib/core/database`). Updating the app (code, word packs,
translations) replaces **code only**; the database file is never replaced or reset by an update.

## What protects the user (all automatic, all tested)
| Layer | Where | Test |
|---|---|---|
| Guarded, additive migration per version; repeatable; refuses newer data | `app_database.dart` `onUpgrade` | `test/unit/database/migration_*`, `upgrade_safety_test.dart` |
| File copy before an upgrade, put back if it fails | `upgrade_snapshot.dart`, `bootstrap.dart` | `upgrade_safety_test.dart` |
| Daily automatic backup (keep 7) + weekly read-back check | `features/backup/data/auto_backup.dart` | `auto_backup_test.dart` |
| Safety copy before restore and before "erase all" (keep 3) | `backup_flows.dart`, `AutoBackup.saveNow` | `auto_backup_test.dart`, `settings_screen_test.dart` |
| Restore is one transaction; password-less backup is read back before saving | `backup_service.dart`, `backup_flows.dart` | `backup_*_test.dart` |
| Adding pack/file cards skips words already in the deck; nothing is overwritten or deleted | `flashcards_repository/transfer.dart` | `word_packs_test.dart`, `deck_file_test.dart` |
| Same `applicationId` + same signing key = installs over the old app | `android/app/build.gradle.kts` | `tool/check_data_safety.py` |

## Rules when you change data
1. **Changing a table** (`lib/core/database/tables*`): raise `AppDatabase.currentSchemaVersion`, add
   `if (from < N)` in `onUpgrade` using `_addColumn` / `_createTable` (idempotent), give old rows a
   safe default, add a test that seeds a v(N-1) file (`PRAGMA user_version = N-1`) and checks old
   rows survive, then `python3 tool/check_data_safety.py --update`. Add the table to backup
   (backup uses `allTables`, so new tables are included) and to `tablesAddedIn` if older backups lack it.
2. **Never** drop/rename/recreate a user table or column, never `DELETE` in a migration, never lower
   `schemaVersion`, never reset the database to fix an error. Failures show the error screen and keep the file.
3. **Never change** `applicationId` (`com.deepfocus.study`) or the release signing key. Release
   `versionCode` only goes up (the release workflow computes it).
4. **Content updates** (packs, ARB, images) must not touch user rows. New pack words are added next
   to the user's and words already in the deck are skipped, so a user's edits are never overwritten.
5. Anything that replaces or erases data (restore, erase, import "replace") first calls
   `AutoBackup.saveNow()`.
6. New setting/value stored in `key_values`: read it with a default, so old installs work unchanged.
7. Run `python3 tool/check_data_safety.py` (part of `tool/check_all.sh` and CI).

## If a user reports lost data
Settings → Backup → automatic backups lists daily and "safe" copies; the file
`pre_upgrade/db-vA-to-vB-*.bak` in the app's private folder is the raw copy taken before the last upgrade.
