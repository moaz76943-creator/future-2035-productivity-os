import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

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

  static const _maxBytes = 16 * 1024 * 1024;
  static const _timeout = Duration(seconds: 20);

  void close() => _client.close();

  static void _validate(String code) {
    if (code.length > 40 || !RegExp(r'^[a-zA-Z]{2,8}(?:[-_][a-zA-Z0-9]{1,8})*$').hasMatch(code)) {
      throw const FormatException('Invalid pack code');
    }
  }

  Future<String?> _fetch(String code) async {
    final request = http.Request('GET', Uri.parse('$_base/$code.json'))..followRedirects = false;
    final response = await _client.send(request).timeout(_timeout);
    final status = response.statusCode;
    if (status != 200 || (response.contentLength ?? 0) > _maxBytes) {
      await response.stream.listen(null).cancel();
      if (status == 404) return null;
      throw http.ClientException(status == 200 ? 'Pack too large' : 'HTTP $status');
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response.stream.timeout(_timeout)) {
      if (bytes.length + chunk.length > _maxBytes) throw http.ClientException('Pack too large');
      bytes.add(chunk);
    }
    return utf8.decode(bytes.takeBytes());
  }

  @override
  Future<WordPack> load(String code) async {
    _validate(code);
    if (_cache[code] case final p?) return p;
    final raw = await _readSaved(code);
    final saved = raw == null ? null : _withoutPronunciation(raw);
    if (saved != null && saved != raw) await _save(code, saved);
    if (saved != null) {
      try {
        final parsed = await _parse(saved, code);
        if (parsed.items.isEmpty) throw const FormatException('Empty saved pack');
        if (_cache[code] case final newer?) return newer;
        final pack = _cache[code] = parsed;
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
    _validate(code);
    final fetched = await _fetch(code);
    if (fetched == null) return const WordPack(names: {}, items: {});
    final body = _withoutPronunciation(fetched);
    final pack = await _parse(body, code);
    // An empty or malformed refresh must never replace a usable offline copy.
    if (pack.items.isEmpty) return _cache[code] ?? pack;
    _cache[code] = pack;
    await _save(code, body);
    return pack;
  }

  /// The pack with every written-pronunciation field removed. The parser
  /// never read `pron`, but the raw download used to be saved as it came,
  /// so a deck set to a language outside the 81 could keep IPA on the
  /// phone that no screen showed. Stripping here, on download and on the
  /// saved copy, means no language list can grow into that again: the
  /// words still work, the pronunciation never lands. Undecodable bodies
  /// pass through for the parser to reject as before.
  static String _withoutPronunciation(String body) {
    const bad = {
      'pron',
      'pronunciation',
      'ipa',
      'phonetic',
      'phonetics',
      'transliteration',
      'translit',
      'romanization',
      'romanisation',
    };
    Object? clean(Object? v, List<bool> changed) {
      if (v is Map) {
        final out = <String, Object?>{};
        for (final e in v.entries) {
          if (bad.contains('${e.key}'.toLowerCase())) {
            changed[0] = true;
          } else {
            out['${e.key}'] = clean(e.value, changed);
          }
        }
        return out;
      }
      if (v is List) return [for (final x in v) clean(x, changed)];
      return v;
    }

    try {
      final changed = [false];
      final cleaned = clean(jsonDecode(body), changed);
      return changed[0] ? jsonEncode(cleaned) : body;
    } on Object {
      return body;
    }
  }

  /// Parses a pack file and, when a taxonomy is wired in, regroups it into the section tree.
  Future<WordPack> _parse(String body, String code) async {
    final pack = WordPack.parse(body, code: code);
    final load = taxonomy;
    if (load == null) return pack;
    try {
      final t = _tax ??= await load();
      // `code` is already a legacy pack code, and the topic-title file of a
      // base language carries the same name (zh_Hant included).
      final names = code == 'en' ? null : await sectionNames?.call(code);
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
      final body = await _fetch('levels');
      if (body == null) return const {};
      final j = jsonDecode(body);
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
      if (!await f.exists() || await f.length() > _maxBytes) return null;
      return await f.readAsString();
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
