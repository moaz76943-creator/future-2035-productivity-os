/// The links the content already ships, resolved against what is on the
/// phone.
///
/// A graded text names the concepts it was written around and the grammar
/// axes it practises, a dialogue names the concepts and verbs its turns
/// actually use, and a grammar card names its near neighbours and the
/// verbs it governs or illustrates. All of these fields have shipped in the packs all along and nothing read them,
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

/// Whether a record's own status holds it back from any screen.
///
/// The builder drops held records and strips `status` before a pack ships,
/// so a current pack never trips this. The check exists for the pack that
/// is not current: the 2026-12-18 build predates the builder's hold fix
/// and still carries blocked words, and a link must not be the one path
/// that walks a held record back onto a screen the sections themselves
/// keep it off. The vocabulary mirrors the builder's `_held_reason` —
/// blocked and hold prefixes, plus the bare hold, unknown and missing —
/// and a record with no status at all is ordinary, not suspicious.
bool recordHeld(Rec record) {
  final status = record.s('status');
  if (status == null) return false;
  return status.startsWith('blocked') ||
      status.startsWith('hold_') ||
      const {'hold', 'unknown', 'missing'}.contains(status);
}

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
  // A dialogue spells the same promise `linked_concept_ids`. One
  // resolution serves both spellings, because a second copy is exactly
  // how the held-record check would end up in one of them and not the
  // other.
  String field = 'target_concept_ids',
}) {
  final out = <TextWord>[];
  final seen = <String>{};
  for (final id in text.strings(field)) {
    if (!seen.add(id)) continue;
    final word = wordOf(id);
    if (word == null || recordHeld(word)) continue;
    final value = word.s('value');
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

/// The same words for the ordinary reading page, which holds no catalog.
///
/// A treatment session resolves links against the daily catalog it already
/// unpacked; the reading page opened one text and nothing else, so it asks
/// the disk for the two words sections and hands them here, null where a
/// section was never downloaded. Null and present-but-incomplete are
/// different answers and stay different. With no meaning section on the
/// phone the words still show without a gloss, because they can be read
/// and heard and the study button already hides a one-faced card. With the
/// meaning section present, a concept that language does not have — or
/// holds back — disappears silently instead, which is the pairing rule
/// `wordsProvider` already keeps: a gloss never comes from a third
/// language, and a lone unglossed row among glossed ones would read as a
/// defect rather than as a language honestly lacking a concept. The drops
/// are rare by measurement (2026-12-19, canonical sources: every one of
/// the 54,196 links in 80 languages resolves against Arabic, and the
/// worst meaning language, Swahili, lacks 13 of 53,507), so the rule
/// costs almost nothing and keeps the list truthful.
List<TextWord> readingTextWords(
  Rec text, {
  required List<Rec>? words,
  required List<Rec>? meaningWords,
  String field = 'target_concept_ids',
}) {
  if (words == null) return const [];
  final byId = <String, Rec>{};
  for (final w in words) {
    final id = w.s('id');
    if (id != null) byId.putIfAbsent(id, () => w);
  }
  if (meaningWords == null) {
    return textWords(text, wordOf: (id) => byId[id], meanings: const {}, field: field);
  }
  final meanings = <String, String>{};
  for (final w in meaningWords) {
    final id = w.s('id');
    final value = w.s('value');
    if (id != null && value != null && !recordHeld(w)) {
      meanings.putIfAbsent('words|$id', () => value);
    }
  }
  return [
    for (final w in textWords(text, wordOf: (id) => byId[id], meanings: meanings, field: field))
      if (w.meaning != null) w,
  ];
}

/// The verbs a dialogue uses, where this language's verb index is on the
/// phone.
///
/// The index is the whole question here, not the tier files: an index
/// entry names the base form and the tier that holds the table, and
/// opening one downloads that one tier exactly as the verbs section does,
/// on the learner's own tap rather than behind their back. A verb the
/// index does not carry drops alone. That is not hypothetical — the
/// builder now strips a link to a held, unknown or empty verb at build
/// time, but a pack built before that guard still carries one (German
/// D0114 pointing at an empty V0302), and a verb a later content version
/// holds back must not walk back onto a screen through a dialogue either.
/// An entry with no base form drops for the same reason a grammar card
/// with no title does: `V0260` is a scheduling key, not a word to learn.
///
/// No verbs at all is an ordinary dialogue, not a defect. Dialogues whose
/// turns honestly use no table verb exist on purpose, and the screen
/// renders the empty list as nothing, heading included.
List<Rec> dialogueVerbs(Rec dialogue, List<Rec>? verbIndex) {
  if (verbIndex == null) return const [];
  final byId = <String, Rec>{};
  for (final entry in verbIndex) {
    if (recordHeld(entry)) continue;
    final id = entry.s('verb_id');
    if (id != null && entry.s('base_form') != null) {
      byId.putIfAbsent(id, () => entry);
    }
  }
  final out = <Rec>[];
  final seen = <String>{};
  for (final id in dialogue.strings('linked_verb_ids')) {
    if (!seen.add(id)) continue;
    final entry = byId[id];
    if (entry != null) out.add(entry);
  }
  return out;
}

/// Everything a dialogue can end with, resolved independently.
///
/// The words and the verbs come from different sections on the disk, so
/// one being absent must not take the other down with it — the same
/// refusal [readingTextEnd] makes for a text. A phone that holds the
/// verb index but not the words still gets the verbs, and the reverse
/// still gets the glossed list. The concept half keeps the pairing rule
/// whole: a concept present in another language but not in this one
/// ships in the link list, because the shared concepts file is global
/// and the builder only strips a concept no language has, so resolving
/// against this language's own words here is what keeps such a link off
/// the screen. Fourteen of the 65,964 dialogue concept links in the
/// 2026-12-19 packs were exactly that shape.
({List<TextWord> words, List<Rec> verbs}) dialogueEnd(
  Rec dialogue, {
  required List<Rec>? words,
  required List<Rec>? meaningWords,
  required List<Rec>? verbIndex,
}) => (
  words: readingTextWords(
    dialogue,
    words: words,
    meaningWords: meaningWords,
    field: 'linked_concept_ids',
  ),
  verbs: dialogueVerbs(dialogue, verbIndex),
);

/// Whether a card can be shown by a title in some language at all.
bool _titled(Rec card) =>
    card.s('title_target') != null || card.s('title_ar') != null || card.s('title_en') != null;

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
List<Rec> axisCards(Iterable<String> axisIds, Iterable<Rec> grammar, {String? excluding}) {
  final byAxis = <String, Rec>{};
  for (final card in grammar) {
    if (recordHeld(card)) continue;
    final axis = card.s('axis_id');
    if (axis != null) byAxis.putIfAbsent(axis, () => card);
  }
  final out = <Rec>[];
  final seen = <String>{};
  for (final axis in axisIds) {
    if (axis == excluding || !seen.add(axis)) continue;
    final card = byAxis[axis];
    if (card == null) continue;
    if (!_titled(card)) continue;
    out.add(card);
  }
  return out;
}

/// The grammar a text practises, where the grammar section is downloaded.
List<Rec> textGrammar(Rec text, Iterable<Rec> grammar) =>
    axisCards(text.strings('grammar_axis_ids'), grammar);

/// A card's near neighbours, without the card itself.
List<Rec> relatedCards(Rec card, Iterable<Rec> grammar) =>
    axisCards(card.strings('related_axis_ids'), grammar, excluding: card.s('axis_id'));

/// Everything an ordinary reading can end with, resolved independently.
///
/// The words and the grammar come from different sections on the disk, so
/// one being absent must not take the other down with it. A phone that
/// holds the grammar but not the words still gets the text's three cards,
/// and the reverse still gets the glossed list; folding both into one
/// nullable answer would have made the rarer absence cost the commoner
/// list. Each half keeps the contract it already had — [readingTextWords]
/// for the pairing rule, [textGrammar] for the axes — and this function
/// only refuses to couple them.
///
/// The grammar half is titles to open, never card bodies to read inline,
/// and the measurement behind that is worth keeping next to the code
/// (2026-12-19, canonical sources, 80 languages): all 6,400 texts name
/// exactly three axes and all 19,200 links resolve to a complete card,
/// but a language's texts draw on a median of 37 of its 120 axes, the
/// commonest axis stands under a median of 32 of 80 texts, and 65% of
/// texts read in order name no axis an earlier text had not named. That
/// repetition is true — the present tense really is in those texts — and
/// three rows carry it honestly where three full explanations would bury
/// the reading under a grammar section the learner has already met. What
/// the rows add over that section is the link itself, which exists nowhere
/// else: the section lists 120 cards by topic with no reference to any
/// text, the daily rotation never serves grammar and graded texts on the
/// same day, and a card names no texts of its own. Opening a card records
/// no progress, so following the link cannot quietly remove new material
/// the path had not handed out yet.
({List<TextWord> words, List<Rec> grammar}) readingTextEnd(
  Rec text, {
  required List<Rec>? words,
  required List<Rec>? meaningWords,
  required List<Rec>? grammar,
}) => (
  words: readingTextWords(text, words: words, meaningWords: meaningWords),
  grammar: grammar == null ? const [] : textGrammar(text, grammar),
);

/// The grammar cards that name each verb, indexed the way a verb page asks.
///
/// A verb record carries no pointer to grammar; the link runs the other
/// way, in the card's `verb_ids`, so the page can only answer by turning
/// the section around once. That is cheap enough to do per page rather
/// than cache: a language holds 120 cards, and the largest membership
/// measured on 2026-12-20 is the Italian spelling card GR-it-G13.3 with
/// 219 verbs. The same measurement is why the result stays a list of
/// titles with no cap invented here. Membership and example links share
/// the field — the Italian card names every verb its rule governs, while
/// the Arabic and English cores name the verbs their cards illustrate —
/// so 350 of the 466 covered verbs meet one card and Arabic كتب, the
/// exemplar half its grammar is taught through, meets seventeen. A cap
/// would hide authored links by an order nobody authored; where those
/// titles may stand is the screen's decision, and it keeps them off the
/// lesson step for exactly that worst case.
///
/// The guards mirror [axisCards] on purpose, because a link must not be
/// the one path that walks a held or untitled card back onto a screen.
/// A verb repeated inside one card collapses to one row, a second card
/// claiming an axis the section already gave away is ignored whole, and
/// cards the data marks not applicable stay. A reference to a verb the
/// pack does not ship needs no guard of its own here: the builder strips
/// it at build time, and in a pack built before that guard it indexes a
/// verb no page can open, so it simply never renders. Cards keep section
/// order under each verb, which is the order the grammar section itself
/// teaches them in.
Map<String, List<Rec>> grammarCardsByVerb(Iterable<Rec> grammar) {
  final byVerb = <String, List<Rec>>{};
  final seenAxes = <String>{};
  for (final card in grammar) {
    if (recordHeld(card) || !_titled(card)) continue;
    final axis = card.s('axis_id');
    if (axis == null || !seenAxes.add(axis)) continue;
    for (final verbId in card.strings('verb_ids').toSet()) {
      (byVerb[verbId] ??= []).add(card);
    }
  }
  return byVerb;
}

/// The grammar that names [verbId], where the grammar section is downloaded.
///
/// Null is the section nobody downloaded, and it answers exactly as a
/// verb no card names does: an empty list the screen renders as nothing,
/// heading included. Nothing here asks for the section, because pulling
/// phone data down behind a verb tap is a product decision this function
/// must not make quietly.
List<Rec> verbGrammar(String verbId, List<Rec>? grammar) =>
    grammar == null || verbId.isEmpty ? const [] : grammarCardsByVerb(grammar)[verbId] ?? const [];
