/// The verb a sentence actually proves, read from the derived
/// `verb_links` field the pack builder merges into the sentence record.
///
/// Most sentences have no such field, and that is the honest shape of the
/// data rather than a gap in this file. The generator measured all 81
/// languages before anything here was designed, and the sentence that
/// proves a cell is the minority everywhere: a surface that is also the
/// citation form cannot prove a finite cell (German spielen after
/// solltest is an infinitive wearing a present-tense row), the imperative
/// column coincides with categories the tables do not hold (Spanish
/// "que firme" is a subjunctive), syncretism leaves the person unproven
/// in most of Spanish and German, and Arabic sentences write no harakat
/// while the tables vocalise exactly where persons differ. A wrong link
/// teaches a wrong cell with the app's authority behind it, so the
/// sentence screen designs around absence and only the documented link
/// ever shows.
///
/// Nothing here derives a lemma from an inflected surface, and nothing in
/// the generator does either. The inventory is the verb tables themselves,
/// verbatim, and the evidence travels by name because the three kinds do
/// not prove the same thing:
///
/// * `phrase` — the cell's full phrase stands in the sentence, pronoun
///   and form as the table says them, and the English twin of the 1:1
///   sentence corroborates the verb's meaning.
/// * `form` — the bare form stands there, the twin corroborates it, and
///   exactly one cell in the whole inventory remains.
/// * `column_uniform` — the form is every filled row of its column,
///   because the language has no person there to distinguish. Japanese
///   and Korean live here; their person rows are a template, and asking
///   about the column asks about the only form it holds. A syncretic
///   subset is not this: Spanish tiene is three rows of a column that
///   also holds tengo, and no honest question follows from the surface
///   alone, so those links are measured and never shipped.
///
/// A link never carries a copy of the table it points at. It names the
/// verb, the cell, the tier file that holds the table, and where the
/// surface stood in this sentence, in UTF-16 code units because that is
/// what a Dart string indexes. The span is proved again here, for the
/// same half-updated-phone reason `word_links.dart` proves its spans: a
/// phone can hold sentences and verbs from two content versions while an
/// update is half downloaded, and highlighting the wrong characters
/// would teach a reading nobody wrote.
library;

import 'record_access.dart';

/// The evidence a shipped link may claim. Anything else in the data is a
/// version this app does not speak, and it renders as absence rather than
/// as a guess at what the generator meant.
const sentenceVerbEvidence = {'phrase', 'form', 'column_uniform'};

/// One documented verb cell inside one sentence.
typedef SentenceVerbLink = ({
  String verbId,

  /// `present|1sg`, exactly as the SRS and `verbCheck` already spell a
  /// cell. For a uniform column this is a filled row of that column: the
  /// question asks about the column's only form, and the schedule keeps
  /// the identity every other verb review uses instead of inventing a
  /// second kind of facet the lesson player would have to learn.
  String facet,
  String evidence,

  /// Which tier file holds the table, so opening the link downloads one
  /// tier at most and never the whole verb section.
  int tier,
  String surface,
  int start,
  int length,
});

bool _spanHolds(String text, String surface, int start, int length) =>
    start >= 0 &&
    length > 0 &&
    start + length <= text.length &&
    text.substring(start, start + length) == surface;

/// The documented verb links of one sentence, in the order they stand in
/// it. A missing field, a version this app does not speak, an evidence
/// kind that was never meant to ship, a span whose surface moved, a facet
/// that does not name a cell: each drops its link and nothing else,
/// because the sentence and its meaning were never conditional on the
/// link existing.
///
/// One link per verb and cell. The same verb standing twice in a sentence
/// is one table to open, not two chips saying the same thing, and the
/// first occurrence is the one the learner met first.
List<SentenceVerbLink> sentenceVerbLinks(Rec sentence) {
  final text = sentence.s('text');
  final field = sentence.nested('verb_links');
  if (text == null || field == null || field.i('v') != 1) return const [];
  final out = <SentenceVerbLink>[];
  final seen = <String>{};
  for (final link in field.maps('links')) {
    final verbId = link.s('verb_id');
    final facet = link.s('facet');
    final evidence = link.s('evidence');
    final surface = link.s('surface');
    final tier = link.i('tier');
    final start = link.i('start');
    final length = link.i('length');
    if (verbId == null ||
        facet == null ||
        evidence == null ||
        surface == null ||
        tier == null ||
        start == null ||
        length == null) {
      continue;
    }
    if (!sentenceVerbEvidence.contains(evidence)) continue;
    // A facet is a cell or it is nothing. An empty person here would reach
    // verbCheck as a scheduled cell the table cannot hold, which batch 2
    // rightly calls missing, and the learner would be told the content
    // removed a form nobody ever proved.
    final parts = facet.split('|');
    if (parts.length != 2 || parts.any((p) => p.trim().isEmpty)) continue;
    if (tier < 1 || tier > 4) continue;
    if (!_spanHolds(text, surface, start, length)) continue;
    if (!seen.add('$verbId|$facet')) continue;
    out.add((
      verbId: verbId,
      facet: facet,
      evidence: evidence,
      tier: tier,
      surface: surface,
      start: start,
      length: length,
    ));
  }
  out.sort(
    (a, b) => a.start != b.start ? a.start.compareTo(b.start) : a.verbId.compareTo(b.verbId),
  );
  return out;
}
