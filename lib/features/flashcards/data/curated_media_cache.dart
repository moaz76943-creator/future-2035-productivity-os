import 'dart:io';
import 'dart:typed_data';

// Isolated from user-authored media. A cache failure must not affect study.
class CuratedMediaCache {
  CuratedMediaCache(this._directory, this._maxBytes);

  final Future<Directory?> Function() _directory;
  final int _maxBytes;
  Future<void> _writes = Future<void>.value();

  Future<Uint8List?> read(String id, int maxBytes, {Duration? maxAge, bool touch = true}) async {
    try {
      final folder = await _directory();
      if (folder == null) return null;
      final file = File('${folder.path}/$id.cache');
      final stat = await file.stat();
      if (stat.type != FileSystemEntityType.file ||
          stat.size > maxBytes ||
          (maxAge != null && DateTime.now().difference(stat.modified) > maxAge)) {
        return null;
      }
      final bytes = await file.readAsBytes();
      if (touch) {
        try {
          await file.setLastModified(DateTime.now());
        } on FileSystemException {
          // We can still return the bytes if the cache was evicted meanwhile.
        }
      }
      return bytes.length <= maxBytes ? bytes : null;
    } on Object {
      return null;
    }
  }

  Future<void> write(String id, Uint8List bytes) {
    return _writes = _writes.then((_) async {
      if (bytes.isEmpty || bytes.length > _maxBytes) return;
      try {
        final dir = await _directory();
        if (dir == null) return;
        await dir.create(recursive: true);
        final file = File('${dir.path}/$id.cache');
        var used = 0;
        final files = <(File, FileStat)>[];
        await for (final entry in dir.list(followLinks: false)) {
          if (entry is! File || !entry.path.endsWith('.cache')) continue;
          if (entry.path == file.path) continue;
          final stat = await entry.stat();
          used += stat.size;
          files.add((entry, stat));
        }
        files.sort((a, b) => a.$2.modified.compareTo(b.$2.modified));
        for (final (old, stat) in files) {
          if (used + bytes.length <= _maxBytes) break;
          await old.delete();
          used -= stat.size;
        }
        if (await file.exists()) await file.delete();
        final temp = File('${file.path}.tmp');
        try {
          await temp.writeAsBytes(bytes, flush: true);
          await temp.rename(file.path);
        } finally {
          if (await temp.exists()) await temp.delete();
        }
      } on Object {
        // No disk space or temporary I/O issue: network delivery still works.
      }
    });
  }
}
