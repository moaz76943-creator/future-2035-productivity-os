import 'dart:convert';

export 'github_word_packs.dart';

/// Pack file code for an app language tag (pt-BR -> pt, zh-TW -> zh_Hant).
String packCode(String tag) => tag == 'zh-TW' ? 'zh_Hant' : tag.split('-').first;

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
    this.sourceConcepts,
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

  /// The original catalog IDs after a display-only taxonomy regrouping.
  /// Remapped collisions are absent rather than guessed.
  final Map<String, String>? sourceConcepts;

  String? sourceConceptOf(String key) =>
      !items.containsKey(key) ? null : (sourceConcepts == null ? key : sourceConcepts![key]);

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
      sourceConcepts: sourceConcepts,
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

// The code of a language lives in
// lib/features/languages/domain/language_codes.dart, and only there. This
// file used to fold every tag to its base language, which hid en-GB,
// es-419, fr-CA and pt-PT from the picker and gave them base content. The
// old topic packs still have no dialect files, so they ask for
// `legacyPackCode` by name.

/// The meaning of one learned word, in the learner's language, or null when none is known.
///
/// Order: the app-language pack (same concept key), then that pack through the shared Arabic
/// meaning, then the word's own bridge in the app language when it is English, Hindi or Arabic
/// ([appCode]), then the app-language pack through the English bridge, Arabic itself only when
/// the app is Arabic, then English the same ways. Arabic is never a last resort for another app
/// language: a card must not silently come out in a language the learner did not choose, so the
/// word is left out instead. With [englishFallback] false (a pair chosen on purpose) English is not
/// used as a filler either, so both sides of every card are in the two chosen languages.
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
  bool englishFallback = true,
}) {
  final ar = learn.fallbackMeanings[key];
  final gloss = learn.glosses[key] ?? const <String, String>{};
  final viaEnglish = enKeyByWord[gloss['en']?.toLowerCase()];
  return mine.items[key] ??
      mineByArabic[ar] ??
      gloss[arabicApp ? 'ar' : appCode] ??
      (viaEnglish == null ? null : mine.items[viaEnglish]) ??
      (arabicApp ? ar : null) ??
      (englishFallback ? en.items[key] ?? enByArabic[ar] ?? gloss['en'] : null);
}

/// Concept keys of [learn] that also have a word in [mine]: a concept missing in one language of
/// the pair is hidden for that pair instead of showing an empty side.
Set<String> pairedKeys(WordPack learn, WordPack mine) =>
    learn.items.keys.where(mine.items.containsKey).toSet();

abstract interface class WordPackSource {
  Future<WordPack> load(String code);
}
