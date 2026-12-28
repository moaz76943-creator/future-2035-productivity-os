import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/lesson_check.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// The graded checks a lesson step can end with.
///
/// Both answer exactly once. A second tap that quietly improved the rating
/// would make the schedule a record of the learner's best guess after
/// seeing the answer, which is not memory, so the first answer is the one
/// that travels to the SRS and the card then shows what was right.
class ChoiceCheck extends StatefulWidget {
  const ChoiceCheck({
    super.key,
    required this.prompt,
    required this.promptTag,
    required this.options,
    required this.answer,
    required this.answerTag,
    required this.instruction,
    required this.onAnswered,
    this.caption,
  });

  final String prompt;
  final String promptTag;
  final List<String> options;
  final String answer;
  final String answerTag;
  final String instruction;
  final String? caption;
  final void Function(bool correct) onAnswered;

  @override
  State<ChoiceCheck> createState() => _ChoiceCheckState();
}

class _ChoiceCheckState extends State<ChoiceCheck> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    return DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.instruction,
            style: context.text.labelMedium?.copyWith(color: context.lux.ink3),
          ),
          const SizedBox(height: Space.xs),
          Directed(widget.prompt, tag: widget.promptTag, style: context.text.titleMedium),
          if (widget.caption case final c?)
            Text(c, style: context.text.bodyMedium?.copyWith(color: context.lux.ink3)),
          const SizedBox(height: Space.sm),
          for (final (i, option) in widget.options.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xxs),
              child: OutlinedButton(
                key: Key('learnLessonOption_$i'),
                // Colour is never the only signal: the icon says it too,
                // the same rule the text questions already follow.
                style: picked == null
                    ? null
                    : OutlinedButton.styleFrom(
                        foregroundColor: option == widget.answer
                            ? context.lux.success
                            : i == picked
                            ? context.lux.danger
                            : context.lux.ink3,
                      ),
                onPressed: picked == null
                    ? () {
                        setState(() => _picked = i);
                        widget.onAnswered(option == widget.answer);
                      }
                    : null,
                child: Row(
                  children: [
                    if (picked != null && (option == widget.answer || i == picked)) ...[
                      Icon(
                        option == widget.answer ? Icons.check_rounded : Icons.close_rounded,
                        size: 18,
                      ),
                      const SizedBox(width: Space.xs),
                    ],
                    Expanded(child: Directed(option, tag: widget.answerTag)),
                  ],
                ),
              ),
            ),
          if (picked != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.options[picked] == widget.answer
                        ? context.l10n.studyCorrect
                        : context.l10n.studyWrong,
                    style: context.text.titleSmall,
                  ),
                ),
                SpeakButton(text: widget.answer, tag: widget.answerTag),
              ],
            ),
        ],
      ),
    );
  }
}

/// Writing the correct form, for the section whose record is a mistake.
///
/// Multiple choice would not work here: the wrong options would have to be
/// other records' correct forms, which are unrelated enough to give the
/// answer away, or invented mistakes, which teach errors nobody makes.
/// B4 reached the same conclusion for its error-correction exercises and
/// types them too.
class TypedCheck extends StatefulWidget {
  const TypedCheck({
    super.key,
    required this.prompt,
    required this.tag,
    required this.accepted,
    required this.instruction,
    required this.onAnswered,
  });

  final String prompt;
  final String tag;

  /// Every spelling the record itself gives as correct.
  final List<String> accepted;
  final String instruction;
  final void Function(bool correct) onAnswered;

  @override
  State<TypedCheck> createState() => _TypedCheckState();
}

class _TypedCheckState extends State<TypedCheck> {
  final _typed = TextEditingController();
  bool? _ok;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _check() {
    if (_ok != null || _typed.text.trim().isEmpty) return;
    final ok = widget.accepted
        .map((a) => normalizeAnswer(a, lang: widget.tag))
        .contains(normalizeAnswer(_typed.text, lang: widget.tag));
    setState(() => _ok = ok);
    widget.onAnswered(ok);
  }

  @override
  Widget build(BuildContext context) {
    final ok = _ok;
    return DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.instruction,
            style: context.text.labelMedium?.copyWith(color: context.lux.ink3),
          ),
          const SizedBox(height: Space.xs),
          // The mistake stays marked as one, and it is never spoken: the
          // correct form below is the only thing here with a speaker.
          Row(
            children: [
              Icon(Icons.close_rounded, size: 18, color: context.lux.danger),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Directed(
                  widget.prompt,
                  tag: widget.tag,
                  style: context.text.titleMedium?.copyWith(color: context.lux.ink3),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.sm),
          Directionality(
            textDirection: directionOfTag(widget.tag),
            child: TextField(
              key: const Key('learnLessonTyped'),
              controller: _typed,
              enabled: ok == null,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(hintText: context.l10n.studyTypeAnswer),
            ),
          ),
          const SizedBox(height: Space.sm),
          if (ok == null)
            FilledButton(onPressed: _check, child: Text(context.l10n.studyCheck))
          else
            Row(
              children: [
                Icon(
                  ok ? Icons.check_rounded : Icons.close_rounded,
                  color: ok ? context.lux.success : context.lux.danger,
                ),
                const SizedBox(width: Space.xs),
                Expanded(child: Directed(widget.accepted.first, tag: widget.tag)),
                SpeakButton(text: widget.accepted.first, tag: widget.tag),
              ],
            ),
        ],
      ),
    );
  }
}
