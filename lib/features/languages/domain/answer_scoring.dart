/// Grading a typed answer, by the same rule the content tools use.
///
/// The Python scorer that builds and checks dictation
/// (`df_addons/listening/scoring.py`) has always ignored what a learner
/// cannot hear: sentence punctuation and Arabic vowel marks. The phone
/// graded the full string instead, so the right sentence without its
/// final full stop — or with one vowel mark added — came back wrong,
/// measured on live Shahmukhi sentences on 2026-12-20. This file is that
/// Python rule carried over literally, and the three places that grade
/// typed text (dictation, typed correction, the lesson's typed check)
/// all consume it, so the phone cannot disagree with itself either.
///
/// The scope is deliberately narrow. Punctuation and Arabic diacritics
/// are the whole of it: no spelling pair is folded, there is no table of
/// language variants, and a word written in the other living convention
/// still does not match. Which conventions a language accepts is a
/// content decision for Omran, and quietly settling it in a scorer
/// would settle it everywhere at once. The final full stop chooses no
/// word form, which is exactly why this part needs no decision.
///
/// [normalizeAnswer] stays what it was. It also decides whether two
/// options are distinct enough to offer side by side, and there a vowel
/// mark or a full stop is a real difference between two records; only
/// grading typed text moves to the rule here.
///
/// Two honest distances from Python remain, both measured rather than
/// assumed, and neither is new. Dart's core library has no Unicode
/// normalization, so the NFC step Python runs first cannot run here: a
/// keyboard that emits decomposed accents (e plus a combining tone,
/// where the content stores one Vietnamese letter) still misses, as it
/// did before this file. And Dart's [String.toLowerCase] is not Python's
/// `lower` — it leaves a word-final Greek capital sigma as σ where
/// Python writes ς, so an answer typed in Greek capitals can miss here
/// where Python would pass it, while its plain i for İ is the kinder
/// of the two: Python's i plus combining dot matches nothing a Turkish
/// or Azerbaijani learner types. Case was
/// already the phone's own behavior; this change does not widen it.
library;

import '../../../core/text/apostrophe_fold.dart';
import 'language_codes.dart';

/// The content codes whose Arabic vowel marks the Python rule removes,
/// spelled as Python spells them. Tajik writes Cyrillic and Punjabi in
/// Gurmukhi is `pa`, so neither belongs here however close they sit.
const _arabicScript = {'ar', 'fa', 'ur', 'pa-Arab-PK'};

/// The codes Python scores without word spaces, because their writing
/// does not use them. A learner who adds spaces to a Thai or Japanese
/// sentence has typed the same sentence.
const _noSpace = {'ja', 'zh', 'zh_Hant', 'th'};

/// Everything Python replaces with a space: the whole punctuation
/// category, plus the seven symbols its explicit list names that Unicode
/// does not call punctuation (`< > | ^ + = ~`). The list's other
/// sixty-odd marks — CJK 。、，！？「」, Arabic ؟،؛۔, Armenian ։՞՜՝,
/// danda ।, inverted ¿¡, hyphen and dashes — are all category P already,
/// which is why Python checks the category and not the list alone: the
/// list never knew the fullwidth comma, and a Chinese learner who
/// omitted ， was marked wrong for a mark nobody hears.
///
/// The apostrophe is the one punctuation mark that survives, below.
/// What does not survive is worth knowing: a decimal comma and a decimal
/// point both become a space, so `3,5` matches `3 5` but never `35`; a
/// hyphen becomes a space, so `E-Mail` matches `E Mail` but not `EMail`;
/// Catalan `il·lusió` splits at the middle dot, so the dotless spelling
/// still fails while a spaced one passes; and `%`, `٪` and the prime in
/// `5′` simply go. That is the Python rule as it stands, carried over
/// rather than improved here, because a scorer that quietly fixes its
/// source is a second rule nobody measured.
final _punctuation = RegExp(r'[\p{P}<>\|\^+=~]', unicode: true);

/// An apostrophe standing alone, which is quotation residue. One
/// touching a letter or digit at either edge is part of the word and
/// stays: Afrikaans `'n`, Macedonian `'рж`, Punjabi `'ਤੇ`, Greek `απ'`,
/// Italian `po'`, French `l'école`. Python writes this with `\w`, which
/// is letters, digits and underscore — and the underscore has already
/// become a space above, while a combining mark is not a word character
/// there, so letters and digits are the whole test. Uzbek never reaches
/// this rule, because its two marks are letters in Unicode.
final _loneApostrophe = RegExp(r"(?<![\p{L}\p{N}])'(?![\p{L}\p{N}])", unicode: true);

/// Harakat, shadda, sukun and the rest of U+064B–U+065F, the superscript
/// alef, and tatweel. This range and no other: Vietnamese tones and Thai
/// tone marks are not Arabic diacritics, they carry the word's identity,
/// and they stay. So do Indic viramas and vowel signs, and so does every
/// Latin accent — the switches Python keeps for folding those are off by
/// default there and are not built here at all.
final _arabicDiacritics = RegExp('[\\u064B-\\u065F\\u0670\\u0640]');

/// Python's `\s`, spelled out because Dart's differs at the edges: Dart
/// counts a byte-order mark as space and misses the file separators and
/// next-line that Python collapses. Nobody types those on purpose, but
/// pasted text carries them, and the two scorers should not split over
/// a paste.
final _spaces = RegExp(
  '[\\t\\n\\v\\f\\r\\u001C-\\u001F \\u0085\\u00A0\\u1680\\u2000-\\u200A'
  '\\u2028\\u2029\\u202F\\u205F\\u3000]+',
);

/// One typed answer reduced to what grading compares, in Python's order.
///
/// [lang] is an app tag or a content code, whichever the caller holds;
/// the existing code table resolves it, which is what makes `zh-TW` land
/// on `zh_Hant` and `zh-CN` on `zh` instead of missing the no-space set
/// by a spelling. The apostrophe's encoding folds first, as it does in
/// both scorers, then the zero-width non-joiner becomes a word boundary
/// (it is one in Persian and Urdu) and the joiner goes. Both of those
/// have edges Python already has: a Persian `می‌روم` typed without its
/// non-joiner is one word against two and still misses, and a Malayalam
/// chillu typed as virama plus joiner loses the joiner, so it does not
/// become the atomic chillu the content stores.
String scoringKey(String text, {required String lang}) {
  final code = codesForTag(lang).content;
  var t = foldApostrophes(text, lang: code);
  t = t.replaceAll('\u200C', ' ').replaceAll('\u200D', '');
  t = t.replaceAllMapped(_punctuation, (m) => m[0] == "'" || m[0] == '\u2019' ? m[0]! : ' ');
  t = t.replaceAll(_loneApostrophe, ' ').toLowerCase();
  if (_arabicScript.contains(code)) t = t.replaceAll(_arabicDiacritics, '');
  t = t.replaceAll(_spaces, ' ').trim();
  // Python compares token lists, and for the no-space languages its
  // tokens are grapheme-ish clusters built deterministically from the
  // characters, spaces skipped. Two such token lists are equal exactly
  // when the spaceless strings are, so equality needs no clustering;
  // only a per-character score would, and the screens have nowhere
  // honest to show one (see below).
  return _noSpace.contains(code) ? t.replaceAll(' ', '') : t;
}

/// Whether [given] is [expected] once punctuation and Arabic diacritics
/// stop counting. This is Python's `exact`, and it is all the screens
/// get: Python also returns a word score, but the phone's outcomes are
/// correct, wrong, or judged by the learner, and the one score string
/// the interface ships counts questions in several of its translations,
/// so borrowing it for words would mislabel the number in those
/// languages. A word score waits for a string that says words.
bool answerMatches(String expected, String given, {required String lang}) =>
    scoringKey(expected, lang: lang) == scoringKey(given, lang: lang);

/// Whether [given] matches any spelling the record itself accepts.
bool answerMatchesAny(Iterable<String> accepted, String given, {required String lang}) {
  final key = scoringKey(given, lang: lang);
  return accepted.any((a) => scoringKey(a, lang: lang) == key);
}
