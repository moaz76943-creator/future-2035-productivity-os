import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/content_links.dart';
import '../domain/content_manifest.dart';
import '../domain/record_access.dart';
import 'daily_path_catalog.dart';
import 'explanation_screens.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// The word list itself, wherever a text shows it.
///
/// Treatment puts it before the body and the ordinary reading after the
/// questions, but it is one list with one heading and one honest note, so
/// it lives once. An empty list contributes nothing at all, heading
/// included.
List<Widget> textWordTiles(
  BuildContext context,
  SectionArgs args,
  List<TextWord> words, {
  // A dialogue ends with the same list under its own heading. The rows,
  // the honest note and the study wiring stay one copy, because two
  // copies are how one of them loses the note.
  String? heading,
  String keyPrefix = 'learnTextWord',
}) {
  final l10n = context.l10n;
  if (words.isEmpty) return const [];
  return [
    DetailHeading(heading ?? l10n.learnTextWords),
    // Words, not phrases, and not a quotation. The data has no key
    // expressions for texts at all, and a median of three quarters of
    // these values stand in their text exactly as written — the rest
    // are inflected there, which is the very thing the text teaches.
    // Saying so once, quietly, beats highlighting that would be wrong
    // a quarter of the time and a title that promised more than the
    // data holds.
    Padding(
      padding: const EdgeInsets.only(bottom: Space.xs),
      child: Text(
        l10n.learnTextWordsNote,
        style: context.text.bodyMedium?.copyWith(color: context.lux.ink3),
      ),
    ),
    for (final word in words)
      MaterialTile(
        key: Key('${keyPrefix}_${word.id}'),
        text: word.value,
        tag: args.tag,
        meaning: word.meaning,
        meaningTag: args.backTag,
        trailing: [
          RecordActions(
            args: args,
            section: ContentSection.words,
            itemId: word.id,
            front: word.value,
            // Empty where the meaning language is not on the phone.
            // RecordActions already refuses a one-sided card, so the
            // speak button stays and the add button simply is not there.
            back: word.meaning ?? '',
          ),
        ],
      ),
  ];
}

/// What a treatment session adds around a record, from links the packs
/// already ship.
///
/// A graded text that has failed its questions eight times should not open
/// the way it opened the first time. The learner meets its words first,
/// then the grammar it practises, and only then the text itself — the
/// opposite of a story episode, deliberately, because an episode keeps
/// its words for the end so nothing spoils the plot, and there is no plot
/// left to spoil in a text somebody has already read eight times. The
/// ordinary reading keeps the opposite order — its words and its grammar
/// come after the questions, in `text_end.dart` — so only the
/// before-the-text placement belongs to treatment, which still sits
/// behind the leech constant. That constant governs a pacing decision,
/// setting items aside and offering the surface that brings them back; it
/// never governed these links, which schedule nothing and record nothing,
/// and treatment merely happened to be their first caller. The rows
/// themselves are shared either way, so the two orders can never drift
/// into two different lists.
///
/// Absence is the normal case here, so it renders as absence. A words
/// section nobody downloaded, a concept a later version removed, a pack
/// built before a field existed — each one shortens a list, and a list
/// that ends up empty contributes no heading, no blank line and no raw
/// code. Nothing offers a download in the middle of a session either.
/// A lesson must not surprise anyone with one, which is the catalog's own
/// rule, and a treatment session is still a lesson.
List<Widget> treatmentTextExtras(
  BuildContext context,
  SectionArgs args,
  DailyCatalog catalog,
  Rec record,
) {
  final words = textWords(
    record,
    wordOf: (id) => catalog.record('words', id),
    meanings: catalog.meanings,
  );
  final section = catalog.bySection['grammar'] ?? const <Rec>[];
  return [
    ...textWordTiles(context, args, words),
    ...textGrammarTiles(context, args, section, textGrammar(record, section)),
  ];
}

/// The grammar a text practises, wherever a text shows it.
///
/// Treatment puts these rows before the body and an ordinary reading after
/// the questions and the words, but they are one list with one heading.
/// [section] is the whole grammar section as the caller holds it — the
/// treatment catalog already unpacked it, the reading page asked the disk
/// — because a card opened from here ends with its neighbours, and that
/// thread needs the section rather than the three cards alone. An empty
/// list contributes nothing at all, heading included.
///
/// Rows, not bodies. A text's axes repeat by design (a median of 37 of a
/// language's 120 axes serve all 80 of its texts), so printing three full
/// explanations under every reading would repeat the grammar section at
/// the learner; three titles they may open name what the text practised
/// and leave the reading the size it was.
List<Widget> textGrammarTiles(
  BuildContext context,
  SectionArgs args,
  List<Rec> section,
  List<Rec> cards, {
  // A verb page shows the same list under its own heading. The rows and
  // the page each one opens stay one copy, because two copies are how
  // one of them loses the neighbours or starts recording progress.
  String? heading,
}) {
  if (cards.isEmpty) return const [];
  return [
    DetailHeading(heading ?? context.l10n.learnTextGrammar),
    ..._axisTiles(context, args, section, cards),
  ];
}

/// A grammar card's near neighbours, at the end of the card.
///
/// Grammar cannot become a leech today — the data carries no questions for
/// it, so nothing ever grades a card — and this list is still reachable,
/// because a text's grammar opens its card here and the card can then
/// offer the axes next to it. The standalone common-errors section is not
/// linked from anywhere in this file: its records name no axis, its
/// categories are eleven coarse ones against a hundred and twenty axes,
/// and matching the two levels by code would teach a relationship nobody
/// authored. The card's own embedded mistake already shows inside
/// [grammarBody], which is the honest half of that link.
List<Widget> relatedGrammar(
  BuildContext context,
  SectionArgs args,
  DailyCatalog catalog,
  Rec record,
) => _relatedTiles(context, args, catalog.bySection['grammar'] ?? const [], record);

/// The same neighbours for a caller that holds the section but no catalog,
/// which is the reading page: it opened one text and asked the disk for
/// the sections its links point into, and building a daily catalog to
/// open one card would unpack a language for a neighbour list.
List<Widget> _relatedTiles(BuildContext context, SectionArgs args, List<Rec> section, Rec record) {
  final cards = relatedCards(record, section);
  if (cards.isEmpty) return const [];
  return [
    DetailHeading(context.l10n.learnRelatedGrammar),
    ..._axisTiles(context, args, section, cards),
  ];
}

/// Grammar cards by their own titles, each opening the card itself.
///
/// The page it opens records no progress. Reading a neighbour in the
/// middle of treating a text is looking something up, not finishing a
/// grammar item, and marking it done would quietly remove it from new
/// material the path had not handed out yet. Its neighbours ride along at
/// the bottom, so following a thread of grammar stays possible without
/// the session losing its place underneath.
List<Widget> _axisTiles(
  BuildContext context,
  SectionArgs args,
  List<Rec> section,
  List<Rec> cards,
) {
  final tiles = <Widget>[];
  for (final card in cards) {
    final title = _cardTitle(args, card);
    tiles.add(
      MaterialTile(
        key: Key('learnGrammarLink_${card.s('axis_id')}'),
        text: title.text,
        tag: title.tag,
        meaning: title.meaning?.text,
        meaningTag: title.meaning?.tag,
        caption: card.cefr,
        trailing: const [Icon(Icons.chevron_right_rounded)],
        onTap: () => openDetail(
          context,
          DetailPage(
            title: title.text,
            children: [
              ...grammarBody(context, args, card),
              ..._relatedTiles(context, args, section, card),
            ],
          ),
        ),
      ),
    );
  }
  return tiles;
}

/// The card's title in the language being learned, with the explanation
/// title under it where the two differ.
///
/// A card whose target title is missing falls back to the explanation
/// title in that title's own direction, rather than laying Arabic out
/// left to right because the row expected German. [axisCards] has already
/// dropped a card with no title anywhere, so this never has to invent one
/// or print an axis code.
({String text, String tag, ({String text, String tag})? meaning}) _cardTitle(
  SectionArgs args,
  Rec card,
) {
  final explained = card.explained('title', args.backCode);
  final target = card.s('title_target');
  if (target == null) {
    return (text: explained?.text ?? '', tag: explained?.tag ?? args.tag, meaning: null);
  }
  return (
    text: target,
    tag: args.tag,
    // Arabic cards explain in Arabic, so the two titles are often the same
    // sentence twice. The grammar section's list shows both anyway; a
    // short neighbour list reads better without the echo.
    meaning: explained == null || explained.text == target ? null : explained,
  );
}
