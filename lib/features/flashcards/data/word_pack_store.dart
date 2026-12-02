import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// A downloaded pack file kept on the phone, with the time it was saved.
typedef StoredPack = ({String body, DateTime savedAt});

/// Local copy of downloaded word-pack files so a language opens instantly the
/// next time, with no internet. Only public word lists are stored here.
abstract interface class WordPackStore {
  Future<StoredPack?> read(String code);
  Future<void> write(String code, String body);
}

class FileWordPackStore implements WordPackStore {
  static final _safe = RegExp(r'^[A-Za-z_]+$');

  Future<File?> _file(String code) async {
    if (!_safe.hasMatch(code)) return null;
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/word_packs');
    await dir.create(recursive: true);
    return File('${dir.path}/$code.json');
  }

  @override
  Future<StoredPack?> read(String code) async {
    final f = await _file(code);
    if (f == null || !await f.exists()) return null;
    return (body: await f.readAsString(), savedAt: await f.lastModified());
  }

  @override
  Future<void> write(String code, String body) async {
    final f = await _file(code);
    if (f == null) return;
    // Write beside, then rename: a cut-off write never leaves a broken file.
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(body, flush: true);
    await tmp.rename(f.path);
  }
}
