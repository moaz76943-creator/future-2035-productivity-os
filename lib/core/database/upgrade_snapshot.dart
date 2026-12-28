import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

/// A copy of the database file taken right before a schema upgrade.
///
/// If the upgrade fails the copy is put back, so a faulty update can never
/// leave the user with a half-converted or unreadable file. After a successful
/// upgrade the newest copies are kept (a last resort for the owner or support);
/// older ones are deleted.
class UpgradeSnapshot {
  UpgradeSnapshot._(this._db, this._copy, this._folder);

  static const keepCount = 2;
  static const folderName = 'pre_upgrade';

  final File _db;
  final File _copy;
  final Directory _folder;

  File get file => _copy;

  /// Copies [dbFile] into `<[root]>/pre_upgrade` when its schema version is
  /// older than [targetVersion]. Returns null when nothing needs protecting
  /// (new install, already current) or the file cannot be read (wrong key):
  /// preparing a snapshot never blocks starting the app.
  static Future<UpgradeSnapshot?> prepare({
    required File dbFile,
    required Directory root,
    required int targetVersion,
    String? hexKey,
    DateTime? now,
  }) async {
    try {
      if (!dbFile.existsSync() || dbFile.lengthSync() == 0) return null;
      final raw = sqlite3.open(dbFile.path);
      final int from;
      try {
        if (hexKey != null) raw.execute("PRAGMA key = \"x'$hexKey'\";");
        from = raw.select('PRAGMA user_version').first.values.first! as int;
        if (from <= 0 || from >= targetVersion) return null;
        // Fold the write-ahead log into the main file so one file is the whole truth.
        raw.select('PRAGMA wal_checkpoint(TRUNCATE)');
      } finally {
        raw.close();
      }
      final folder = Directory('${root.path}${Platform.pathSeparator}$folderName');
      await folder.create(recursive: true);
      final t = (now ?? DateTime.now()).toUtc();
      String two(int v) => v.toString().padLeft(2, '0');
      final stamp = '${t.year}${two(t.month)}${two(t.day)}-${two(t.hour)}${two(t.minute)}${two(t.second)}';
      final copy = File(
        '${folder.path}${Platform.pathSeparator}db-v$from-to-v$targetVersion-$stamp.bak',
      );
      final part = File('${copy.path}.part');
      await dbFile.copy(part.path);
      if (part.lengthSync() != dbFile.lengthSync()) {
        await part.delete();
        return null;
      }
      await part.rename(copy.path);
      // The checkpoint above is best effort: a reader holding the log
      // open leaves committed rows only in `-wal`, and a copy of the main
      // file alone would restore a database missing them. Carry the log
      // beside the copy whenever it still holds anything; replaying it
      // over a main file that already folded those frames is harmless.
      final wal = File('${dbFile.path}-wal');
      if (wal.existsSync() && wal.lengthSync() > 0) {
        final walPart = File('${copy.path}-wal.part');
        await wal.copy(walPart.path);
        if (walPart.lengthSync() != wal.lengthSync()) {
          await walPart.delete();
          await copy.delete();
          return null;
        }
        await walPart.rename('${copy.path}-wal');
      }
      return UpgradeSnapshot._(dbFile, copy, folder);
    } on Object {
      return null;
    }
  }

  /// The upgrade worked: keep this copy, drop all but the newest [keepCount].
  Future<void> commit() async {
    try {
      // Newest by modification time, never by name: 'db-v9-to-...' sorts
      // after 'db-v13-to-...' as text, so name order kept the oldest copy
      // and pruned a newer one.
      final copies = _folder
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.bak'))
          .toList()
        ..sort((a, b) {
          final byTime = b.lastModifiedSync().compareTo(a.lastModifiedSync());
          return byTime != 0 ? byTime : b.path.compareTo(a.path);
        });
      for (final old in copies.skip(keepCount)) {
        await old.delete();
        final wal = File('${old.path}-wal');
        if (wal.existsSync()) await wal.delete();
      }
    } on Object {
      // Housekeeping only.
    }
  }

  /// The upgrade failed: put the copy back as the database file. Call after
  /// the database connection is closed.
  Future<void> restore() async {
    for (final suffix in ['-wal', '-shm']) {
      final extra = File('${_db.path}$suffix');
      if (extra.existsSync()) await extra.delete();
    }
    final part = File('${_db.path}.restoring');
    await _copy.copy(part.path);
    await part.rename(_db.path);
    // Put the log back with the file it belongs to (see prepare). The
    // shared-memory file is never restored; SQLite rebuilds it.
    final walCopy = File('${_copy.path}-wal');
    if (walCopy.existsSync()) {
      final walPart = File('${_db.path}-wal.restoring');
      await walCopy.copy(walPart.path);
      await walPart.rename('${_db.path}-wal');
    }
  }
}
