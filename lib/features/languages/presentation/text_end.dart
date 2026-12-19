import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/learn_providers.dart';
import '../domain/content_links.dart';
import '../domain/record_access.dart';
import 'leech_extras.dart';
import 'section_common.dart';

/// How a graded text ends on an ordinary reading: the words it was written
/// around, with their meanings, and then the grammar it practises, both
/// after the questions.
///
/// Every graded text has shipped `target_concept_ids` and
/// `grammar_axis_ids` all along — 54,196 word links and 19,200 axis links
/// across 6,400 texts in 80 languages by the 2026-12-19 measurements of
/// the canonical sources, three axes to a text and every one of them
/// resolving to a complete card — and until the treatment session nothing
/// read either field. Treatment alone was not enough for the words, and it
/// is not enough for the grammar for the same reason: that session sits
/// behind the leech constant, which ships off, so today no learner at all
/// sees which grammar a text practised, and even switched on it would open
/// only for a text somebody keeps failing. The constant was never about
/// these links. It holds one pacing decision together — setting items
/// aside, and the surface that brings them back — while this list sets
/// nothing aside, schedules nothing, and records no progress when a card
/// is opened. Treatment merely happened to be the first caller.
///
/// Nor does the grammar section already say this. That section lists a
/// language's 120 cards by topic with no reference to any text, a card
/// names no texts of its own, and the daily rotation never serves grammar
/// and graded texts on the same day, so the learner who reads a text in a
/// lesson is never handed the card beside it either. What repeats here is
/// the card, deliberately and only on tap: the rows are three titles,
/// because a language's texts draw on a median of 37 of its 120 axes and
/// three full explanations under every reading would bury the reading.
/// `readingTextEnd` keeps the rest of that measurement.
///
/// The order mirrors a story episode's ending and opposes treatment's,
/// deliberately in both directions. A first reading earns its questions
/// unaided, because the answers are what schedules the text and a glossed
/// word list above the body would quietly grade the list instead. The
/// words then turn that reading into cards, each one speakable and
/// addable to study as the word itself, not as a copy that belongs to this
/// text alone, and the grammar follows them because the words are the
/// concrete thing to take away and a card is the optional deeper look.
/// Somebody who has failed the same text eight times needs the reverse,
/// and `treatmentTextExtras` gives it to them; the rows are the same
/// shared lists either way.
///
/// Nothing here downloads anything. The sections come off the disk through
/// `presentRecordsProvider`, which answers null for a section nobody
/// downloaded, and a reading page must not surprise anyone with a download
/// any more than a lesson may. Absence renders as absence, and each
/// absence is its own: while the disk is still answering this contributes
/// nothing, a phone without the words still gets the grammar, a phone
/// without the grammar still gets the words, and a list that ends up empty
/// leaves no heading and no gap behind it. No pronunciation is shown in
/// any case — the value and its meaning are the whole word row, and the
/// store strips written pronunciation while it unpacks, so there is
/// nothing here to leak.
class TextEnd extends ConsumerWidget {
  const TextEnd({super.key, required this.args, required this.record});

  final SectionArgs args;
  final Rec record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A field the pack does not carry asks the disk nothing for it. Every
    // current text has both, but a pack built before a field existed
    // should cost no unpacking of a section to discover that.
    final wantsWords = record.strings('target_concept_ids').isNotEmpty;
    final wantsGrammar = record.strings('grammar_axis_ids').isNotEmpty;
    if (!wantsWords && !wantsGrammar) return const SizedBox.shrink();
    final words = wantsWords
        ? ref.watch(presentRecordsProvider((code: args.contentCode, file: 'words')))
        : null;
    // The meaning language's copy, where it is a different language at
    // all. Learning Arabic with Arabic meanings is a pair the app allows,
    // and there the honest list is the words themselves with no gloss,
    // not each word repeated as its own meaning.
    final meanings = !wantsWords || args.backCode == args.contentCode
        ? null
        : ref.watch(presentRecordsProvider((code: args.backCode, file: 'words')));
    final grammar = wantsGrammar
        ? ref.watch(presentRecordsProvider((code: args.contentCode, file: 'grammar')))
        : null;
    // Still unpacking a section is not the same as not having it: showing
    // half the ending first and the rest a moment later would move the
    // page under the reader, so the ending waits for every answer it asked
    // for and then appears once, whole.
    if ((words?.isLoading ?? false) ||
        (meanings?.isLoading ?? false) ||
        (grammar?.isLoading ?? false)) {
      return const SizedBox.shrink();
    }
    final section = grammar?.value;
    final end = readingTextEnd(
      record,
      words: words?.value,
      meaningWords: meanings?.value,
      grammar: section,
    );
    if (end.words.isEmpty && end.grammar.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...textWordTiles(context, args, end.words),
        // The whole section rides along, not just the three cards, so a
        // card opened from here can still end with its neighbours.
        ...textGrammarTiles(context, args, section ?? const [], end.grammar),
      ],
    );
  }
}
