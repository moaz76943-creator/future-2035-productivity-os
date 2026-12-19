/// The links the content already ships, resolved against what is on the
/// phone.
///
/// A graded text names the concepts it was written around and the grammar
/// axes it practises, and a grammar card names its near neighbours. All
/// three fields have shipped in the packs all along and nothing read them,
/// which is why this file needs no content version of its own: the fields
/// are either in the record on the phone or they are not, and absence is
/// the ordinary case rather than an error. A pack built before a field
/// existed, a words section nobody downloaded, a concept a later version
/// removed — each one simply shortens the list, and a list that ends up
/// empty renders nothing at all. Nothing here downloads anything, because
/// a lesson must not surprise anyone with a download, and nothing here
/// invents a link: the standalone common-errors section carries no axis
/// field, so no function here pretends to find one by matching categories.
library;

import 'record_access.dart';

/// One word a text was written around, in the form the words section
/// gives it.
///
/// The value is the dictionary form, and the text itself often carries it
/// inflected — the plan measured a median of 74.7% of target values
/// appearing literally in their text's body, and far less in some
/// languages. That is why these are shown as words to know before reading,
/// never highlighted inside the body and never quoted as if this exact
/// spelling stood in the text.
typedef TextWord = ({String id, String value, String? meaning});

/// The text's words that are actually on the phone, in the author's order.
///
/// A concept whose word record is missing or carries no value drops out
/// alone; the rest still show, because one removed concept should not
/// cost the learner the other eight words. The meaning rides along only
/// where the meaning language's words came down too, and its absence
/// removes the gloss rather than the word. Repeats collapse to their
/// first mention, since meeting the same word twice in one short list
/// teaches nothing the first meeting did not.
List<TextWord> textWords(
  Rec text, {
  required Rec? Function(String id) wordOf,
  required Map<String, String> meanings,
}) {
  final out = <TextWord>[];
  final seen = <String>{};
  for (final id in text.strings('target_concept_ids')) {
    if (!seen.add(id)) continue;
    final value = wordOf(id)?.s('value');
    if (value == null) continue;
    final meaning = meanings['words|$id'];
    out.add((
      id: id,
      value: value,
      meaning: meaning != null && meaning.trim().isNotEmpty ? meaning : null,
    ));
  }
  return out;
}

/// Grammar cards for [axisIds], in the order the record named them.
///
/// Cards address each other by axis, not by card id, and a text names its
/// axes the same way, so this one resolution serves both. An axis with no
/// card on the phone — the grammar section was never downloaded, or a
/// version dropped it — leaves no placeholder behind, and a card with no
/// title in any language is skipped rather than shown as its axis code:
/// `G04.1` is a scheduling key, not something to decode. Cards the data
/// marks not applicable stay, because they are real cards that explain an
/// absence ("no grammatical gender"), and hiding them here would disagree
/// with the grammar section's own list.
///
/// [excluding] is the card the learner is already reading. The data never
/// links a card to itself today, but a neighbour list that offered the
/// page already open would be a loop, so the rule lives here rather than
/// in a measurement.
List<Rec> axisCards(
  Iterable<String> axisIds,
  Iterable<Rec> grammar, {
  String? excluding,
}) {
  final byAxis = <String, Rec>{};
  for (final card in grammar) {
    final axis = card.s('axis_id');
    if (axis != null) byAxis.putIfAbsent(axis, () => card);
  }
  final out = <Rec>[];
  final seen = <String>{};
  for (final axis in axisIds) {
    if (axis == excluding || !seen.add(axis)) continue;
    final card = byAxis[axis];
    if (card == null) continue;
    if (card.s('title_target') == null &&
        card.s('title_ar') == null &&
        card.s('title_en') == null) {
      continue;
    }
    out.add(card);
  }
  return out;
}

/// The grammar a text practises, where the grammar section is downloaded.
List<Rec> textGrammar(Rec text, Iterable<Rec> grammar) =>
    axisCards(text.strings('grammar_axis_ids'), grammar);

/// A card's near neighbours, without the card itself.
List<Rec> relatedCards(Rec card, Iterable<Rec> grammar) => axisCards(
  card.strings('related_axis_ids'),
  grammar,
  excluding: card.s('axis_id'),
);
