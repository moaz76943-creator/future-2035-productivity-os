/// The one table that maps an app language tag to every other code the app
/// needs for it (INTEGRATION_PLAN step 0).
///
/// Before this table, `packCode` in word_packs.dart folded every tag to its
/// base language (`tag.split('-').first`), so en-GB, es-419, fr-CA and pt-PT
/// silently got base-language content and the pack picker hid the dialects
/// altogether. Dialect content is real content here: en_GB words are not en
/// words, and a code must never throw the region away unless the thing it
/// names genuinely has no dialect files. That last case still exists, and
/// it is spelled [LanguageCodes.legacyPack] so nobody mistakes it for the
/// general rule.
///
/// This file is pure Dart on purpose: the pack picker, deck grouping,
/// taxonomy titles, conjugation and speech all read it, and none of them
/// should drag in Flutter to ask what a code is.
library;

/// Every code of one app language.
class LanguageCodes {
  const LanguageCodes({
    required this.tag,
    required this.content,
    required this.taxonomyNames,
    required this.speech,
    required this.legacyPack,
    this.handRules,
  });

  /// BCP-47 tag as persisted in settings and on decks, e.g. `pa-Arab-PK`.
  final String tag;

  /// Directory of this language in the content-v2 packs, e.g. `en_GB`,
  /// `tg-TJ`, `pa-Arab-PK`. Content codes keep the spelling the content
  /// builder uses; this table is the only place that knows both spellings.
  final String content;

  /// File of `assets/taxonomy/names/<code>.json` (translated topic titles).
  /// Topic titles have no dialect files, so the English varieties share
  /// `en` and es-419 shares `es`; nn, ceb, tg and pa_Arab have their own
  /// codes because a Bokmål or Gurmukhi title list is not theirs. A missing
  /// file shows English titles (loadSectionNames), never a wrong script.
  final String taxonomyNames;

  /// Tag handed to the phone's text-to-speech. Always the full tag: the
  /// script guesser in speech_language.dart reads Shahmukhi as Arabic and
  /// Tajik Cyrillic as Russian, so content must say its language out loud.
  final String speech;

  /// File of the OLD topic packs on the content-packs branch. Those packs
  /// have no dialect files, so this one field does fall back to the base
  /// language — explicitly, and only for them. The old sheet therefore
  /// shows base words for a dialect until the content-v2 screen replaces
  /// it; identity (picker, decks, grouping) never uses this field.
  final String legacyPack;

  /// Hand-written conjugation rules that may speak for this language, or
  /// null. The rules were written for en/es/fr/ar as such: Spanish rules
  /// conjugate vosotros, so they must not answer for es-419. The verb data
  /// in content-v2 replaces the rules wherever it exists.
  final String? handRules;

  @override
  String toString() => 'LanguageCodes($tag -> $content)';
}

/// Content codes that derivation cannot produce. Everything else derives
/// from the tag (`en-GB` -> `en_GB`, `de` -> `de`), so a future language
/// needs an entry here only when its content directory is spelled oddly.
const _contentExceptions = <String, String>{
  'pt-BR': 'pt', // Brazilian Portuguese is the base content, pt-PT the delta
  'zh-CN': 'zh',
  'zh-TW': 'zh_Hant', // script, not country: Hong Kong reads the same files
  'hi-IN': 'hi',
  'tg-TJ': 'tg-TJ', // content keeps the hyphen; the app code is plain tg
  'pa-Arab-PK': 'pa-Arab-PK',
};

/// Taxonomy title files that derivation cannot produce. Varieties without
/// their own title list point at the list they genuinely share.
const _namesExceptions = <String, String>{
  'zh-TW': 'zh_Hant',
  'tg-TJ': 'tg',
  'pa-Arab-PK': 'pa_Arab',
};

/// Hand rules by tag. Absent means the rules do not speak for that language.
const _handRules = <String, String>{
  'en': 'en',
  'en-GB': 'en',
  'en-US': 'en',
  'en-CA': 'en',
  'en-AU': 'en',
  'en-NZ': 'en',
  'en-IE': 'en',
  'en-ZA': 'en',
  'es': 'es', // not es-419: these rules conjugate vosotros
  'fr': 'fr',
  'fr-CA': 'fr',
  'ar': 'ar',
};

String _base(String tag) => tag.split(RegExp('[-_]')).first.toLowerCase();

/// The codes of [tag]. Unknown tags (a deck set to a phone language the app
/// does not ship) still derive sensibly instead of crashing a screen.
LanguageCodes codesForTag(String tag) {
  final t = tag.trim();
  final base = _base(t);
  return LanguageCodes(
    tag: t,
    content: _contentExceptions[t] ?? t.replaceAll('-', '_'),
    // A variety shares its base list unless the table says it has its own.
    taxonomyNames: _namesExceptions[t] ?? base,
    speech: t,
    legacyPack: t == 'zh-TW' ? 'zh_Hant' : base,
    handRules: _handRules[t],
  );
}

/// Content-v2 directory of [tag] (`en-GB` -> `en_GB`, never `en`).
String contentCodeForTag(String tag) => codesForTag(tag).content;

/// Old topic-pack file of [tag]. Base-language fallback lives here and
/// nowhere else; see [LanguageCodes.legacyPack].
String legacyPackCode(String tag) => codesForTag(tag).legacyPack;

/// True when two tags are the same learning language. Identity is the
/// content code, so `zh-TW` and a deck saved as `zh_Hant` meet, while en
/// and en-GB stay two languages.
bool sameLearningLanguage(String a, String b) =>
    a.trim().isNotEmpty && contentCodeForTag(a) == contentCodeForTag(b.replaceAll('_', '-'));
