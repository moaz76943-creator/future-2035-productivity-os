/// Folding apostrophe *encodings* for comparison, never the apostrophe.
///
/// The same Ukrainian word ships as `люб'язний` (U+0027) in one record and
/// `люб’язний` (U+2019) in another, `пʼять` also occurs with the `ʼ`
/// (U+02BC) its letter card teaches, and most text uses neither that nor
/// the card's mark consistently. A learner who types any of the
/// three has typed the right word; which one appears depends on the
/// keyboard and on whether smart quotes are on, and neither is something
/// a lesson should grade. So comparison folds the encoding and keeps the
/// mark. Presence and position still count, because in several of these
/// languages the mark is a letter and losing it makes another word: Uzbek
/// `qoʻl` (hand) against `qol` (stay), Swahili `ng'` against `ng`,
/// Macedonian `'рж`, Afrikaans `'n`.
///
/// Uzbek keeps its two marks apart. U+02BB belongs to the letters `oʻ` and
/// `gʻ`, U+02BC is the tutuq belgisi, and the orthography fixes which slot
/// takes which — after o or g the letter mark, elsewhere the tutuq. A typed
/// `o'` or `` o` `` therefore folds by position, which accepts every
/// keyboard without ever merging the two marks into one.
///
/// Armenian `՚` folds only in Armenian and the Greek koronis only in Greek.
/// Elsewhere they are foreign characters rather than apostrophe variants,
/// and folding them everywhere would quietly accept text in the wrong
/// script.
///
/// Some lookalikes are deliberately left alone. The prime `′` is minutes
/// and feet in numbers content, `ء` is a letter and not punctuation,
/// `ď`/`ť`/`ľ` against `d'`/`t'`/`l'` and Catalan `l·l` are spelling
/// substitutions rather than encodings of one character, and quotation
/// marks proper stay quotation marks.
///
/// This is comparison only. Nothing here rewrites content, storage or what
/// the screen shows, and it stays correct whichever encoding the content
/// itself settles on.
library;

/// What keyboards and smart-quote autocorrect actually produce for one mark.
const _common = <int>{
  0x0027, // ' typewriter apostrophe
  0x2019, // ’ what smart quotes make of an apostrophe
  0x2018, // ‘ word-initial 'n or 'рж under smart quotes
  0x201B, // ‛ single high-reversed-9
  0x02BC, // ʼ the sign the uk/be/mk/el letter cards teach
  0x02BB, // ʻ modifier letter turned comma
  0x02BD, // ʽ modifier letter reversed comma
  0x0060, // ` the usual Uzbek o`/g`, and a common typing habit elsewhere
  0x00B4, // ´ spacing acute
  0x02B9, // ʹ modifier letter prime
  0x02CA, // ˊ modifier letter acute
  0x02CB, // ˋ modifier letter grave
  0xA78C, // ꞌ saltillo, visually the same mark
  0xFF07, // ＇ fullwidth
};

const _extra = <String, Set<int>>{
  'hy': {0x055A}, // ՚ Armenian apostrophe
  'el': {0x1FBD, 0x1FBF}, // ᾽ ᾿ koronis and psili, the elision mark
};

const _canonical = 0x0027;
const _uzLetter = 0x02BB; // part of oʻ/gʻ
const _uzTutuq = 0x02BC;

/// The base language of a tag or a content code, in either spelling:
/// `pa-Arab-PK` and `en_GB` both lose everything after the first separator.
String _base(String? lang) => (lang ?? '').replaceAll('_', '-').split('-').first.toLowerCase();

/// [text] with one encoding per apostrophe, and the same marks in the same
/// places. [lang] is a tag or a content code where the caller knows it;
/// without one the common fold applies, which is what search and the
/// flashcard checker want, since neither knows what language a card is in.
String foldApostrophes(String text, {String? lang}) {
  if (text.isEmpty) return text;
  final base = _base(lang);
  final extra = _extra[base];
  final runes = text.runes.toList();
  // Most text has no apostrophe at all, and this runs over every option in
  // a pool, so it leaves those strings exactly as it found them.
  bool isMark(int r) => _common.contains(r) || (extra?.contains(r) ?? false);
  if (!runes.any(isMark)) return text;
  final out = StringBuffer();
  for (var i = 0; i < runes.length; i++) {
    final r = runes[i];
    if (!isMark(r)) {
      out.writeCharCode(r);
    } else if (base == 'uz') {
      final prev = i == 0 ? 0 : runes[i - 1];
      final afterOg = prev == 0x6F || prev == 0x4F || prev == 0x67 || prev == 0x47;
      out.writeCharCode(afterOg ? _uzLetter : _uzTutuq);
    } else {
      out.writeCharCode(_canonical);
    }
  }
  return out.toString();
}
