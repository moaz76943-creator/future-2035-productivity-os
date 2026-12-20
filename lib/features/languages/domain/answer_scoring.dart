/// Grading a typed answer, by the same rule the content tools use.
///
/// The Python scorer that builds and checks dictation
/// (`df_addons/listening/scoring.py`) ignores what a learner cannot hear,
/// and the three places that grade typed text (dictation, typed
/// correction, the lesson's typed check) all consume this file, so the
/// phone cannot disagree with the content tools or with itself. The two
/// scorers carry one rule in one order; a fix that lands on only one side
/// recreates the drift measured on 2026-12-20, which is why the
/// punctuation breaks below were fixed in both at once.
///
/// A mark inside a word is not sentence punctuation, and that difference
/// is the whole of the 2026-12-20 repair (SCORER_PUNCTUATION_BREAKS).
/// The old rule turned every mark into a space, so it split words it
/// meant to forgive: Armenian puts its question mark inside the word
/// being asked about, and `Ո՞ւր` became two words, which meant dropping
/// the mark still failed in 1,787 of the 5,000 hy sentences. Each mark
/// here is judged from its own language instead. The Armenian marks
/// vanish, because they are sentence punctuation in an Armenian
/// position. Catalan `il·lusió` keeps its dot, because the dot is
/// spelling that tells `cel·la` from `cella`. A decimal comma stays in
/// its number. The Persian non-joiner and the hyphen become an optional
/// boundary, because dropping either one, spacing it, or typing it are
/// three writings of one word. And a Malayalam chillu folds only its
/// encoding, because the letter itself is real. How far Arabic vowel
/// marks are forgiven — the shadda in particular — is a product decision
/// recorded in the slice's report, and nothing here settles it.
///
/// The scope stays deliberately narrow beyond that. No spelling pair is
/// folded and there is no table of language variants, so a word written
/// in the other living convention still does not match. Which conventions
/// a language accepts is a content decision for Omran, and quietly
/// settling it in a scorer would settle it everywhere at once.
///
/// [normalizeAnswer] stays what it was. It also decides whether two
/// options are distinct enough to offer side by side, and there a vowel
/// mark or a full stop is a real difference between two records; only
/// grading typed text moves to the rule here.
///
/// The last distance from Python closed on 2026-12-20 as well
/// (SCORER_INPUT_NFC). Dart's core library has no Unicode normalization,
/// so the NFC step Python runs first could not run here, and a keyboard
/// that emits a decomposed letter missed content that stores it whole:
/// the Urdu izafat hamza fell into the diacritics range below and
/// vanished, which marked a learner wrong for the right shape. Both
/// sides now normalize the expected text and the typed text before
/// anything else, from tables generated out of Python's own Unicode
/// data, so one shape cannot be punished for its encoding. That is
/// encoding only. A tone left out is still left out, the shadda decision
/// above is untouched, and no spelling convention arrives disguised as
/// normalization. Case does not differ either, because [_lower] writes
/// the Turkish and Greek rules out in both scorers instead of trusting
/// either library.
library;

import '../../../core/text/apostrophe_fold.dart';
import '../../../core/text/unicode_nfc.dart';
import 'language_codes.dart';

/// The content codes whose Arabic vowel marks the Python rule removes,
/// spelled as Python spells them. Tajik writes Cyrillic and Punjabi in
/// Gurmukhi is `pa`, so neither belongs here however close they sit.
const _arabicScript = {'ar', 'fa', 'ur', 'pa-Arab-PK'};

/// The codes Python scores without word spaces, because their writing
/// does not use them. A learner who adds spaces to a Thai or Japanese
/// sentence has typed the same sentence.
const _noSpace = {'ja', 'zh', 'zh_Hant', 'th'};

/// The optional boundary inside a scoring key. A hyphen between letters
/// and an Arabic-script non-joiner both become this one character, and
/// [_keysMatch] accepts it as a space, as nothing, or as itself — so
/// `E Mail` no longer passes while `EMail` fails, and `می روم` does not
/// start failing just because `میروم` stopped.
const _optional = '\u200C';

/// A Malayalam chillu in its old encoding, base plus virama plus joiner,
/// against the atomic letter the content stores (8,585 atomic chillus in
/// the ml sentences, and no joiner at all). Keyboards produce either, so
/// the difference grades the keyboard rather than the learner, exactly
/// like an apostrophe's encoding.
const _chillu = {
  '\u0D23\u0D4D\u200D': '\u0D7A',
  '\u0D28\u0D4D\u200D': '\u0D7B',
  '\u0D30\u0D4D\u200D': '\u0D7C',
  '\u0D32\u0D4D\u200D': '\u0D7D',
  '\u0D33\u0D4D\u200D': '\u0D7E',
  '\u0D15\u0D4D\u200D': '\u0D7F',
};

/// Armenian emphasis ՛, exclamation ՜ and question ՞, which sit on the
/// stressed letter inside the word. They vanish the way ؟ vanishes. The
/// comma ՝ and the full stop ։ stand at a boundary like anyone else's,
/// so they still become a space below.
final _armenianInner = RegExp('[\u055B\u055C\u055E]');

/// The dot of Catalan `l·l` in the shapes keyboards produce. Only `l` on
/// both sides counts, which is what leaves the Greek ano teleia and the
/// Chinese name separator to ordinary punctuation.
final _elaGeminada = RegExp(r'([lL])[\u00B7\u2022\u2027.]([lL])');

/// One number with its separators. Arabic ٫ and ٬ are explicit, so they
/// carry no ambiguity; a point and a comma swap roles between languages
/// (`45,000` counts thousands in Swahili, `3,5` is a decimal in German),
/// so [_number] judges by shape rather than by a table of languages.
final _numberRun = RegExp(
  r'\p{Nd}+(?:[.,\u066B\u066C]\p{Nd}+)+',
  unicode: true,
);

/// The hyphens keyboards and autocorrect produce: hyphen, non-breaking
/// hyphen, en dash, the Armenian ֊, and minus. The em dash is not one of
/// them, because it separates clauses in Russian and Ukrainian.
final _hyphens = RegExp('[\u2010\u2011\u2013\u058A\u2212]');

/// Python's explicit punctuation list. The category check below does most
/// of the work — the list never knew the fullwidth comma, and a Chinese
/// learner who omitted ， was marked wrong for a mark nobody hears — but
/// the list still names symbols Unicode does not call punctuation.
const _punctList =
    '.,!?;:…«»"“”()[]{}<>|/\\@#%^&*_+=~·•—–-'
    '。、！？：；「」『』（）【】・؟،؛۔٪٫٬।॥։՞՜՝჻·';

final _digit = RegExp(r'^\p{Nd}$', unicode: true);

/// A letter, a digit, or a combining mark. The virama before the hyphen
/// in Hindi `माता-पिता` is no word character to a regex, but it is inside
/// the word beyond any doubt.
final _wordChar = RegExp(r'^[\p{L}\p{N}\p{M}]$', unicode: true);
final _letter = RegExp(r'^\p{L}$', unicode: true);
final _mark = RegExp(r'^\p{M}$', unicode: true);
final _punct = RegExp(r'^\p{P}$', unicode: true);

bool _is(RegExp re, String c) => c.isNotEmpty && re.hasMatch(c);

bool _arabic(String c) {
  if (c.isEmpty) return false;
  final n = c.runes.first;
  return (n >= 0x0600 && n <= 0x06FF) ||
      (n >= 0x0750 && n <= 0x077F) ||
      (n >= 0x08A0 && n <= 0x08FF) ||
      (n >= 0xFB50 && n <= 0xFDFF) ||
      (n >= 0xFE70 && n <= 0xFEFF);
}

/// One number's separators, resolved by shape. Groups of three all the
/// way after the first are thousands and lose their separators, so
/// `45,000` meets `45000`; otherwise the last separator is the decimal
/// one, written `,`, and the earlier ones go, so `1.234,56`,
/// `1,234.56` and `1234,56` are one number while `3,5` is neither `35`
/// nor `3 5`. The named price is German `3,500` meaning 3.5, which
/// reads as thousands here, because no shape tells it apart from 3500
/// written with a thousands comma.
String _number(String s) {
  if (s.contains('\u066B')) {
    final at = s.lastIndexOf('\u066B');
    return '${s.substring(0, at).replaceAll(RegExp(r'[.,\u066B\u066C]'), '')}'
        ',${s.substring(at + 1)}';
  }
  s = s.replaceAll('\u066C', '');
  if (!s.contains('.') && !s.contains(',')) return s;
  final groups = s.split(RegExp(r'[.,]'));
  if (groups.first.length <= 3 && groups.skip(1).every((g) => g.length == 3)) {
    return groups.join();
  }
  return '${groups.sublist(0, groups.length - 1).join()},${groups.last}';
}

/// Every mark judged by its neighbours: kept, dropped, made an optional
/// boundary, or turned into the space sentence punctuation deserves.
String _marks(String input) {
  var t = input;
  _chillu.forEach((old, atomic) => t = t.replaceAll(old, atomic));
  t = t.replaceAll(_armenianInner, '');
  // A keyboard's plain point or bullet folds to ·, while dropping the
  // dot or spacing it stays an error, because cel·la is not cella.
  t = t.replaceAllMapped(_elaGeminada, (m) => '${m[1]}\u00B7${m[2]}');
  t = t.replaceAllMapped(_numberRun, (m) => _number(m[0]!));
  t = t.replaceAll(_hyphens, '-').replaceAll('\u066A', '%');
  final chars = t.runes.map(String.fromCharCode).toList();
  final out = StringBuffer();
  for (var i = 0; i < chars.length; i++) {
    final c = chars[i];
    final a = i > 0 ? chars[i - 1] : '';
    final b = i + 1 < chars.length ? chars[i + 1] : '';
    if (c == '\u200D') continue; // a remaining joiner shapes, it does not mean
    if (c == '\u200C') {
      // In Arabic script this is an invisible morpheme boundary (3,302 of
      // the fa sentences), so dropping it and spacing it both pass. After
      // a virama in kn/te/ml/bn it only stops a ligature inside one word,
      // and writing it as a space, as the old rule did, split
      // ಬಸ್‌ನಲ್ಲಿ in two. There it simply goes.
      if (_arabic(a) && _arabic(b)) out.write(_optional);
      continue;
    }
    if (c == '-') {
      if (_is(_digit, a) && _is(_digit, b)) {
        out.write('-'); // a range, 3-5: neither 35 nor 3 5
      } else if (_is(_wordChar, a) && _is(_wordChar, b)) {
        out.write(_optional);
      } else if (_is(_digit, b) && !_is(_wordChar, a)) {
        out.write('-'); // a sign: -5 is not 5
      } else {
        out.write(' ');
      }
      continue;
    }
    if (c == '\u00B7' &&
        'lL'.contains(a) &&
        a.isNotEmpty &&
        'lL'.contains(b) &&
        b.isNotEmpty) {
      out.write(c);
      continue;
    }
    if (',:/'.contains(c) && _is(_digit, a) && _is(_digit, b)) {
      out.write(c); // 3,5, 7:30 and 1/2 are numbers, not punctuation
      continue;
    }
    if (c == '%' && (_is(_digit, a) || _is(_digit, b))) {
      out.write(c); // 50%, and Turkish %50: meaning, not decoration
      continue;
    }
    if (c == '\u2032' && _is(_digit, a)) {
      out.write("'"); // 5′ of minutes, where a keyboard gives '
      continue;
    }
    out.write(
      _punctList.contains(c) || (_is(_punct, c) && c != "'" && c != '\u2019')
          ? ' '
          : c,
    );
  }
  return out.toString();
}

/// Case, with Turkish and Greek spelled out rather than left to a library.
///
/// Turkish capital I lowers to ı and not to i, so the content's `Islak`
/// (16 tr sentences open with a capital I) used to become `islak` and fail a learner who typed
/// `ıslak`; Python's `lower` also turns İ into an i with a combining dot
/// that matches nothing anyone types, which was 277 of the corpus
/// differences between the scorers. A word-final capital sigma is ς,
/// where Dart alone leaves σ. Writing both rules in both scorers is what
/// closes the gap, and a small σ typed at the end of a word stays the
/// error it is, because only the capital is rewritten here.
String _lower(String input, String code) {
  var t = input;
  if (code == 'tr' || code == 'az') t = t.replaceAll('I', '\u0131');
  t = t.replaceAll('\u0130', 'i');
  final chars = t.runes.map(String.fromCharCode).toList();
  bool ignorable(String c) => c == _optional || c == "'" || _is(_mark, c);
  for (var i = 0; i < chars.length; i++) {
    if (chars[i] != '\u03A3') continue;
    var j = i - 1;
    while (j >= 0 && ignorable(chars[j])) {
      j--;
    }
    var k = i + 1;
    while (k < chars.length && ignorable(chars[k])) {
      k++;
    }
    if (j >= 0 &&
        _is(_letter, chars[j]) &&
        !(k < chars.length && _is(_letter, chars[k]))) {
      chars[i] = '\u03C2';
    }
  }
  return chars.join().toLowerCase();
}

/// An apostrophe standing alone, which is quotation residue. One
/// touching a letter or digit at either edge is part of the word and
/// stays: Afrikaans `'n`, Macedonian `'рж`, Punjabi `'ਤੇ`, Greek `αп'`,
/// Italian `po'`, French `l'école`. Python writes this with `\w`, which
/// is letters, digits and underscore — and the underscore has already
/// become a space above, while a combining mark is not a word character
/// there, so letters and digits are the whole test. Uzbek never reaches
/// this rule, because its two marks are letters in Unicode.
final _loneApostrophe = RegExp(
  r"(?<![\p{L}\p{N}])'(?![\p{L}\p{N}])",
  unicode: true,
);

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
/// by a spelling. The key may still hold an optional boundary, so two
/// keys are compared through [_keysMatch] and not with `==`.
String scoringKey(String text, {required String lang}) {
  final code = codesForTag(lang).content;
  // Python's first step, in Python's place: before the apostrophes and
  // well before the diacritics range, which is what keeps a decomposed
  // izafat hamza a letter instead of a mark to delete. Every caller
  // passes through here, expected and typed alike, so no screen can
  // normalize one side and forget the other.
  var t = foldApostrophes(normalizeNfc(text), lang: code);
  t = _marks(t).replaceAll(_loneApostrophe, ' ');
  t = _lower(t, code);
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

/// Whether two keys agree once an optional boundary may be itself, a
/// space, or nothing. The match runs both ways, so a hyphen a learner
/// adds where the content has none passes the way dropping one does. An
/// ordinary space is optional nowhere else: `alot` is not `a lot`, and
/// `buku buku` only meets the content because the content itself wrote
/// `buku-buku` with its hyphen.
bool _keysMatch(String a, String b) {
  final x = a.runes.map(String.fromCharCode).toList();
  final y = b.runes.map(String.fromCharCode).toList();
  final seen = <int, bool>{};
  bool go(int i, int j) {
    final key = i * (y.length + 1) + j;
    final cached = seen[key];
    if (cached != null) return cached;
    seen[key] = false; // a cycle through optional marks cannot succeed
    bool result;
    if (i < x.length && x[i] == _optional) {
      result =
          go(i + 1, j) ||
          (j < y.length &&
              (y[j] == _optional || y[j] == ' ') &&
              go(i + 1, j + 1));
    } else if (j < y.length && y[j] == _optional) {
      result =
          go(i, j + 1) || (i < x.length && x[i] == ' ' && go(i + 1, j + 1));
    } else if (i == x.length || j == y.length) {
      result = i == x.length && j == y.length;
    } else {
      result = x[i] == y[j] && go(i + 1, j + 1);
    }
    return seen[key] = result;
  }

  return go(0, 0);
}

/// Whether [given] is [expected] once punctuation and Arabic diacritics
/// stop counting. This is Python's `exact`, and it is all the screens
/// get: Python also returns a word score, but the phone's outcomes are
/// correct, wrong, or judged by the learner, and the one score string
/// the interface ships counts questions in several of its translations,
/// so borrowing it for words would mislabel the number in those
/// languages. A word score waits for a string that says words.
bool answerMatches(String expected, String given, {required String lang}) =>
    _keysMatch(scoringKey(expected, lang: lang), scoringKey(given, lang: lang));

/// Whether [given] matches any spelling the record itself accepts.
bool answerMatchesAny(
  Iterable<String> accepted,
  String given, {
  required String lang,
}) {
  final key = scoringKey(given, lang: lang);
  return accepted.any((a) => _keysMatch(scoringKey(a, lang: lang), key));
}
