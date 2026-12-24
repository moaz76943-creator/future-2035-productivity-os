import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../application/learn_providers.dart';
import '../domain/content_links.dart';
import '../domain/content_records.dart';
import '../domain/record_access.dart';
import 'learn_widgets.dart';
import 'leech_extras.dart';
import 'section_common.dart';
import 'verbs_screen.dart';

/// How a dialogue ends: the words its turns actually use, with their
/// meanings, and then the verbs, each opening its own table.
///
/// Dialogues have shipped `linked_concept_ids` and `linked_verb_ids` all
/// along — 65,964 concept links and 45,291 verb links across the 19,412
/// dialogues in the 2026-12-19 packs, measured in the packs themselves
/// rather than in the sources — and until now nothing in Dart read either
/// field. The links are also being repaired language by language as this
/// is written, because many were hollow or inherited from the English
/// scenario without anyone reading the dialogue they sat under. That
/// repair is exactly why the display cannot wait for a tidier moment: a
/// field that ships to the phone and reaches no screen is work nobody can
/// check, and the first learner to open a dialogue is the cheapest honest
/// test of whether the repaired links say something true.
///
/// The order follows a graded text's ending. The key phrases above this
/// already summarise the dialogue, the words then turn it into cards —
/// each one speakable and addable to study as the word itself, not as a
/// copy that belongs to this dialogue alone — and the verbs follow,
/// because a table is the optional deeper look. Nothing here schedules
/// the dialogue or records progress: the phrases keep their own study
/// buttons, and following a verb is looking something up, not finishing
/// a verb item the path had not handed out yet.
///
/// Absence renders as absence, and each absence is its own. The sections
/// come off the disk through `presentRecordsProvider`, which answers null
/// for a section nobody downloaded, and a dialogue must not surprise
/// anyone with a download any more than a reading page may. A phone
/// without the words still gets the verbs, a phone without the verb index
/// still gets the words, and a dialogue whose turns honestly use no table
/// verb — those exist on purpose — leaves no heading and no gap behind
/// it. Opening a verb is the one deliberate exception: the table page
/// downloads that verb's single tier if it is missing, exactly as the
/// verbs section does, because the learner asked for that table by name.
///
/// The headings are the section names the app already carries in every
/// language, and the note under the words is the text ending's own. A
/// dialogue-specific trio ("Words from this dialogue" and its friends)
/// would read a little better, but it costs three new keys in 71
/// localization files plus a review pass, and "Words" over a list at the
/// foot of a dialogue promises nothing false. The note matters more than
/// the heading does: the repaired links keep a concept the dialogue
/// mentions inflected or by a clear synonym, so the dictionary form here
/// often does not stand in the turns exactly as written.
class DialogueEnd extends ConsumerWidget {
  const DialogueEnd({super.key, required this.args, required this.record});

  final SectionArgs args;
  final Rec record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A field the pack does not carry asks the disk nothing for it. The
    // builder drops an empty list before writing, so a dialogue with no
    // verbs costs no unpacking of the verb index to discover that.
    final wantsWords = record.strings('linked_concept_ids').isNotEmpty;
    final wantsVerbs = record.strings('linked_verb_ids').isNotEmpty;
    if (!wantsWords && !wantsVerbs) return const SizedBox.shrink();
    final words = wantsWords
        ? ref.watch(presentRecordsProvider((code: args.contentCode, file: 'words')))
        : null;
    // The meaning language's copy, where it is a different language at
    // all — the same pairing the text ending keeps, for the same reason.
    final meanings = !wantsWords || args.backCode == args.contentCode
        ? null
        : ref.watch(presentRecordsProvider((code: args.backCode, file: 'words')));
    final verbIndex = wantsVerbs
        ? ref.watch(presentRecordsProvider((code: args.contentCode, file: 'verbs_index')))
        : null;
    // Still unpacking is not the same as not having it: half the ending
    // first would move the page under the reader, so the ending waits for
    // every answer it asked for and then appears once, whole.
    if ((words?.isLoading ?? false) ||
        (meanings?.isLoading ?? false) ||
        (verbIndex?.isLoading ?? false)) {
      return const SizedBox.shrink();
    }
    final end = dialogueEnd(
      record,
      words: words?.value,
      meaningWords: meanings?.value,
      verbIndex: verbIndex?.value,
    );
    if (end.words.isEmpty && end.verbs.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...textWordTiles(
          context,
          args,
          end.words,
          heading: l10n.secWords,
          keyPrefix: 'learnDialogueWord',
        ),
        if (end.verbs.isNotEmpty) ...[
          DetailHeading(l10n.secVerbs),
          for (final entry in end.verbs) _verbTile(context, entry),
        ],
      ],
    );
  }

  /// One verb by its base form, opening the table itself.
  ///
  /// Rows, not tables: a dialogue links a handful of verbs, and printing
  /// a full conjugation under every conversation would bury the
  /// conversation. The English lemma rides under the form because that is
  /// what the index carries and what the verbs section already shows; it
  /// keeps its own tag, so it is never laid out or spoken as if it were
  /// the language being learned. [dialogueVerbs] has already dropped an
  /// entry with no base form, so this never prints a verb code.
  Widget _verbTile(BuildContext context, Rec record) {
    final entry = VerbIndexEntry.parse(record);
    if (entry == null) return const SizedBox.shrink();
    return MaterialTile(
      key: Key('learnDialogueVerb_${entry.id}'),
      text: entry.baseForm ?? '',
      tag: args.tag,
      meaning: entry.lemmaEn,
      meaningTag: 'en',
      trailing: [
        if (entry.baseForm case final b?) SpeakButton(text: b, tag: args.tag),
        const Icon(Icons.chevron_right_rounded),
      ],
      onTap: () => openDetail(context, VerbTablePage(args: args, entry: entry)),
    );
  }
}
