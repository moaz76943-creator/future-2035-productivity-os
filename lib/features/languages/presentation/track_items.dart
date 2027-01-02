import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/content_manifest.dart';
import '../domain/record_access.dart';
import 'learn_widgets.dart';
import 'questions.dart';
import 'section_common.dart';

/// The authored material inside a goal-track module.
///
/// References are the other half of a track and they lead into the sections
/// they point at. This half exists nowhere else: the airport dialogue, the
/// interview, the phrases, the exam reading and listening, the writing and
/// speaking prompts, and one task per module with its own success criterion.
/// The pack carries them inside their module, so a language whose specialist
/// content is not written yet simply shows its references.
///
/// One page renders all eight types from the fields each one has, rather than
/// eight pages that drift. A listening item hides its text behind the same
/// button dialogue listening uses, because reading the announcement first is
/// not listening practice, and its questions come after either way.
class TrackItemPage extends ConsumerWidget {
  const TrackItemPage({super.key, required this.args, required this.item});

  final SectionArgs args;
  final Rec item;

  @override
  Widget build(BuildContext context, WidgetRef ref) => DetailPage(
    title: item.s('title') ?? item.s('title_ar') ?? context.l10n.learnGoalTracks,
    children: [
      TrackItemBody(args: args, item: item),
      if (item.maps('questions').isEmpty) ...[
        const SizedBox(height: Space.md),
        FilledButton(
          onPressed: () {
            // No questions, so no schedule: a phrase read once is not a
            // review, and recordProgress already knows that.
            recordProgress(ref, args, ContentSection.goalTracks, item.s('id') ?? '');
            Navigator.of(context).pop();
          },
          child: Text(context.l10n.actionDone),
        ),
      ],
    ],
  );
}

/// One authored track item and its questions, shared by its page and the
/// lesson player. As with a text, the questions record themselves here and
/// [onGraded] only reports that they did.
class TrackItemBody extends ConsumerStatefulWidget {
  const TrackItemBody({super.key, required this.args, required this.item, this.onGraded});

  final SectionArgs args;
  final Rec item;
  final void Function(int correct, int total)? onGraded;

  @override
  ConsumerState<TrackItemBody> createState() => _TrackItemBodyState();
}

class _TrackItemBodyState extends ConsumerState<TrackItemBody> {
  var _shown = false;

  Rec get item => widget.item;
  SectionArgs get args => widget.args;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = item.s('type');
    final body = item.s('text');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item.s('cefr') case final level?)
          Text(l10n.learnLevel(level), style: context.text.labelMedium),
        const SizedBox(height: Space.sm),
        // A task is written to the learner in Arabic, with what success
        // looks like. Both travel as they are.
        if (item.s('prompt_ar') case final p?) Directed(p, tag: 'ar'),
        if (item.s('success_ar') case final s?)
          Padding(
            padding: const EdgeInsets.only(top: Space.sm),
            child: DetailCard(child: Directed(s, tag: 'ar')),
          ),
        if (item.s('prompt') case final p?) ...[
          Directed(p, tag: args.tag),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SpeakButton(text: p, tag: args.tag),
          ),
        ],
        if (item.s('guide_ar') case final g?)
          Padding(
            padding: const EdgeInsets.only(top: Space.sm),
            child: Directed(g, tag: 'ar', style: context.text.bodyMedium),
          ),
        for (final turn in item.maps('turns')) _turn(context, turn),
        if (body != null && type == 'listening' && !_shown) ...[
          SpeakButton(text: body, tag: args.tag),
          OutlinedButton(
            key: const Key('learnTrackShowText'),
            onPressed: () => setState(() => _shown = true),
            child: Text(l10n.studyShowText),
          ),
        ] else if (body != null)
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
                  SpeakButton(text: paragraph.trim(), tag: args.tag),
                ],
              ),
            ),
        if (item.s('gloss_ar') case final g?) Directed(g, tag: 'ar'),
        Questions(
          questions: item.maps('questions'),
          tag: args.tag,
          backCode: args.backCode,
          onDone: (correct, total) {
            recordProgress(
              ref,
              args,
              ContentSection.goalTracks,
              item.s('id') ?? '',
              correct: correct,
              total: total,
            );
            widget.onGraded?.call(correct, total);
          },
        ),
      ],
    );
  }

  Widget _turn(BuildContext context, Rec turn) {
    final roles = {for (final r in item.maps('roles')) r.s('key'): r.s('label')};
    final first = item.maps('roles').firstOrNull?.s('key');
    return Directionality(
      textDirection: directionOfTag(args.tag),
      child: Align(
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
                Directed(role, tag: args.tag, style: context.text.labelMedium),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Directed(turn.s('text') ?? '', tag: args.tag)),
                  SpeakButton(text: turn.s('text') ?? '', tag: args.tag),
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

/// What a module's authored items are called in its list. A phrase has no
/// title and needs none; a task's title is Arabic, because the task is.
({String text, String tag}) trackItemTitle(Rec item, String tag) {
  if (item.s('title') case final t?) return (text: t, tag: tag);
  if (item.s('title_ar') case final t?) return (text: t, tag: 'ar');
  return (text: item.s('text') ?? item.s('stem') ?? item.s('id') ?? '', tag: tag);
}
