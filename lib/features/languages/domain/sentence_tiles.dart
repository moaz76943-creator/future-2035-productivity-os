/// Taking a stuck sentence apart without claiming more than the spaces
/// claim.
///
/// LEECH_CONTENT_LINKS_PLAN.md measured the corpus before designing this,
/// and the measurement is the whole design. A space never cuts a grapheme
/// cluster, a matra, a Persian ZWNJ or a Korean syllable block, so the
/// space is safe everywhere it exists; every tool that claims more than
/// the space — a dictionary segmenter improvised from word values, a
/// suffix splitter for Turkish, an Arabic clitic stripper — would teach
/// wrong boundaries in silence. Japanese, both Chineses and Thai have no
/// word spaces at all (5,000 of 5,000 sentences without one in the first
/// three, and Thai spaces separate phrases), so they are named below and
/// never segmented here. What they get instead is the honest remainder:
/// words the C11 linker witnessed in this sentence, highlighted where it
/// found them, with everything else left connected exactly as written.
///
/// The tile rule itself is not new. `wo_tiles` in the exercise generator
/// already ships these tiles for word-order exercises — internal
/// punctuation stays attached, because a comma teaches the clause
/// boundary, and only the final sentence mark comes off — and a second
/// rule invented for the breakdown is how rules drift. This file repeats
/// that rule in Dart because treatment needs any stuck sentence, not the
/// eight hundred the exercises chose, and a parity run against the Python
/// original over real sentences from every language keeps the two honest.
/// Both sides learned the same lesson on the way: the old list
/// `.!?؟।։` did not know the Greek question mark `;` (1,799 sentences) or
/// the Urdu and Shahmukhi stop `۔` (3,191 and 3,195), so the mark stayed
/// glued to the last tile in shipped exercises too.
///
/// Nothing here shows written pronunciation in any form. A gloss is the
/// meaning the words section already carries for the same concept, and
/// that is the only annotation a tile can earn.
library;

import 'leech_treatment.dart';
import 'record_access.dart';

/// The languages this file refuses to segment, by name rather than by
/// sniffing a sentence for spaces. A Thai sentence with phrase spaces
/// would pass a sniff and then be cut at phrase boundaries labelled as
/// words, and a one-word German sentence would fail one and lose its
/// gloss; the language knows what its spaces mean and the sentence does
/// not. The set mirrors `NO_SPACE` in the exercise generator.
const noSpaceLanguages = {'ja', 'zh', 'zh_Hant', 'th'};

/// What one tile actually is, so a screen never titles Korean eojeol or
/// Vietnamese syllables "words". Korean spaces fall between eojeol, and
/// its literal word coverage was the lowest measured (130 concepts);
/// Vietnamese puts a space between every syllable while most of its word
/// values span several, which is also why the gloss below prefers the
/// longest matching sequence over a syllable that happens to match.
enum SentenceUnit { words, eojeol, syllables, unsegmented }

SentenceUnit sentenceUnitOf(String lang) => switch (lang) {
  _ when noSpaceLanguages.contains(lang) => SentenceUnit.unsegmented,
  'ko' => SentenceUnit.eojeol,
  'vi' => SentenceUnit.syllables,
  _ => SentenceUnit.words,
};

/// The marks that end a sentence, per language, read off the project's
/// own 405,000 sentences rather than assumed from a neighbour.
///
/// Every set here is exactly the final characters that language's 5,000
/// sentences end with. That is why Bengali keeps a full stop beside its
/// danda — one sentence of 5,000 ends with one, and tiles should work for
/// the corpus we have — and why Armenian ends all 5,000 with `։` alone:
/// its question `՞` and emphasis marks live inside the questioned word
/// (`Որտե՞ղ`), where stripping them would erase the question. Greek `;`
/// is a question mark and nothing else in this corpus ends with one,
/// while a final `;` anywhere else would be a defect this file should
/// show rather than tidy away, so the sets stay per language instead of
/// merging into one union. The generator's `FINAL_MARKS` carries the
/// same table, and the parity run fails if either side moves alone.
const _finalMarks = <String, String>{
  'ar': '.؟!',
  'fa': '.؟!',
  'bn': '।.?!',
  'hi': '।?!',
  'ne': '।?!',
  'el': '.;!',
  'hy': '։',
  'ur': '۔؟!',
  'pa-Arab-PK': '۔؟!',
  'ja': '。？！',
  'zh': '。？！',
  'zh_Hant': '。？！',
};

String finalMarksOf(String lang) => _finalMarks[lang] ?? '.?!';

/// Orthographic tiles and the final mark that came off, the `wo_tiles`
/// rule verbatim.
///
/// Internal punctuation stays attached — the comma, the Spanish opening
/// `¿`, the apostrophe in `l'école` and in the Afrikaans article `'n`,
/// the hyphen in `sente-se`, a Greek question that ends a clause in the
/// middle of the record. A spaced dash stays a tile of its own, because
/// in Russian and Belarusian it is the copula. Only the final sentence
/// mark comes off, since it would give the last tile away in an exercise
/// and it belongs to the sentence rather than to its last word here.
(List<String>, String) sentenceTiles(String lang, String text) {
  final raw = text.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
  var punct = '';
  if (raw.isNotEmpty && raw.last.isNotEmpty) {
    final last = raw.last;
    // Runes, not code units: every mark in the table is one code point,
    // and reading the last rune keeps that true if one ever is not.
    final mark = String.fromCharCode(last.runes.last);
    if (finalMarksOf(lang).contains(mark)) {
      punct = mark;
      raw[raw.length - 1] = last.substring(0, last.length - mark.length);
    }
  }
  return (raw.where((t) => t.isNotEmpty).toList(), punct);
}

/// Punctuation stripped for a gloss lookup only, never for display.
///
/// Apostrophes are absent on purpose. The generator's edge list carries
/// them, which turns the Afrikaans article `'n` into `n` and `l'école`
/// into a spelling nobody wrote; a tile either matches a word value with
/// its apostrophe or it does not match. The marks the corpus census found
/// missing from the generator's list are here — the danda, the Urdu stop,
/// the fullwidth comma, the Armenian comma and emphasis marks — because a
/// Hindi sentence's last word should be findable in the words section.
const _lookupEdge = '.,;:!?…،؛؟۔।。！？：；、，«»“”„"()[]{}-–—/·•¡¿։՜՞՛՝「」・';

String _core(String tile) {
  var runes = tile.runes.toList();
  while (runes.isNotEmpty &&
      _lookupEdge.contains(String.fromCharCode(runes.first))) {
    runes = runes.sublist(1);
  }
  while (runes.isNotEmpty &&
      _lookupEdge.contains(String.fromCharCode(runes.last))) {
    runes = runes.sublist(0, runes.length - 1);
  }
  return String.fromCharCodes(runes);
}

/// Word values that may carry one gloss: unique, and not polysemy-flagged.
///
/// The rule is the fill-blank generator's, for its measured reason. A
/// value shared by two concepts cannot carry one meaning, and a
/// `sense_note` concept is exactly the homograph the plan warned about —
/// Arabic `أمي` "my mother" against "illiterate" — so flagged concepts
/// leave first and uniqueness is judged among what remains, the same
/// order the generator uses. A value whose meaning is not on the phone
/// also leaves, which lets a shorter glossable sequence win instead of a
/// longer silent one blocking it. Matching is exact: a capitalised
/// sentence opening that the words section spells lower-case simply gets
/// no gloss, because case folding has language rules of its own (Turkish
/// `I` is not `i`) and the measured coverage already assumed exactness.
class UniqueWordGlosses {
  UniqueWordGlosses._(this._byValue, this.longest);

  final Map<String, ({String id, String meaning})> _byValue;

  /// The most tiles any value here spans, so a scan knows how far the
  /// longest sequence could reach without guessing a constant.
  final int longest;

  int get size => _byValue.length;

  factory UniqueWordGlosses.of(
    Iterable<Rec> words, {
    required Map<String, String> meanings,
    required bool Function(String id) hasSenseNote,
  }) {
    final byValue = <String, List<String>>{};
    for (final w in words) {
      final id = w.s('id');
      final value = w.s('value')?.trim();
      if (id == null || value == null || value.isEmpty || hasSenseNote(id)) {
        continue;
      }
      byValue.putIfAbsent(value, () => []).add(id);
    }
    final out = <String, ({String id, String meaning})>{};
    var longest = 0;
    byValue.forEach((value, ids) {
      if (ids.length != 1) return;
      final meaning = meanings['words|${ids.first}'];
      if (meaning == null || meaning.trim().isEmpty) return;
      out[value] = (id: ids.first, meaning: meaning);
      final span = value.split(RegExp(r'\s+')).length;
      if (span > longest) longest = span;
    });
    return UniqueWordGlosses._(out, longest);
  }
}

/// A gloss over tiles [start] to [start] + [length], exclusive.
typedef TileGloss = ({int start, int length, String conceptId, String meaning});

/// One run of an unsegmented sentence: either a witnessed known word or
/// connected text this file makes no claim about.
typedef SentenceSegment = ({String text, String? conceptId, String? meaning});

/// What a breakdown screen may show, in one of two shapes and never both.
///
/// Spaced languages carry [tiles], the sentence's [finalPunctuation], and
/// [glosses] for the tiles a unique word value covers; a tile without a
/// gloss is the ordinary case, since the plan measured glosses on 19.7%
/// of tokens, and the screen must not promise a word-by-word translation.
/// The four unsegmented languages carry [segments] whose texts join back
/// to the sentence exactly, with witnessed words marked and the rest
/// connected. A sentence with no witnessed word is one plain segment,
/// which is a normal state rather than a failure.
class SentenceBreakdown {
  const SentenceBreakdown({
    required this.unit,
    this.tiles = const [],
    this.finalPunctuation = '',
    this.glosses = const [],
    this.segments = const [],
  });

  final SentenceUnit unit;
  final List<String> tiles;
  final String finalPunctuation;
  final List<TileGloss> glosses;
  final List<SentenceSegment> segments;
}

/// The breakdown for one stuck sentence, or null while the treatment
/// surface is off.
///
/// Behind [leechTreatmentPolicy] like the rest of the surface, and null
/// rather than empty under 'current' so a caller cannot render an empty
/// breakdown card by accident: nothing shipped changes until Omran flips
/// the constant, and the lesson fingerprint proves the planner never
/// noticed this file.
///
/// [knownSpans] is the C11 linker's `known_spans` for this sentence, in
/// the contract `word_links.dart` already reads: `concept_id`, `surface`,
/// and `start`/`length` in **UTF-16 code units**, because that is what a
/// Dart string indexes and the Python generator converts. This file keeps
/// that unit rather than inventing a second one for the same field — the
/// two readers would part ways on the first character outside the basic
/// plane, each highlighting something plausible. A span whose surface
/// does not still stand at its span drops, so a half-updated phone or a
/// unit mistake shows up as absence rather than as a wrong lesson.
SentenceBreakdown? sentenceBreakdown(
  String lang,
  String text, {
  UniqueWordGlosses? glosses,
  List<Rec> knownSpans = const [],
  Map<String, String> meanings = const {},
  String policy = leechTreatmentPolicy,
}) {
  if (!leechSurfaceOn(policy)) return null;
  if (noSpaceLanguages.contains(lang)) {
    return SentenceBreakdown(
      unit: SentenceUnit.unsegmented,
      segments: _highlight(text, knownSpans, meanings),
    );
  }
  final (tiles, punct) = sentenceTiles(lang, text);
  return SentenceBreakdown(
    unit: sentenceUnitOf(lang),
    tiles: tiles,
    finalPunctuation: punct,
    glosses: glosses == null ? const [] : _gloss(tiles, glosses),
  );
}

/// Longest glossable sequence first, left to right, never overlapping.
///
/// Longest-first is what makes Vietnamese honest: `nhà bếp` earns the
/// kitchen's gloss as one sequence instead of `nhà` claiming "house" for
/// a syllable inside another word, and the same rule quietly serves every
/// multi-word value in the other spaced languages. A tile whose core is
/// empty — the Russian copula dash — breaks a sequence rather than
/// joining one, because no word value contains a bare dash tile.
List<TileGloss> _gloss(List<String> tiles, UniqueWordGlosses glosses) {
  final cores = tiles.map(_core).toList();
  final out = <TileGloss>[];
  var i = 0;
  while (i < tiles.length) {
    TileGloss? hit;
    final reach = glosses.longest < tiles.length - i
        ? glosses.longest
        : tiles.length - i;
    for (var n = reach; n >= 1 && hit == null; n--) {
      final slice = cores.sublist(i, i + n);
      if (slice.any((c) => c.isEmpty)) continue;
      final found = glosses._byValue[slice.join(' ')];
      if (found != null) {
        hit = (
          start: i,
          length: n,
          conceptId: found.id,
          meaning: found.meaning,
        );
      }
    }
    if (hit == null) {
      i++;
    } else {
      out.add(hit);
      i += hit.length;
    }
  }
  return out;
}

/// Witnessed words marked in place, everything else connected.
///
/// Invalid spans — out of bounds, empty, a surface that does not match,
/// or overlapping a span already kept — drop alone, the way a missing
/// word drops out of a text's word list. The linker witnessed these
/// positions with the English twin's corroboration behind them, so this
/// function trusts a span that fits the sentence and invents no boundary
/// of its own; what was not witnessed is not cut and not named.
List<SentenceSegment> _highlight(
  String text,
  List<Rec> spans,
  Map<String, String> meanings,
) {
  final kept = <({int start, int length, String id})>[];
  final sorted = [...spans]
    ..sort((a, b) {
      final byStart = (a.i('start') ?? 0).compareTo(b.i('start') ?? 0);
      // At one start the longer witnessed word wins, the linker's own
      // maximal-matching preference, rather than file order deciding.
      return byStart != 0
          ? byStart
          : (b.i('length') ?? 0).compareTo(a.i('length') ?? 0);
    });
  for (final s in sorted) {
    final id = s.s('concept_id');
    final start = s.i('start');
    final length = s.i('length');
    if (id == null || start == null || length == null) continue;
    if (start < 0 || length <= 0 || start + length > text.length) continue;
    final surface = text.substring(start, start + length);
    final claimed = s.s('surface');
    if (claimed == null || claimed != surface) continue;
    if (kept.any((k) => start < k.start + k.length && k.start < start + length)) {
      continue;
    }
    kept.add((start: start, length: length, id: id));
  }
  kept.sort((a, b) => a.start.compareTo(b.start));
  final out = <SentenceSegment>[];
  var at = 0;
  for (final k in kept) {
    if (k.start > at) {
      out.add((
        text: text.substring(at, k.start),
        conceptId: null,
        meaning: null,
      ));
    }
    final meaning = meanings['words|${k.id}'];
    out.add((
      text: text.substring(k.start, k.start + k.length),
      conceptId: k.id,
      meaning: meaning != null && meaning.trim().isNotEmpty ? meaning : null,
    ));
    at = k.start + k.length;
  }
  if (at < text.length || out.isEmpty) {
    out.add((text: text.substring(at), conceptId: null, meaning: null));
  }
  return out;
}
