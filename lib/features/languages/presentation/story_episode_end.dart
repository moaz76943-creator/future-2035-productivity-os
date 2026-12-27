import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/content_manifest.dart';
import '../domain/record_access.dart';
import '../domain/story_episode_display.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// How an episode ends: the words it was written around, then the line
/// that makes the next episode worth opening.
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
class StoryEpisodeEnd extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final words = storyWords(record, args.backCode);
    final cliffhanger = storyCliffhanger(record);
    if (words.isEmpty && cliffhanger == null && onNextEpisode == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (words.isNotEmpty) ...[
          DetailHeading(l10n.learnStoryWords),
          for (final (i, w) in words.indexed)
            MaterialTile(
              key: Key('learnStoryWord_$i'),
              text: w.word,
              tag: args.tag,
              meaning: w.meaning?.text,
              meaningTag: w.meaning?.tag,
              trailing: [
                // Speak and add-to-study, wired exactly as every other
                // section wires them: the card is a snapshot in the
                // stories deck for this language, the back keeps the
                // gloss's own language, and a word without a gloss keeps
                // its speaker and loses only the one-faced card.
                RecordActions(
                  args: args,
                  section: ContentSection.stories,
                  itemId: '$itemId#w$i',
                  front: w.word,
                  back: w.meaning?.text ?? '',
                  backTextTag: w.meaning?.tag,
                ),
              ],
            ),
        ],
        if (cliffhanger != null || onNextEpisode != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.lg),
            child: _hook(context, cliffhanger),
          ),
      ],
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
