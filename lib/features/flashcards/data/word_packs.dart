import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Downloadable word lists by topic, one file per language, built by the helper
/// agents on the repository's `content-packs` branch. Only the chosen language
/// is fetched, on request; nothing about the user is sent. The downloaded file is
/// kept on the phone so the list also opens offline.
class WordPack {
  const WordPack({
    required this.names,
    required this.items,
    this.emoji = const {},
    this.scale = 'CEFR',
    this.levels = const {},
    this.fallbackMeanings = const {},
    this.glosses = const {},
    this.branchOrder = const [],
  });

  /// 'home' and 'home.kitchen' -> title.
  final Map<String, String> names;

  /// 'home.kitchen.fridge' -> word.
  final Map<String, String> items;
  final Map<String, String> emoji;

  /// Proficiency scale name ('CEFR', 'JLPT', 'HSK', 'TOPIK').
  final String scale;

  /// 'home.kitchen.fridge' -> proficiency label ('A1', 'N5', 'HSK1', ...).
  final Map<String, String> levels;

  /// Fallback meanings embedded in legacy list packs when target/en keys differ.
  final Map<String, String> fallbackMeanings;

  /// Meaning bridges of list words that have no shared concept key:
  /// key -> {'en': ..., 'hi': ..., 'ar': ...} (any subset), written by the pack agents.
  final Map<String, Map<String, String>> glosses;

  /// Branch ids ('home.kitchen') of list packs, in file order. List packs carry
  /// no titles, so their branches are listed here instead of in [names].
  final List<String> branchOrder;

  static const _levelOrder = [
    'A1',
    'A2',
    'B1',
    'B2',
    'C1',
    'C2',
    'N5',
    'N4',
    'N3',
    'N2',
    'N1',
    'HSK1',
    'HSK2',
    'HSK3',
    'HSK4',
    'HSK5',
    'HSK6',
    'TOPIK1',
    'TOPIK2',
    'TOPIK3',
    'TOPIK4',
    'TOPIK5',
    'TOPIK6',
  ];

  static (String, List<String>) _scaleFor(String code) {
    final base = code.split('-').first.toLowerCase();
    return switch (base) {
      'ja' => ('JLPT', const ['N5', 'N4', 'N3', 'N2', 'N1', 'N1']),
      'zh' || 'zh_hant' => ('HSK', const ['HSK1', 'HSK2', 'HSK3', 'HSK4', 'HSK5', 'HSK6']),
      'ko' => ('TOPIK', const ['TOPIK1', 'TOPIK2', 'TOPIK3', 'TOPIK4', 'TOPIK5', 'TOPIK6']),
      _ => ('CEFR', const ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']),
    };
  }

  static WordPack parse(String body, {String? code}) {
    final j = jsonDecode(body);
    if (j is! Map) return const WordPack(names: {}, items: {});

    Map<String, String> mapOfStrings(Object? v) => {
      if (v is Map)
        for (final e in v.entries)
          if (e.value is String && '${e.value}'.trim().isNotEmpty) '${e.key}': '${e.value}'.trim(),
    };

    final langCode = '${j['lang'] ?? code ?? ''}'.trim();
    final (defaultScale, labels) = _scaleFor(langCode);
    final rawScale = '${j['scale'] ?? ''}'.trim();
    final scale = rawScale.isEmpty ? defaultScale : rawScale;
    final rawLevels = mapOfStrings(j['levels']);

    String labelFor(int? rawLvl, int pos) {
      final slot = rawLvl != null
          ? rawLvl - 1
          : (pos < 12 ? 0 : (pos < 24 ? 1 : (pos < 36 ? 2 : 3)));
      return labels[slot.clamp(0, labels.length - 1)];
    }

    final rawItems = j['items'];
    if (rawItems is Map) {
      final parsedItems = mapOfStrings(rawItems);
      final resolvedLevels = <String, String>{};
      final counts = <String, int>{};
      for (final key in parsedItems.keys) {
        final parts = key.split('.');
        final b = parts.length >= 2 ? '${parts[0]}.${parts[1]}' : key;
        final pos = counts[b] ?? 0;
        counts[b] = pos + 1;
        resolvedLevels[key] = rawLevels[key] ?? labelFor(null, pos);
      }
      // Converted list packs keep each word's Arabic meaning (the last fallback) and
      // may have no topic names yet: their branches come from the item keys.
      final glosses = <String, Map<String, String>>{};
      if (j['gloss'] case final Map<dynamic, dynamic> g) {
        for (final e in g.entries) {
          if (!parsedItems.containsKey('${e.key}')) continue;
          final m = mapOfStrings(e.value);
          if (m.isNotEmpty) glosses['${e.key}'] = m;
        }
      }
      return WordPack(
        names: mapOfStrings(j['names']),
        items: parsedItems,
        emoji: mapOfStrings(j['emoji']),
        scale: scale,
        levels: resolvedLevels,
        fallbackMeanings: {
          for (final e in glosses.entries)
            if (e.value['ar'] != null) e.key: e.value['ar']!,
          for (final e in mapOfStrings(j['ar']).entries)
            if (parsedItems.containsKey(e.key)) e.key: e.value,
        },
        glosses: glosses,
        branchOrder: [...counts.keys],
      );
    }

    final parsedNames = mapOfStrings(j['names']);
    final branches = <String>[];
    final parsedItems = <String, String>{};
    final resolvedLevels = <String, String>{};
    final fallbacks = <String, String>{};
    final counts = <String, int>{};
    if (rawItems is List) {
      for (var i = 0; i < rawItems.length; i++) {
        final entry = rawItems[i];
        if (entry is! Map) continue;
        final target = '${entry['target'] ?? ''}'.trim();
        if (target.isEmpty) continue;
        final main = '${entry['main'] ?? 'general'}'.trim();
        final sub = '${entry['sub'] ?? 'core'}'.trim();
        final id = '${entry['id'] ?? 'item_$i'}'.trim();
        final branchKey = '$main.$sub';
        final itemKey = '$branchKey.$id';
        final pos = counts[branchKey] ?? 0;
        if (pos == 0) branches.add(branchKey);
        counts[branchKey] = pos + 1;
        parsedItems[itemKey] = target;
        final lvlInt = int.tryParse('${entry['lvl'] ?? ''}'.trim());
        resolvedLevels[itemKey] = rawLevels[itemKey] ?? labelFor(lvlInt, pos);
        // No invented titles (raw ids such as 'study_and_work'): the screen
        // shows a translated topic name instead.
        final ar = '${entry['ar'] ?? ''}'.trim();
        if (ar.isNotEmpty) fallbacks[itemKey] = ar;
      }
    }

    return WordPack(
      names: parsedNames,
      items: parsedItems,
      emoji: mapOfStrings(j['emoji']),
      scale: scale,
      levels: resolvedLevels,
      fallbackMeanings: fallbacks,
      branchOrder: branches,
    );
  }

  /// This pack with the shared per-concept CEFR levels (`packs/levels.json`, computed once for every
  /// language). Only CEFR packs take them; a word without a shared level keeps its own.
  WordPack withSharedLevels(Map<String, String> shared) {
    if (scale != 'CEFR' || shared.isEmpty) return this;
    return WordPack(
      names: names,
      items: items,
      emoji: emoji,
      scale: scale,
      levels: {for (final k in items.keys) k: shared[k] ?? levels[k] ?? ''},
      fallbackMeanings: fallbackMeanings,
      glosses: glosses,
      branchOrder: branchOrder,
    );
  }

  /// Topic ids in file order ('home'), each with its branch ids ('home.kitchen').
  Map<String, List<String>> tree() {
    final t = <String, List<String>>{};
    for (final k in [...names.keys.where((k) => k.contains('.')), ...branchOrder]) {
      final list = t.putIfAbsent(k.split('.').first, () => []);
      if (!list.contains(k)) list.add(k);
    }
    return t;
  }

  /// This pack's word for an Arabic meaning (list packs share Arabic meanings),
  /// so a word can be explained in the app language even when ids differ.
  Map<String, String> byArabic() => {
    for (final e in fallbackMeanings.entries) e.value: ?items[e.key],
  };

  /// Concept key of a word, by its lower-cased text (first one wins): lets an English gloss
  /// ('bike lane') find the same concept in the app-language pack.
  Map<String, String> keyByWord() {
    final out = <String, String>{};
    for (final e in items.entries) {
      out.putIfAbsent(e.value.toLowerCase(), () => e.key);
    }
    return out;
  }

  /// Available proficiency levels in canonical order with word counts.
  Map<String, int> levelCounts() {
    final raw = <String, int>{};
    for (final k in items.keys) {
      final lv = levels[k];
      if (lv != null && lv.isNotEmpty) raw[lv] = (raw[lv] ?? 0) + 1;
    }
    final keys = raw.keys.toList()
      ..sort((a, b) {
        final ia = _levelOrder.indexOf(a);
        final ib = _levelOrder.indexOf(b);
        if (ia != -1 && ib != -1) return ia.compareTo(ib);
        if (ia != -1) return -1;
        if (ib != -1) return 1;
        return a.compareTo(b);
      });
    return {for (final k in keys) k: raw[k]!};
  }

  /// Words of one branch: concept key -> word (optionally filtered by level).
  Map<String, String> branch(String key, {String? level}) => {
    for (final e in items.entries)
      if (e.key.startsWith('$key.') && (level == null || levels[e.key] == level)) e.key: e.value,
  };
}

/// Pack file code for an app language tag (pt-BR -> pt, zh-TW -> zh_Hant).
String packCode(String tag) => tag == 'zh-TW' ? 'zh_Hant' : tag.split('-').first;

/// The meaning of one learned word, in the learner's language, or null when none is known.
///
/// Order: the app-language pack (same concept key), then that pack through the shared Arabic
/// meaning, then the word's own bridge in the app language when it is English, Hindi or Arabic
/// ([appCode]), then the app-language pack through the English bridge, Arabic itself only when
/// the app is Arabic, then English the same ways. Arabic is never a last resort for another app
/// language: a card must not silently come out in a language the learner did not choose, so the
/// word is left out instead.
String? packMeaning(
  String key, {
  required WordPack learn,
  required WordPack mine,
  required WordPack en,
  required bool arabicApp,
  required Map<String, String> mineByArabic,
  required Map<String, String> enByArabic,
  String appCode = '',
  Map<String, String> enKeyByWord = const {},
}) {
  final ar = learn.fallbackMeanings[key];
  final gloss = learn.glosses[key] ?? const <String, String>{};
  final viaEnglish = enKeyByWord[gloss['en']?.toLowerCase()];
  return mine.items[key] ??
      mineByArabic[ar] ??
      gloss[arabicApp ? 'ar' : appCode] ??
      (viaEnglish == null ? null : mine.items[viaEnglish]) ??
      (arabicApp ? ar : null) ??
      en.items[key] ??
      enByArabic[ar] ??
      gloss['en'];
}

/// Concept keys of [learn] that also have a word in [mine]: a concept missing in one language of
/// the pair is hidden for that pair instead of showing an empty side.
Set<String> pairedKeys(WordPack learn, WordPack mine) =>
    learn.items.keys.where(mine.items.containsKey).toSet();

abstract interface class WordPackSource {
  Future<WordPack> load(String code);
}

/// Loads packs from the content-packs branch and keeps each downloaded file on the phone,
/// so a language opens at once (also offline); a saved copy is refreshed quietly in the
/// background once per app run.
class GithubWordPacks implements WordPackSource {
  GithubWordPacks({http.Client? client, Future<Directory> Function()? storage})
    : _client = client ?? http.Client(),
      _storage = storage ?? getApplicationSupportDirectory;

  static const _base =
      'https://raw.githubusercontent.com/moaz76943-creator/future-2035-productivity-os/content-packs/packs';
  final http.Client _client;
  final Future<Directory> Function() _storage;
  final _cache = <String, WordPack>{};
  final _pending = <String, Future<WordPack>>{};

  @override
  Future<WordPack> load(String code) async {
    if (_cache[code] case final p?) return p;
    final saved = await _readSaved(code);
    if (saved != null) {
      try {
        final pack = _cache[code] = WordPack.parse(saved, code: code);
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
    final pack = _cache[code] = WordPack.parse(body, code: code);
    await _save(code, body);
    return pack;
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
      return _levels = {
        for (final e in (j['levels'] as Map).entries)
          if (e.value is String) '${e.key}': e.value as String,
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
