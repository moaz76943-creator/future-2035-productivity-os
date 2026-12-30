import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/code_labels.dart';
import '../domain/content_manifest.dart';
import '../domain/record_access.dart';
import 'conversation_simulator_screen.dart';
import 'dialogue_end.dart';
import 'learn_widgets.dart';
import 'questions.dart';
import 'section_common.dart';
import 'story_cast.dart';
import 'story_episode_end.dart';
import 'text_end.dart';

/// Dialogues by situation, and graded texts with their questions.
///
/// The reader in the app is for the learner's own imported texts, with its
/// own storage and annotations; putting a downloaded text there would copy
/// content into user rows, which the whole architecture avoids. So the
/// text is read here, in its own direction, and only the progress row is
/// the learner's.
class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.conversations,
      title: context.l10n.secConversations,
      searchText: (r) => '${r.s('title') ?? ''} ${r.s('section_sub') ?? ''}',
      groupOf: (r) => codeLabel('conversations', r.s('section_main'), args.backCode),
      tile: (c, ref, r) => MaterialTile(
        key: Key('learnDialogue_${r.s('dialogue_id')}'),
        text: r.s('title') ?? '',
        tag: args.tag,
        // The scenario's own title in the explanation language, shipped by
        // the builder from the inventory. The sub-code it replaces
        // (`accessible_travel`) named the same thing to nobody.
        caption: codeCaption([r.cefr, r.explained('scenario_title', args.backCode)?.text]),
        trailing: const [Icon(Icons.chevron_right_rounded)],
        onTap: () => openDetail(c, _DialoguePage(args: args, record: r)),
      ),
    );
  }
}

class _DialoguePage extends ConsumerWidget {
  const _DialoguePage({required this.args, required this.record});

  final SectionArgs args;
  final Rec record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return DetailPage(
      title: record.s('title') ?? l10n.secConversations,
      children: [
        ...dialogueBody(context, args, record),
        const SizedBox(height: Space.md),
        // Reading the dialogue and practising it are different acts:
        // the practice branches on what the learner chooses to say,
        // from this language's downloaded pack alone.
        OutlinedButton(
          key: const Key('learnDialoguePractice'),
          onPressed: () => openDetail(
            context,
            ConversationSimulatorScreen(args: args, record: record),
          ),
          child: Text(l10n.readingPracticeTitle),
        ),
        const SizedBox(height: Space.sm),
        FilledButton(
          onPressed: () {
            recordProgress(
              ref,
              args,
              ContentSection.conversations,
              record.s('dialogue_id') ?? '',
            );
            Navigator.of(context).pop();
          },
          child: Text(l10n.actionDone),
        ),
      ],
    );
  }
}

/// One dialogue without its page furniture. Dialogues carry key phrases
/// but no gloss and no comprehension questions, so the lesson player can
/// present one and record progress, and it schedules nothing: inventing a
/// question the data does not support would be worse than saying so.
///
/// [phrasesFirst] is the treatment order. Every dialogue ships its key
/// expressions, and somebody meeting one again because it kept not
/// sticking should see the three expressions that were actually lost
/// before re-reading ten turns to find them. A first meeting keeps the
/// phrases at the end, where they summarise a dialogue already heard
/// rather than giving it away in advance.
List<Widget> dialogueBody(
  BuildContext context,
  SectionArgs args,
  Rec record, {
  bool phrasesFirst = false,
}) {
    final l10n = context.l10n;
    final roles = {for (final r in record.maps('roles')) r.s('key'): r.s('label')};
    final first = record.maps('roles').firstOrNull?.s('key');
    final opening = <Widget>[
        if (record.s('register_note') case final n?)
          Directed(n, tag: 'ar', style: context.text.bodyMedium),
        const SizedBox(height: Space.md),
    ];
    final turns = <Widget>[
        for (final turn in record.maps('turns'))
          Directionality(
            textDirection: directionOfTag(args.tag),
            child: Align(
            // Speakers alternate sides in the dialogue's own direction, so
            // an Arabic dialogue starts from the right like Arabic does.
            alignment: turn.s('speaker') == first
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.centerEnd,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: DetailCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (roles[turn.s('speaker')] case final role?)
                      Directed(
                        role,
                        tag: args.tag,
                        style: context.text.labelMedium?.copyWith(color: context.lux.ink3),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Directed(turn.s('text') ?? '', tag: args.tag)),
                        // One turn at a time, with the full tag. Playing the
                        // whole dialogue in one voice would blur who says what.
                        SpeakButton(text: turn.s('text') ?? '', tag: args.tag),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          ),
    ];
    final phrases = <Widget>[
        if (record.strings('key_expressions').isNotEmpty) ...[
          DetailHeading(l10n.learnKeyPhrases),
          for (final (i, phrase) in record.strings('key_expressions').indexed)
            MaterialTile(
              key: Key('learnKeyPhrase_$i'),
              text: phrase,
              tag: args.tag,
              trailing: [
                RecordActions(
                  args: args,
                  section: ContentSection.conversations,
                  itemId: '${record.s('dialogue_id')}#k$i',
                  front: phrase,
                  // The dialogue title is the context the phrase came from;
                  // the data carries no gloss, and inventing one is worse.
                  back: record.s('title') ?? '',
                  backTextTag: args.tag,
                ),
              ],
            ),
        ],
    ];
    // A dialogue with no key expressions is just its turns in both orders:
    // the empty list contributes no heading and no gap where one would be.
    // The words and verbs end both orders. Treatment moves the phrases
    // forward because they are what was lost, but a glossed word list
    // above the turns would turn re-reading the dialogue into checking a
    // list, and the dialogue carries no graded check for the list to spoil
    // either way — so the ending simply stays the ending.
    final end = DialogueEnd(args: args, record: record);
    return phrasesFirst
        ? [...opening, ...phrases, ...turns, end]
        : [...opening, ...turns, ...phrases, end];
}

class GradedTextsScreen extends ConsumerWidget {
  const GradedTextsScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.gradedTexts,
      title: context.l10n.secTexts,
      searchText: (r) => '${r.s('title') ?? ''} ${r.s('body') ?? ''}',
      tile: (c, ref, r) => MaterialTile(
        key: Key('learnText_${r.s('text_id')}'),
        text: r.s('title') ?? '',
        tag: args.tag,
        caption: [
          ?r.cefr,
          c.l10n.learnQuestionsCount(r.maps('questions').length),
        ].join(' · '),
        trailing: const [Icon(Icons.chevron_right_rounded)],
        onTap: () => openDetail(c, TextPage(args: args, record: r)),
      ),
    );
  }
}

/// One text, read paragraph by paragraph, then its questions.
class TextPage extends ConsumerWidget {
  const TextPage({
    super.key,
    required this.args,
    required this.record,
    this.section = ContentSection.gradedTexts,
    this.itemId,
    this.title,
    this.onNextEpisode,
    this.nextEpisodeNumber,
  });

  final SectionArgs args;
  final Rec record;
  final ContentSection section;
  final String? itemId;
  final String? title;

  /// The way into the next episode, when the page was opened from a
  /// series that has one. A graded text and a series ending leave it null.
  final void Function(BuildContext context)? onNextEpisode;
  final int? nextEpisodeNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = itemId ?? record.s('text_id') ?? '';
    return DetailPage(
      title: title ?? record.s('title') ?? '',
      children: [
        TextBody(
          args: args,
          record: record,
          section: section,
          itemId: id,
          onNextEpisode: onNextEpisode,
          nextEpisodeNumber: nextEpisodeNumber,
        ),
        if (record.maps('questions').isEmpty)
          FilledButton(
            onPressed: () {
              recordProgress(ref, args, section, id);
              Navigator.of(context).pop();
            },
            child: Text(context.l10n.actionDone),
          ),
      ],
    );
  }
}

/// The text and its questions, shared by the page and the lesson player.
///
/// Answering the questions is what schedules a text, an episode or a track
/// reading, and [onGraded] only tells a surrounding player that it
/// happened. The recording stays here, once, so a player cannot schedule
/// the same answers a second time by remembering to.
class TextBody extends ConsumerWidget {
  const TextBody({
    super.key,
    required this.args,
    required this.record,
    this.section = ContentSection.gradedTexts,
    this.itemId,
    this.onGraded,
    this.onNextEpisode,
    this.nextEpisodeNumber,
    this.wordsAtEnd = true,
  });

  final SectionArgs args;
  final Rec record;
  final ContentSection section;
  final String? itemId;
  final void Function(int correct, int total)? onGraded;

  /// Whether a graded text ends with its words and its grammar here. A
  /// treatment session already opened with both, before the body, so it
  /// turns this off rather than showing the same lists twice in one
  /// sitting. The name dates from when the ending was words alone; the
  /// treatment caller is another owner's file, so the name stayed and this
  /// comment carries the truth.
  final bool wordsAtEnd;
  final void Function(BuildContext context)? onNextEpisode;
  final int? nextEpisodeNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = record.s('body') ?? '';
    final id = itemId ?? record.s('text_id') ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Who is in the story, first of all: the episodes assume the cast
        // is known, and a detail only the cast states cannot carry a
        // question the learner meets before ever seeing it.
        if (section == ContentSection.stories)
          StoryCast(cast: record.maps('cast'), tag: args.tag),
        if (record.s('recap') case final r?)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: Directed(r, tag: args.tag, style: context.text.bodyMedium),
          ),
        for (final paragraph in body.split('\n\n'))
          Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Directed(
                    paragraph.trim(),
                    tag: args.tag,
                    style: context.text.bodyLarge?.copyWith(height: 1.7),
                  ),
                ),
                // Paragraph by paragraph: a whole text in one utterance
                // cannot be paused, repeated or followed.
                SpeakButton(text: paragraph.trim(), tag: args.tag),
              ],
            ),
          ),
        Questions(
          questions: record.maps('questions'),
          tag: args.tag,
          backCode: args.backCode,
          onDone: (correct, total) {
            recordProgress(ref, args, section, id, correct: correct, total: total);
            onGraded?.call(correct, total);
          },
        ),
        // An episode ends with its words and its hook, and a graded text
        // ends with its own words and the grammar it practised — the
        // deliberate design this comment once waited for, in text_end.dart.
        // The section still decides which ending a record gets, not the
        // presence of a field, so an episode never grows a text's list by
        // accident.
        if (section == ContentSection.gradedTexts && wordsAtEnd)
          TextEnd(args: args, record: record),
        if (section == ContentSection.stories)
          StoryEpisodeEnd(
            args: args,
            record: record,
            itemId: id,
            onNextEpisode: onNextEpisode,
            nextEpisodeNumber: nextEpisodeNumber,
          ),
      ],
    );
  }
}
