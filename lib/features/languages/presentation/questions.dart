import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/record_access.dart';
import 'section_common.dart';

/// Multiple-choice questions attached to a text or an episode.
///
/// Answers are checked one at a time with the data's own explanation, not
/// held back to a score at the end: the explanation is where the learning
/// is, and by the end of five questions nobody remembers why they picked
/// the second option. The score is still reported and stored, because
/// progress should know what the learner can do.
class Questions extends StatefulWidget {
  const Questions({
    super.key,
    required this.questions,
    required this.tag,
    required this.backCode,
    this.onDone,
  });

  final List<Rec> questions;
  final String tag;
  final String backCode;
  final void Function(int correct, int total)? onDone;

  @override
  State<Questions> createState() => _QuestionsState();
}

class _QuestionsState extends State<Questions> {
  final _picked = <int, int>{};
  var _reported = false;

  /// A question with no options can never be picked, so counting it left
  /// the set permanently unfinished. It is dropped from the set entirely.
  List<Rec> get _usable => [
    for (final q in widget.questions)
      if (_answerable(q)) q,
  ];

  /// A question is answerable only when its key points at a real option
  /// and no two options read the same: an out-of-range key can never be
  /// picked correctly, and identical options would grade identical taps
  /// differently. Both leave the score and the total together.
  static bool _answerable(Rec q) {
    final options = q.strings('options');
    final answer = q.i('answer_index');
    if (options.isEmpty || answer == null || answer < 0 || answer >= options.length) {
      return false;
    }
    final seen = <String>{};
    return options.every((o) => seen.add(o.trim()));
  }

  int get _correct => [
    for (final e in _picked.entries)
      if (_usable[e.key].i('answer_index') == e.value) e.key,
  ].length;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_usable.isEmpty) return const SizedBox.shrink();
    final finished = _picked.length == _usable.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DetailHeading(l10n.learnQuestionsCount(_usable.length)),
        for (final (index, q) in _usable.indexed) _question(context, index, q),
        if (finished)
          Padding(
            padding: const EdgeInsets.only(top: Space.md),
            child: Text(
              l10n.learnScore(_correct, _usable.length),
              style: context.text.titleMedium,
            ),
          ),
      ],
    );
  }

  Widget _question(BuildContext context, int index, Rec q) {
    final picked = _picked[index];
    final answer = q.i('answer_index');
    return DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directed(q.s('question') ?? '', tag: widget.tag),
          const SizedBox(height: Space.xs),
          for (final (i, option) in q.strings('options').indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xxs),
              child: OutlinedButton(
                key: Key('learnQuestion_${index}_$i'),
                // Colour is never the only signal: the icon says it too.
                style: picked == null
                    ? null
                    : OutlinedButton.styleFrom(
                        foregroundColor: i == answer
                            ? context.lux.success
                            : i == picked
                            ? context.lux.danger
                            : context.lux.ink3,
                      ),
                onPressed: picked == null
                    ? () {
                        setState(() => _picked[index] = i);
                        // Report from the tap, not from build: build may run
                        // for reasons that have nothing to do with answering.
                        if (_picked.length == _usable.length && !_reported) {
                          _reported = true;
                          widget.onDone?.call(_correct, _usable.length);
                        }
                      }
                    : null,
                child: Row(
                  children: [
                    if (picked != null && (i == answer || i == picked)) ...[
                      Icon(i == answer ? Icons.check_rounded : Icons.close_rounded, size: 18),
                      const SizedBox(width: Space.xs),
                    ],
                    Expanded(child: Directed(option, tag: widget.tag)),
                  ],
                ),
              ),
            ),
          if (picked != null) Explanation(q.explained('explanation', widget.backCode)),
        ],
      ),
    );
  }
}
