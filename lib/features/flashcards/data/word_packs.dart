import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;
import 'package:http/http.dart' as http;

import 'word_pack_store.dart';

/// Downloadable word lists by topic, one file per language, built by the helper
/// agents on the repository's `content-packs` branch. Only the chosen language
/// is fetched, on request; nothing about the user is sent and nothing is stored
/// except the cards the user adds.
class WordPack {
  const WordPack({
    required this.names,
    required this.items,
    this.emoji = const {},
    this.scale = 'CEFR',
    this.levels = const {},
    this.fallbackMeanings = const {},
    this.branchOrder = const [],
    this.isPartial = false,
  });

  /// True while only the first proficiency level is loaded (the rest follows).
  final bool isPartial;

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
      return WordPack(
        names: mapOfStrings(j['names']),
        items: parsedItems,
        emoji: mapOfStrings(j['emoji']),
        scale: scale,
        levels: resolvedLevels,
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
    for (final e in fallbackMeanings.entries)
      e.value: ?items[e.key],
  };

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

  static String _branchOf(String key) {
    final p = key.split('.');
    return p.length >= 2 ? '${p[0]}.${p[1]}' : key;
  }

  /// Only the first level (A1 / N5 / HSK1 / ...), ready to show at once while
  /// the rest is indexed. Returns this pack when it has a single level.
  WordPack firstLevel() {
    final counts = levelCounts();
    if (counts.length < 2) return this;
    final first = counts.keys.first;
    final keep = {
      for (final e in items.entries)
        if (levels[e.key] == first) e.key: e.value,
    };
    final branches = {for (final k in keep.keys) _branchOf(k)};
    return WordPack(
      names: {
        for (final e in names.entries)
          if (!e.key.contains('.') || branches.contains(e.key)) e.key: e.value,
      },
      items: keep,
      emoji: emoji,
      scale: scale,
      levels: {for (final k in keep.keys) k: first},
      fallbackMeanings: {
        for (final e in fallbackMeanings.entries)
          if (keep.containsKey(e.key)) e.key: e.value,
      },
      branchOrder: [
        for (final b in branchOrder)
          if (branches.contains(b)) b,
      ],
      isPartial: true,
    );
  }

  /// Words of one branch: concept key -> word (optionally filtered by level).
  Map<String, String> branch(String key, {String? level}) => {
    for (final e in items.entries)
      if (e.key.startsWith('$key.') && (level == null || levels[e.key] == level)) e.key: e.value,
  };
}

/// Pack file code for an app language tag (pt-BR -> pt, zh-TW -> zh_Hant).
String packCode(String tag) => tag == 'zh-TW' ? 'zh_Hant' : tag.split('-').first;

abstract interface class WordPackSource {
  Future<WordPack> load(String code);
}

/// A source that can show the first level at once and finish the rest later.
abstract interface class ProgressiveWordPackSource implements WordPackSource {
  /// Emits the first-level pack (when the file has levels), then the full pack.
  Stream<WordPack> loadProgressive(String code);
}

WordPack _parseInIsolate(({String body, String code}) a) => WordPack.parse(a.body, code: a.code);

class GithubWordPacks implements ProgressiveWordPackSource {
  GithubWordPacks({http.Client? client, WordPackStore? store})
    : _client = client ?? http.Client(),
      _store = store ?? FileWordPackStore();

  static const _base =
      'https://raw.githubusercontent.com/moaz76943-creator/future-2035-productivity-os/content-packs/packs';

  /// A saved copy older than this is refreshed quietly in the background.
  static const _stale = Duration(days: 7);

  final http.Client _client;
  final WordPackStore _store;
  final _cache = <String, WordPack>{};

  @override
  Future<WordPack> load(String code) => loadProgressive(code).last;

  @override
  Stream<WordPack> loadProgressive(String code) async* {
    if (_cache[code] case final p?) {
      yield p;
      return;
    }
    final saved = await _readSaved(code);
    if (saved != null) {
      final full = await compute(_parseInIsolate, (body: saved.body, code: code));
      if (full.items.isNotEmpty) {
        _cache[code] = full;
        if (DateTime.now().difference(saved.savedAt) > _stale) unawaited(_refresh(code));
        yield full;
        return;
      }
    }
    final body = await _download(code);
    if (body == null) {
      yield const WordPack(names: {}, items: {});
      return;
    }
    // Parsed off the main thread; the saved copy and the full pack are ready
    // before the first level is handed out, so cancelling early loses nothing.
    final full = await compute(_parseInIsolate, (body: body, code: code));
    _cache[code] = full;
    unawaited(_save(code, body));
    final first = full.firstLevel();
    if (!first.isPartial) {
      yield full;
      return;
    }
    yield first;
    yield full;
  }

  Future<String?> _download(String code) async {
    final r = await _client.get(Uri.parse('$_base/$code.json')).timeout(const Duration(seconds: 20));
    if (r.statusCode == 404) return null;
    if (r.statusCode != 200) throw http.ClientException('HTTP ${r.statusCode}');
    return utf8.decode(r.bodyBytes);
  }

  Future<StoredPack?> _readSaved(String code) async {
    try {
      return await _store.read(code);
    } catch (_) {
      return null;
    }
  }

  Future<void> _save(String code, String body) async {
    try {
      await _store.write(code, body);
    } catch (_) {}
  }

  Future<void> _refresh(String code) async {
    try {
      final body = await _download(code);
      if (body != null && WordPack.parse(body, code: code).items.isNotEmpty) {
        await _save(code, body);
      }
    } catch (_) {}
  }
}
