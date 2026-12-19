import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/learn_providers.dart';
import '../domain/content_links.dart';
import '../domain/record_access.dart';
import 'leech_extras.dart';
import 'section_common.dart';

/// How a graded text ends on an ordinary reading: the words it was written
/// around, with their meanings, after the questions.
///
/// Every graded text has shipped `target_concept_ids` all along — 54,196
/// links across 6,400 texts in 80 languages by the 2026-12-19 measurement
/// of the canonical sources — and until the treatment session nothing read
/// them. Treatment alone was not enough, because that session sits behind
/// the leech constant and opens only for a text somebody keeps failing;
/// the learner who reads a text once, in the section or in the daily
/// lesson, is exactly the learner the words were chosen for.
///
/// The order mirrors a story episode's ending and opposes treatment's,
/// deliberately in both directions. A first reading earns its questions
/// unaided, because the answers are what schedules the text and a glossed
/// word list above the body would quietly grade the list instead. The
/// words then turn that reading into cards, each one speakable and
/// addable to study as the word itself, not as a copy that belongs to this
/// text alone. Somebody who has failed the same text eight times needs the
/// reverse, and `treatmentTextExtras` gives it to them; the rows are the
/// same shared list either way.
///
/// Nothing here downloads anything. The words sections come off the disk
/// through `presentRecordsProvider`, which answers null for a section
/// nobody downloaded, and a reading page must not surprise anyone with a
/// download any more than a lesson may. Absence renders as absence: while
/// the disk is still answering, where the words section is not on the
/// phone, and where every linked concept dropped out, this contributes no
/// heading and no gap. No pronunciation is shown in any case — the value
/// and its meaning are the whole row, and the store strips written
/// pronunciation while it unpacks, so there is nothing here to leak.
class TextWordsEnd extends ConsumerWidget {
  const TextWordsEnd({super.key, required this.args, required this.record});

  final SectionArgs args;
  final Rec record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A text with no links asks the disk nothing. Every current text has
    // them, but a pack built before the field existed should cost no
    // unpacking of two words sections to discover that.
    if (record.strings('target_concept_ids').isEmpty) {
      return const SizedBox.shrink();
    }
    final words = ref.watch(presentRecordsProvider((code: args.contentCode, file: 'words')));
    // The meaning language's copy, where it is a different language at
    // all. Learning Arabic with Arabic meanings is a pair the app allows,
    // and there the honest list is the words themselves with no gloss,
    // not each word repeated as its own meaning.
    final meanings = args.backCode == args.contentCode
        ? null
        : ref.watch(presentRecordsProvider((code: args.backCode, file: 'words')));
    final mine = words.value;
    if (mine == null) return const SizedBox.shrink();
    // Still unpacking the meaning section is not the same as not having
    // it: showing unglossed rows first and glossed ones a moment later
    // would move the page under the reader, so the list waits for both
    // answers and then appears once, whole.
    if (meanings != null && meanings.isLoading) return const SizedBox.shrink();
    final shown = readingTextWords(record, words: mine, meaningWords: meanings?.value);
    if (shown.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: textWordTiles(context, args, shown),
    );
  }
}
