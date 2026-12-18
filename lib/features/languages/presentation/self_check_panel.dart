import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// A mismatch nobody can call wrong, shown so the learner can judge it.
///
/// Nothing here is red, nothing says "wrong", and no tile or word is picked
/// out. Highlighting the position that differs would claim we know which
/// position broke a rule, and we have no parser for these languages; all we
/// know is that two texts are not identical. So both texts sit here whole,
/// in neutral colours, in their own direction, with a sentence saying the
/// learner's version may be right too.
///
/// Continue is the default and the larger button. "I really got it wrong"
/// is small and optional, for someone who can see their order was scrambled,
/// and it is the only thing in this flow that can produce an Again.
class SelfCheckPanel extends StatelessWidget {
  const SelfCheckPanel({
    super.key,
    required this.yours,
    required this.original,
    required this.tag,
    required this.note,
    required this.onContinue,
    required this.onIWasWrong,
    this.explanation,
  });

  /// What the learner built or typed, exactly as they left it.
  final String yours;

  /// The source sentence, whole.
  final String original;
  final String tag;

  /// Why this is not a verdict. Word order and correction say it differently,
  /// so the caller passes its own string.
  final String note;
  final VoidCallback onContinue;
  final VoidCallback onIWasWrong;

  /// The record's own explanation, when it has one, with its tag.
  final ({String text, String tag})? explanation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: context.lux.recessed,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: context.lux.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _labelled(context, l10n.exerciseYours, yours, speak: false),
          const SizedBox(height: Space.sm),
          _labelled(context, l10n.exerciseOriginal, original, speak: true),
          const SizedBox(height: Space.sm),
          Text(note, style: context.text.bodyMedium?.copyWith(color: context.lux.ink2)),
          if (explanation case final e?) ...[
            const SizedBox(height: Space.xs),
            Directed(e.text, tag: e.tag, style: context.text.bodyMedium),
          ],
          const SizedBox(height: Space.md),
          FilledButton(
            key: const Key('learnSelfCheckContinue'),
            onPressed: onContinue,
            child: Text(l10n.actionContinue),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('learnSelfCheckIWasWrong'),
              onPressed: onIWasWrong,
              child: Text(l10n.exerciseIWasWrong),
            ),
          ),
        ],
      ),
    );
  }

  /// Only the source gets a speaker. Reading the learner's scrambled order
  /// aloud in a confident voice would teach it as a sentence.
  Widget _labelled(BuildContext context, String label, String text, {required bool speak}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: context.text.labelMedium?.copyWith(color: context.lux.ink3)),
          const SizedBox(height: Space.xxs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Directed(text, tag: tag, style: context.text.titleMedium),
              ),
              if (speak && text.trim().isNotEmpty) SpeakButton(text: text, tag: tag),
            ],
          ),
        ],
      );
}
