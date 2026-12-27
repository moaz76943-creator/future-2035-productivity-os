/// Reading normalized content records without pretending every optional
/// field exists.
///
/// The builder gives Dart one schema per section, but optional stays
/// optional on purpose: a German family may have no root, a Japanese number
/// may carry a kana reading, and most idiom files have no expression type.
/// These accessors return null or empty for absence, and screens render
/// absence as absence instead of inventing a value to fill a row.
library;

typedef Rec = Map<String, dynamic>;

extension RecordAccess on Rec {
  String? s(String k) {
    final v = this[k];
    return v is String && v.trim().isNotEmpty ? v : null;
  }

  int? i(String k) => this[k] is int ? this[k] as int : null;

  /// A scalar as text (numbers_time `input` is 0, "0.5" or "2 l").
  String? scalar(String k) {
    final v = this[k];
    return v is String || v is num ? '$v' : null;
  }

  List<String> strings(String k) => this[k] is List
      ? [
          for (final v in this[k] as List)
            if (v is String && v.isNotEmpty) v,
        ]
      : const [];

  List<Rec> maps(String k) => this[k] is List
      ? [
          for (final v in this[k] as List)
            if (v is Map) v.cast<String, dynamic>(),
        ]
      : const [];

  /// A nested record. Not called `map`: `Map.map` is an instance member,
  /// and an instance member always wins over an extension, so every call to
  /// the old name was a compile error nobody had run a compiler over yet.
  Rec? nested(String k) => this[k] is Map ? (this[k] as Map).cast<String, dynamic>() : null;

  /// CEFR wherever this section spells it, or null. Never derived.
  String? get cefr => s('cefr') ?? s('cefr_level');

  /// The explanation for [base] (`explanation`, `title`, `meaning`...) in
  /// the language it actually exists in.
  ///
  /// Returns the text with its tag, because direction belongs to the text:
  /// an Arabic-only explanation inside a German interface is laid out right
  /// to left, and the language screen has already said which language the
  /// explanations are in. Nothing here falls back silently in the sense of
  /// hiding it; it falls back visibly, in the other language's own script.
  ({String text, String tag})? explained(String base, String backCode) {
    final wantArabic = backCode == 'ar';
    final first = wantArabic ? ('${base}_ar', 'ar') : ('${base}_en', 'en');
    final second = wantArabic ? ('${base}_en', 'en') : ('${base}_ar', 'ar');
    for (final (key, tag) in [first, second]) {
      final v = s(key);
      if (v != null) return (text: v, tag: tag);
    }
    return null;
  }
}

/// Id keys per section, mirroring the builder's ID_KEY table. Progress and
/// cards address an item by this id, so it must be the content's own.
const sectionIdKeys = <String, String>{
  'words': 'id',
  'sentences': 'sentence_id',
  'verbs': 'verb_id',
  'conversations': 'dialogue_id',
  'collocations': 'collocation_id',
  'grammar': 'card_id',
  'graded_texts': 'text_id',
  'numbers_time': 'id',
  'word_families': 'family_id',
  'synonyms_antonyms': 'id',
  'common_errors': 'id',
  'idioms': 'id',
  'prepositions': 'id',
  'letters': 'id',
  'exercises': 'exercise_id',
  'listening': 'item_id',
  'stories': 'series_id',
  'goal_tracks': 'track_id',
};

String recordId(String sectionId, Rec r) => r.s(sectionIdKeys[sectionId] ?? 'id') ?? '';

/// Whether the phone can actually speak [tag], given the engine's languages.
///
/// Base-language matching is not enough, and Shahmukhi is why: a phone with
/// a Gurmukhi `pa-IN` voice would pass a base check for `pa-Arab-PK` and
/// then read Arabic script with the wrong voice, or not at all. A tag that
/// names a script needs that script; a tag that names a region accepts its
/// own region or an unregioned voice, never another region's accent. That
/// last rule hides listening for varieties whose only voice has a different
/// accent, which B3 flagged as Omran's call; hiding is the honest default
/// until he makes it.
bool voiceFor(String tag, List<String> available) {
  List<String> parts(String t) => t.replaceAll('_', '-').toLowerCase().split('-');
  final want = parts(tag);
  for (final a in available) {
    final have = parts(a);
    if (have.isEmpty || have.first != want.first) continue;
    // Script is the 4-letter part; region is 2 letters or 3 digits.
    String? pick(List<String> p, bool Function(String) f) {
      for (final x in p.skip(1)) {
        if (f(x)) return x;
      }
      return null;
    }

    final wantScript = pick(want, (x) => x.length == 4);
    final haveScript = pick(have, (x) => x.length == 4);
    if (wantScript != null && wantScript != haveScript) continue;
    final wantRegion = pick(want, (x) => x.length != 4);
    final haveRegion = pick(have, (x) => x.length != 4);
    if (wantRegion != null && haveRegion != null && wantRegion != haveRegion) continue;
    return true;
  }
  return false;
}
