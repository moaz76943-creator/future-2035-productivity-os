import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../sections/pack_regroup.dart';
import '../sections/taxonomy.dart';
import 'word_packs.dart';

/// Loads packs from the content-packs branch and keeps each downloaded file on the phone,
/// so a language opens at once (also offline); a saved copy is refreshed quietly in the
/// background once per app run.
class GithubWordPacks implements WordPackSource {
  GithubWordPacks({
    http.Client? client,
    Future<Directory> Function()? storage,
    this.taxonomy,
    this.sectionNames,
  }) : _client = client ?? http.Client(),
       _storage = storage ?? getApplicationSupportDirectory;

  static const _base =
      'https://raw.githubusercontent.com/moaz76943-creator/future-2035-productivity-os/content-packs/packs';
  final http.Client _client;
  final Future<Directory> Function() _storage;
  /// Loads the section tree; when set, every pack is regrouped into it.
  final Future<Taxonomy> Function()? taxonomy;

  /// Section titles of a language (English title -> translation), for the regrouped packs.
  final Future<Map<String, String>> Function(String code)? sectionNames;
  Taxonomy? _tax;
  final _cache = <String, WordPack>{};
  final _pending = <String, Future<WordPack>>{};

  @override
  Future<WordPack> load(String code) async {
    if (_cache[code] case final p?) return p;
    final saved = await _readSaved(code);
    if (saved != null) {
      try {
        final pack = _cache[code] = await _parse(saved, code);
        unawaited(refresh(code).then((_) {}, onError: (Object _) {}));
        return pack;
      } on Object {
        // A damaged saved file: fall through and download it again.
      }
    }
    return refresh(code);
  }

  /// Downloads [code], saves it on the phone and updates the memory copy
  /// (one download at a time per language).
  Future<WordPack> refresh(String code) =>
      // A block body: returning the removed future would make it wait on itself.
      _pending[code] ??= _download(code).whenComplete(() {
        _pending.remove(code);
      });

  Future<WordPack> _download(String code) async {
    final r = await _client
        .get(Uri.parse('$_base/$code.json'))
        .timeout(const Duration(seconds: 20));
    if (r.statusCode == 404) return const WordPack(names: {}, items: {});
    if (r.statusCode != 200) throw http.ClientException('HTTP ${r.statusCode}');
    final body = utf8.decode(r.bodyBytes);
    final pack = _cache[code] = await _parse(body, code);
    await _save(code, body);
    return pack;
  }

  /// Parses a pack file and, when a taxonomy is wired in, regroups it into the section tree.
  Future<WordPack> _parse(String body, String code) async {
    final pack = WordPack.parse(body, code: code);
    final load = taxonomy;
    if (load == null) return pack;
    try {
      final t = _tax ??= await load();
      final names = code == 'en' ? null : await sectionNames?.call(packCode(code));
      return pack.regrouped(
        t,
        english: code == 'en',
        localNames: names == null ? const {} : t.localTitles(names),
        listSections: await _listSections(code),
      );
    } on Object {
      return pack; // the old topics still work if the taxonomy cannot be read
    }
  }

  /// Section ('group.section') of each list word of [code] (assets/taxonomy/vmap/<code>.json,
  /// built by tool/taxonomy/vmap.py); empty when the language has none.
  Future<Map<String, String>> _listSections(String code) async {
    try {
      final j = jsonDecode(await rootBundle.loadString('assets/taxonomy/vmap/$code.json'));
      return {
        if (j is Map)
          for (final e in j.entries)
            if (e.value is String) '${e.key}': e.value as String,
      };
    } on Object {
      return const {};
    }
  }

  Map<String, String>? _levels;

  /// The shared concept levels (one small file for all languages); empty when it is not there yet.
  Future<Map<String, String>> loadLevels() async {
    if (_levels case final l?) return l;
    try {
      final r = await _client.get(Uri.parse('$_base/levels.json')).timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) return const {};
      final j = jsonDecode(utf8.decode(r.bodyBytes));
      if (j is! Map || j['levels'] is! Map) return const {};
      Taxonomy? t;
      try {
        t = _tax ??= await taxonomy?.call();
      } on Object {
        t = null;
      }
      return _levels = {
        for (final e in (j['levels'] as Map).entries)
          if (e.value is String) t?.remapKey('${e.key}') ?? '${e.key}': e.value as String,
      };
    } on Object {
      return const {};
    }
  }

  /// Deletes the saved packs of every language not in [keep] (the learning language, the learner's
  /// own language and English), so switching or dropping a language leaves no old file behind.
  /// Cards already made keep their words: they never depend on a saved pack.
  Future<void> prune(Set<String> keep) async {
    try {
      final dir = Directory('${(await _storage()).path}/word_packs');
      if (!await dir.exists()) return;
      await for (final f in dir.list()) {
        if (f is! File) continue;
        final name = f.uri.pathSegments.last;
        final code = name.endsWith('.json') ? name.substring(0, name.length - 5) : name;
        if (!keep.contains(code)) {
          _cache.remove(code);
          await f.delete();
        }
      }
    } on Object {
      // Housekeeping only.
    }
  }

  Future<File> _file(String code) async => File('${(await _storage()).path}/word_packs/$code.json');

  Future<String?> _readSaved(String code) async {
    try {
      final f = await _file(code);
      return await f.exists() ? await f.readAsString() : null;
    } on Object {
      return null;
    }
  }

  Future<void> _save(String code, String body) async {
    try {
      final f = await _file(code);
      await f.parent.create(recursive: true);
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsString(body, flush: true);
      await tmp.rename(f.path);
    } on Object {
      // Saving is a convenience: the pack still works from memory.
    }
  }
}
