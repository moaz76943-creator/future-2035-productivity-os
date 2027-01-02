import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../application/learn_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/content_records.dart';
import '../domain/record_access.dart';
import '../domain/story_episode_display.dart';
import '../domain/story_links.dart';
import 'exercise_card.dart';
import 'learn_widgets.dart';
import 'section_common.dart';
import 'verbs_screen.dart';

/// How an episode ends: the words it was written around, the verbs and
/// exercises the packs prove belong to them, then the line that makes
/// the next episode worth opening.
///
/// The order is the whole design. The questions above this check what
/// happened while the story is still fresh, the words turn that reading
/// into cards the learner will meet again, and the cliffhanger comes
/// last because a hook followed by a quiz is not a hook any more. Words
/// before the body would also have been a defensible lesson, but several
/// episodes name the thing that goes wrong among their target words, and
/// previewing it spends the story's one surprise on a vocabulary list.
///
/// [onNextEpisode] is null wherever the surrounding page cannot honestly
/// offer the next episode, which today means the lesson player: it holds
/// one episode from a daily plan, not the series, and leaving the plan
/// mid-lesson would lose the learner's place in it. The cliffhanger
/// still shows there, because wanting the next episode is a reason to
/// open Stories after the lesson. The button never carries the next
/// episode's title. Titles sit in the series list for anyone choosing
/// where to read, but printing one under the hook would answer, in five
/// words, the question the hook just asked.
class StoryEpisodeEnd extends ConsumerWidget {
  const StoryEpisodeEnd({
    super.key,
    required this.args,
    required this.record,
    required this.itemId,
    this.onNextEpisode,
    this.nextEpisodeNumber,
  });

  final SectionArgs args;
  final Rec record;

  /// The episode's own progress id (`series#episode`). Word cards hang
  /// off it as `#w0`, `#w1`…, the same shape key phrases use, so the same
  /// word in two episodes is two meetings with it and re-adding one card
  /// cannot duplicate it.
  final String itemId;

  final void Function(BuildContext context)? onNextEpisode;
  final int? nextEpisodeNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final plain = storyWords(record, args.backCode);
    final cliffhanger = storyCliffhanger(record);
    if (plain.isEmpty && cliffhanger == null && onNextEpisode == null) {
      return const SizedBox.shrink();
    }
    // Links resolve only against sections already on the phone; a
    // section nobody downloaded answers null and simply resolves
    // nothing, so the ending below is the plain one until — and unless
    // — the packs prove more. The gloss language's words are asked for
    // only where an episode actually glosses in it, and only to tell
    // apart word records that share one value.
    final glossCodes = {
      for (final w in record.maps('target_words'))
        if (w.s('meaning_ar') != null) 'ar',
      for (final w in record.maps('target_words'))
        if (w.s('meaning_en') != null) 'en',
    }..remove(args.contentCode);
    final words = plain.isEmpty
        ? null
        : ref.watch(presentRecordsProvider((code: args.contentCode, file: 'words')));
    final verbIndex = plain.isEmpty
        ? null
        : ref.watch(presentRecordsProvider((code: args.contentCode, file: 'verbs_index')));
    final exercises = plain.isEmpty
        ? null
        : ref.watch(presentRecordsProvider((code: args.contentCode, file: 'exercises')));
    final gloss = {
      for (final code in glossCodes)
        code: ref.watch(presentRecordsProvider((code: code, file: 'words'))),
    };
    final loading =
        (words?.isLoading ?? false) ||
        (verbIndex?.isLoading ?? false) ||
        (exercises?.isLoading ?? false) ||
        gloss.values.any((g) => g.isLoading);
    final links = loading
        ? null
        : resolveStoryLinks(
            record,
            backCode: args.backCode,
            words: words?.value,
            glossWords: {for (final e in gloss.entries) e.key: e.value.value},
            verbIndex: verbIndex?.value,
            exercises: exercises?.value,
          );
    final rows =
        links?.words ??
        [
          for (final w in plain)
            (word: w.word, meaning: w.meaning, conceptId: null, verbId: null),
        ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (rows.isNotEmpty) ...[
          DetailHeading(l10n.learnStoryWords),
          for (final (i, w) in rows.indexed)
            MaterialTile(
              key: Key('learnStoryWord_$i'),
              text: w.word,
              tag: args.tag,
              meaning: w.meaning?.text,
              meaningTag: w.meaning?.tag,
              trailing: [
                // Speak and add-to-study, wired exactly as every other
                // section wires them. A word the packs prove is a
                // word-section record is added as that record, so the
                // same word met in a story and in Words is one card,
                // not two; an unproven word keeps its episode card.
                // The back keeps the gloss's own language, and a word
                // without a gloss keeps its speaker and loses only the
                // one-faced card.
                RecordActions(
                  args: args,
                  section: w.conceptId == null
                      ? ContentSection.stories
                      : ContentSection.words,
                  itemId: w.conceptId ?? '$itemId#w$i',
                  front: w.word,
                  back: w.meaning?.text ?? '',
                  backTextTag: w.meaning?.tag,
                ),
              ],
            ),
        ],
        if (links != null && links.verbs.isNotEmpty) ...[
          DetailHeading(l10n.secVerbs),
          for (final entry in links.verbs) _verbTile(context, entry),
        ],
        if (links != null && links.exercises.isNotEmpty) ...[
          DetailHeading(l10n.secExercises),
          for (final exercise in links.exercises) _exerciseTile(context, exercise),
        ],
        if (cliffhanger != null || onNextEpisode != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.lg),
            child: _hook(context, cliffhanger),
          ),
      ],
    );
  }

  /// One verb the episode's words prove, opening its table itself.
  ///
  /// The same row a dialogue ends with: base form, the English lemma
  /// under it in its own tag, and a tap that is looking something up,
  /// not finishing a verb item the path had not handed out yet.
  Widget _verbTile(BuildContext context, Rec record) {
    final entry = VerbIndexEntry.parse(record);
    if (entry == null) return const SizedBox.shrink();
    return MaterialTile(
      key: Key('learnStoryVerb_${entry.id}'),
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

  /// One exercise the packs built from this episode's words or verbs.
  ///
  /// The exercise record itself names the word or verb it drills, so
  /// this row is that link made visible; answering it records against
  /// the same item through the card's own wiring, once.
  Widget _exerciseTile(BuildContext context, Rec exercise) {
    final prompt = exercise.nested('prompt') ?? const <String, dynamic>{};
    final preview =
        prompt.s('text_with_blank') ??
        prompt.s('word') ??
        prompt.s('wrong_text') ??
        prompt.s('base_form') ??
        prompt.strings('tiles').join(' ');
    return MaterialTile(
      key: Key('learnStoryExercise_${exercise.s('exercise_id')}'),
      text: preview,
      tag: args.tag,
      caption: exerciseInstruction(context.l10n, exercise.s('type')),
      trailing: const [Icon(Icons.chevron_right_rounded)],
      onTap: () => openDetail(
        context,
        DetailPage(
          title: exerciseInstruction(context.l10n, exercise.s('type')),
          children: [ExerciseCard(args: args, record: exercise, onAnswered: (_) {})],
        ),
      ),
    );
  }

  /// The hook on its own light surface, with the way onward inside it.
  ///
  /// The recessed tint and the book mark separate the author's closing
  /// line from the interface around it without a heading that would have
  /// to name it in 81 languages and would only say what the line itself
  /// does better. No italic: several scripts here have none, and a
  /// synthesised slant on Arabic or Devanagari looks like a rendering
  /// fault, not emphasis.
  Widget _hook(BuildContext context, String? cliffhanger) {
    final l10n = context.l10n;
    final next = nextEpisodeNumber;
    return Material(
      key: const Key('learnStoryCliffhanger'),
      color: context.lux.recessed,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
        side: BorderSide(color: context.lux.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cliffhanger != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.auto_stories_rounded, color: context.lux.ink2),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Directed(
                      cliffhanger,
                      tag: args.tag,
                      style: context.text.bodyLarge?.copyWith(
                        height: 1.6,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SpeakButton(text: cliffhanger, tag: args.tag),
                ],
              ),
            if (onNextEpisode case final open?) ...[
              if (cliffhanger != null) const SizedBox(height: Space.md),
              FilledButton.icon(
                key: const Key('learnStoryNextEpisode'),
                onPressed: () => open(context),
                icon: const Icon(Icons.chevron_right_rounded),
                // "Next episode · Episode 3": where the button goes and
                // how far into the series that is, with no title to spoil
                // the line above it.
                label: Text(
                  next == null
                      ? l10n.learnStoryNext
                      : '${l10n.learnStoryNext} · ${l10n.learnStoryEpisode(next)}',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
