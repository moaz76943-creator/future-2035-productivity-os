import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../domain/content_manifest.dart';
import '../domain/content_records.dart';
import '../domain/content_srs.dart';
import '../domain/record_access.dart';
import '../domain/verb_check.dart';
import 'lesson_check_card.dart';
import 'section_common.dart';
import 'verbs_screen.dart';

/// A verb inside a lesson, once its tier is on the phone.
///
/// The check is built from the loaded table, which is why this section
/// cannot follow the others through the step's own check: an exercise
/// scheduled `present|1sg`, and only the table knows what form that is
/// or which other forms would be honest wrong answers. A verb whose
/// forms do not differ enough to ask about — some Chinese verbs have
/// one form for the whole table — can only be read and marked done.
///
/// A cell that was due and is no longer in the table is neither of
/// those. It gets its own state here, with the table to read and
/// nothing recorded: asking about another cell and storing the answer
/// as evidence about this one is what used to happen, and marking it
/// done would invent the other half of the same lie. The review stays
/// due, the player's skip carries no penalty, and if a later content
/// version brings the cell back the schedule is still there to meet it.
class LessonVerbStep extends ConsumerWidget {
  const LessonVerbStep({
    super.key,
    required this.args,
    required this.item,
    required this.record,
    required this.review,
    required this.answered,
    required this.onCellAnswered,
    required this.onFinished,
  });

  final SectionArgs args;
  final ContentRef item;
  final Rec record;
  final bool review;
  final bool answered;

  /// `(correct, facet)` for the cell that was actually asked about.
  /// The step owns the recording, so this widget never decides what an
  /// answer means for the schedule.
  final void Function(bool correct, String facet) onCellAnswered;
  final void Function(int correct, int total) onFinished;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = VerbIndexEntry.parse(record);
    if (entry == null) return Text(context.l10n.learnNoResults);
    final table = ref.watch(
      verbTableProvider((code: args.contentCode, verbId: entry.id, tierFile: entry.tierFile)),
    );
    return AsyncValueView<Rec?>(
      value: table,
      onRetry: () => ref.invalidate(
        verbTableProvider((code: args.contentCode, verbId: entry.id, tierFile: entry.tierFile)),
      ),
      data: (r) {
        if (r == null) return Text(context.l10n.learnNoResults);
        final view = VerbTableView(args: args, entry: entry, record: r);
        return switch (verbCheck(r, item.facet, backCode: args.backCode, lang: args.tag)) {
          VerbCheckMissing() => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DetailCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 20, color: context.lux.ink3),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Text(
                        context.l10n.learnVerbCellMissing,
                        key: const Key('learnLessonVerbCellMissing'),
                        style: context.text.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.md),
              view,
            ],
          ),
          VerbCheckNone() => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              view,
              const SizedBox(height: Space.md),
              FilledButton(
                key: const Key('learnLessonVerbDone'),
                onPressed: answered
                    ? null
                    : () {
                        recordProgress(ref, args, ContentSection.verbs, item.itemId);
                        onFinished(0, 0);
                      },
                child: Text(context.l10n.actionDone),
              ),
            ],
          ),
          VerbCheckReady(:final question) => _asked(context, view, question),
        };
      },
    );
  }

  Widget _asked(BuildContext context, Widget view, VerbQuestion check) {
    final card = ChoiceCheck(
      key: const ValueKey('lessonVerbCheck'),
      prompt: check.prompt,
      promptTag: args.tag,
      options: check.options,
      answer: check.answer,
      answerTag: args.tag,
      instruction: context.l10n.exerciseVerbForm,
      onAnswered: (ok) => onCellAnswered(ok, check.facet),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: review
          ? [
              card,
              if (answered) ...[const SizedBox(height: Space.md), view],
            ]
          : [view, const SizedBox(height: Space.md), card],
    );
  }
}
