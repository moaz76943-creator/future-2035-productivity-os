import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/localization/app_locales.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/answer_scoring.dart';
import '../domain/common_error_display.dart';
import '../domain/content_manifest.dart';
import '../domain/exercise_grading.dart';
import '../domain/record_access.dart';
import 'learn_widgets.dart';
import 'record_exercise.dart';
import 'section_common.dart';
import 'self_check_panel.dart';
import 'word_order_tiles.dart';

String exerciseInstruction(AppLocalizations l10n, String? type) => switch (type) {
  'word_meaning' => l10n.exerciseWordMeaning,
  'fill_blank' => l10n.exerciseFillBlank,
  'verb_form' => l10n.exerciseVerbForm,
  'word_order' => l10n.exerciseWordOrder,
  'error_correction' => l10n.exerciseErrorCorrection,
  _ => l10n.secExercises,
};

/// One exercise, wherever it is met: the catalogue, a session, or today's
/// lesson. A second rendering for the player would drift from this one, and
/// the learner would meet the same record looking like two different things.
class ExerciseCard extends ConsumerStatefulWidget {
  const ExerciseCard({
    super.key,
    required this.args,
    required this.record,
    required this.onAnswered,
  });

  final SectionArgs args;
  final Rec record;
  final void Function(ExerciseOutcome) onAnswered;

  @override
  ConsumerState<ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends ConsumerState<ExerciseCard> {
  ExerciseOutcome? _outcome;

  /// The learner's text while they judge a mismatch. Nothing is recorded
  /// yet: the panel's buttons decide, so neither has to unsay the other.
  String? _judging;
  var _wasJudged = false;
  final _typed = TextEditingController();

  bool get _locked => _outcome != null || _judging != null;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _finish(ExerciseOutcome outcome) {
    if (_outcome != null) return;
    setState(() {
      _outcome = outcome;
      _judging = null;
    });
    widget.onAnswered(outcome);
    recordExerciseOutcome(
      ref,
      widget.args,
      ContentSection.exercises,
      widget.record.s('exercise_id') ?? '',
      outcome,
      srsRef: widget.record.nested('srs_ref'),
    );
  }

  /// A match is proved right in every kind. A mismatch is only proved wrong
  /// where the record says the app can judge it; elsewhere the learner sees
  /// both texts and decides.
  void _checked(bool matched, String yours) {
    if (_locked) return;
    if (matched) return _finish(ExerciseOutcome.correct);
    final onMismatch = widget.record.nested('response')?.s('on_mismatch');
    if (!selfChecked(onMismatch)) return _finish(ExerciseOutcome.wrong);
    setState(() {
      _judging = yours;
      _wasJudged = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.record;
    final prompt = r.nested('prompt') ?? const <String, dynamic>{};
    final response = r.nested('response') ?? const <String, dynamic>{};
    final answer = r.nested('answer') ?? const <String, dynamic>{};
    final kind = response.s('kind');
    // word_meaning options and answer are in the gloss language the
    // generator chose (Arabic, or English for Arabic learners), and the
    // prompt names it. Directing and speaking them as the target language
    // asked a German voice to read Arabic.
    final answerTag = prompt.s('gloss_lang') ?? widget.args.tag;
    return DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            exerciseInstruction(context.l10n, r.s('type')),
            style: context.text.labelMedium?.copyWith(color: context.lux.ink3),
          ),
          const SizedBox(height: Space.xs),
          ..._prompt(context, prompt, r),
          const SizedBox(height: Space.sm),
          if (kind == 'multiple_choice')
            for (final (i, option) in response.strings('options').indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.xxs),
                child: OutlinedButton(
                  onPressed: _locked
                      ? null
                      : () => _checked(i == response.i('answer_index'), option),
                  child: Directed(
                    option,
                    tag: r.s('type') == 'word_meaning' ? answerTag : widget.args.tag,
                  ),
                ),
              )
          else if (kind == 'ordering')
            WordOrderTiles(
              prompt: prompt,
              answer: answer,
              tag: widget.args.tag,
              locked: _locked,
              onChecked: _checked,
            )
          else
            _typedCorrection(context, response),
          if (_judging case final yours?) ...[
            const SizedBox(height: Space.sm),
            SelfCheckPanel(
              yours: yours,
              original: answer.s('full_text') ?? answer.s('text') ?? '',
              tag: widget.args.tag,
              note: r.s('type') == 'word_order'
                  ? context.l10n.exerciseOrderMayAlsoBeRight
                  : context.l10n.exerciseSelfCheck,
              explanation: r.s('explanation_ar') == null
                  ? null
                  : (text: r.s('explanation_ar')!, tag: 'ar'),
              onContinue: () => _finish(ExerciseOutcome.notProvenWrong),
              onIWasWrong: () => _finish(ExerciseOutcome.wrong),
            ),
          ] else if (_outcome case final outcome?) ...[
            const SizedBox(height: Space.sm),
            Row(
              children: [
                // A red cross belongs to an answer the app graded, not to
                // one the learner judged themselves.
                if (outcome == ExerciseOutcome.correct || !_wasJudged) ...[
                  Icon(
                    outcome == ExerciseOutcome.correct ? Icons.check_rounded : Icons.close_rounded,
                    color: outcome == ExerciseOutcome.correct
                        ? context.lux.success
                        : context.lux.danger,
                  ),
                  const SizedBox(width: Space.xs),
                ],
                Expanded(
                  child: Directed(
                    answer.s('full_text') ?? answer.s('text') ?? '',
                    tag: r.s('type') == 'word_meaning' ? answerTag : widget.args.tag,
                  ),
                ),
                if ((answer.s('full_text') ?? answer.s('text')) case final t?)
                  SpeakButton(
                    text: t,
                    tag: r.s('type') == 'word_meaning' ? answerTag : widget.args.tag,
                  ),
              ],
            ),
            if (r.s('explanation_ar') case final e?)
              Directed(e, tag: 'ar', style: context.text.bodyMedium),
          ],
        ],
      ),
    );
  }

  List<Widget> _prompt(BuildContext context, Rec prompt, Rec r) {
    final args = widget.args;
    return [
      // The meaning makes word order an exercise at all, so it sits at the
      // top in its own direction. Missing ones are never invented.
      if (prompt.s('meaning') case final m?)
        Directed(m, tag: prompt.s('meaning_lang') ?? args.backTag, style: context.text.titleMedium),
      for (final key in ['text_with_blank', 'word', 'wrong_text', 'base_form'])
        if (prompt.s(key) case final t?)
          Directed(t, tag: args.tag, style: context.text.titleMedium),
      if (prompt.s('gloss') case final g?)
        // The generator glosses Arabic content in English and everything
        // else in Arabic; hardcoding 'ar' laid English glosses out RTL.
        Directed(
          g,
          tag: prompt.s('gloss_lang') ?? (args.contentCode == 'ar' ? 'en' : 'ar'),
          style: context.text.bodyMedium,
        ),
      if (prompt.s('intended_meaning_note') case final n?)
        // 598 of 3,560 notes are not Arabic (measured 2026-12-19), so a
        // hardcoded 'ar' laid Latin glosses out right to left. The note's
        // own script decides, and a declared language would win.
        Directed(
          n,
          tag: intendedMeaningNoteTag(
            n,
            targetTag: args.tag,
            targetWritesArabicScript: AppLocales.byTag(args.tag)?.script == 'Arab',
            // The generator ships the gloss language as `l1` on this same
            // prompt. Without it the script cannot tell an Arabic gloss
            // from Urdu, and the card would call the gloss Urdu.
            glossTag: prompt.s('l1'),
            glossWritesArabicScript: AppLocales.byTag(prompt.s('l1'))?.script == 'Arab',
            declaredTag: prompt.s('intended_meaning_note_lang'),
          ),
          style: context.text.bodyMedium,
        ),
      // The column name cannot live inside the pronoun's condition: a
      // cell whose pronoun is absent on purpose (a Korean polite
      // addressee) would lose "formal past" with it and leave an item
      // nobody could answer.
      if ([
        ?prompt.s('pronoun'),
        ?prompt.s(args.backCode == 'ar' ? 'column_label_ar' : 'column_label_en'),
      ] case final parts when parts.isNotEmpty)
        Directed(parts.join(' · '), tag: args.tag),
    ];
  }

  Widget _typedCorrection(BuildContext context, Rec response) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Directionality(
        textDirection: directionOfTag(widget.args.tag),
        child: TextField(controller: _typed, enabled: !_locked, minLines: 1, maxLines: 3),
      ),
      const SizedBox(height: Space.sm),
      FilledButton(
        onPressed: _locked
            ? null
            : () {
                if (_typed.text.trim().isEmpty) return; // empty is unanswered, not wrong
                // The shared scoring rule: punctuation and Arabic vowel
                // marks do not decide a correction, and no spelling
                // convention is folded into another.
                _checked(
                  answerMatchesAny(
                    response.strings('accepted_answers'),
                    _typed.text,
                    lang: widget.args.tag,
                  ),
                  _typed.text.trim(),
                );
              },
        child: Text(context.l10n.actionDone),
      ),
    ],
  );
}
