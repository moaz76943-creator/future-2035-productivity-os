import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../application/learn_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/record_access.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// Exercises built from the content itself (B4), five kinds.
///
/// No string here is invented by the app: prompts, options and answers come
/// from the generated records, whose generator copies reviewed source
/// records and only adds the blank and the shuffle. Instructions come from
/// the interface language, which is why the records carry a key and not a
/// sentence. A session is a fixed slice, so finishing one is a real thing
/// rather than an endless feed.
const exerciseSessionSize = 12;

String exerciseInstruction(AppLocalizations l10n, String? type) => switch (type) {
  'word_meaning' => l10n.exerciseWordMeaning,
  'fill_blank' => l10n.exerciseFillBlank,
  'verb_form' => l10n.exerciseVerbForm,
  'word_order' => l10n.exerciseWordOrder,
  'error_correction' => l10n.exerciseErrorCorrection,
  _ => l10n.secExercises,
};

class ExercisesScreen extends ConsumerWidget {
  const ExercisesScreen({super.key, required this.contentCode, required this.backTag, this.seed});

  final String contentCode;
  final String backTag;

  /// Set by the daily challenge, which is the same session with a date.
  final int? seed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.exercises,
      title: seed == null ? context.l10n.secExercises : context.l10n.learnDailyChallenge,
      levelOf: (r) => r.map('level')?.s('value'),
      searchText: (r) => r.s('type') ?? '',
      groupOf: (r) => exerciseInstruction(context.l10n, r.s('type')),
      tile: (c, ref, r) {
        final prompt = r.map('prompt') ?? const <String, dynamic>{};
        final preview = prompt.s('text_with_blank') ??
            prompt.s('word') ??
            prompt.s('wrong_text') ??
            prompt.s('base_form') ??
            prompt.strings('tiles').join(' ');
        return MaterialTile(
          key: Key('learnExerciseRow_${r.s('exercise_id')}'),
          text: preview,
          tag: args.tag,
          caption: r.map('level')?.s('value'),
          trailing: const [Icon(Icons.chevron_right_rounded)],
          onTap: () => openDetail(
            c,
            DetailPage(
              title: exerciseInstruction(c.l10n, r.s('type')),
              children: [ExerciseCard(args: args, record: r, onAnswered: (_) {})],
            ),
          ),
        );
      },
      header: _SessionStarter(args: args, seed: seed),
    );
  }
}

/// The list above is a catalogue by kind; the session is what you do.
class _SessionStarter extends ConsumerWidget {
  const _SessionStarter({required this.args, this.seed});

  final SectionArgs args;
  final int? seed;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (seed != null) Text(context.l10n.learnChallengeIntro),
      const SizedBox(height: Space.sm),
      FilledButton(
        key: const Key('learnExerciseStart'),
        onPressed: () => openDetail(context, ExerciseSession(args: args, seed: seed)),
        child: Text(context.l10n.actionStart),
      ),
    ],
  );
}

/// A deterministic slice: the same seed gives the same session, so a daily
/// challenge cannot be reshuffled by restarting the app.
List<Rec> exerciseSlice(List<Rec> all, int? seed, {int size = exerciseSessionSize}) {
  if (all.isEmpty || size <= 0) return const [];
  final s = seed ?? 0;
  // Mix kinds by walking the records with a step coprime to the length,
  // rather than taking the first twelve, which are all one kind. Coprime
  // is not decoration: 194 records with step 97 reach two indexes and then
  // cycle forever, because seen can never grow to the length. The walk is
  // also bounded by construction, so no length can hang the screen.
  var step = all.length > 97 ? 97 : 7;
  while (step.gcd(all.length) != 1) {
    step++;
  }
  final start = s.abs() % all.length;
  return [
    for (var k = 0; k < size && k < all.length; k++) all[(start + k * step) % all.length],
  ];
}

class ExerciseSession extends ConsumerStatefulWidget {
  const ExerciseSession({super.key, required this.args, this.seed});

  final SectionArgs args;
  final int? seed;

  @override
  ConsumerState<ExerciseSession> createState() => _ExerciseSessionState();
}

class _ExerciseSessionState extends ConsumerState<ExerciseSession> {
  final _answered = <String, bool>{};

  @override
  Widget build(BuildContext context) {
    final records = ref.watch(
      sectionRecordsProvider((code: widget.args.contentCode, file: 'exercises')),
    );
    return DetailPage(
      title: widget.seed == null
          ? context.l10n.secExercises
          : context.l10n.learnDailyChallenge,
      children: [
        records.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Text(context.l10n.packNotDownloaded),
          data: (all) {
            final slice = exerciseSlice(all, widget.seed);
            final done = _answered.length == slice.length && slice.isNotEmpty;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.l10n.learnProgressCount(_answered.length, slice.length)),
                const SizedBox(height: Space.md),
                for (final r in slice)
                  ExerciseCard(
                    key: Key('learnExercise_${r.s('exercise_id')}'),
                    args: widget.args,
                    record: r,
                    onAnswered: (ok) => setState(() => _answered[r.s('exercise_id') ?? ''] = ok),
                  ),
                if (done) ...[
                  const SizedBox(height: Space.md),
                  Text(
                    context.l10n.learnScore(
                      _answered.values.where((v) => v).length,
                      slice.length,
                    ),
                    style: context.text.titleMedium,
                  ),
                  if (widget.seed != null) Text(context.l10n.learnChallengeDone),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class ExerciseCard extends ConsumerStatefulWidget {
  const ExerciseCard({super.key, required this.args, required this.record, required this.onAnswered});

  final SectionArgs args;
  final Rec record;
  final void Function(bool) onAnswered;

  @override
  ConsumerState<ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends ConsumerState<ExerciseCard> {
  bool? _ok;
  final _tiles = <String>[];
  final _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _answer(bool ok) {
    if (_ok != null) return;
    setState(() => _ok = ok);
    widget.onAnswered(ok);
    recordProgress(
      ref,
      widget.args,
      ContentSection.exercises,
      widget.record.s('exercise_id') ?? '',
      correct: ok ? 1 : 0,
      total: 1,
      // The sentence or verb cell behind the exercise is what comes back.
      srsRef: widget.record.map('srs_ref'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.record;
    final prompt = r.map('prompt') ?? const <String, dynamic>{};
    final response = r.map('response') ?? const <String, dynamic>{};
    final answer = r.map('answer') ?? const <String, dynamic>{};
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
                  onPressed: _ok == null
                      ? () => _answer(i == response.i('answer_index'))
                      : null,
                  child: Directed(option, tag: r.s('type') == 'word_meaning' ? answerTag : widget.args.tag),
                ),
              )
          else if (kind == 'ordering')
            _ordering(context, prompt, answer)
          else
            _typedCorrection(context, response),
          if (_ok != null) ...[
            const SizedBox(height: Space.sm),
            Row(
              children: [
                Icon(
                  _ok! ? Icons.check_rounded : Icons.close_rounded,
                  color: _ok! ? context.lux.success : context.lux.danger,
                ),
                const SizedBox(width: Space.xs),
                Expanded(
                  child: Directed(
                    answer.s('full_text') ?? answer.s('text') ?? '',
                    tag: r.s('type') == 'word_meaning' ? answerTag : widget.args.tag,
                  ),
                ),
                if ((answer.s('full_text') ?? answer.s('text')) case final t?)
                  SpeakButton(text: t, tag: r.s('type') == 'word_meaning' ? answerTag : widget.args.tag),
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
      for (final key in ['text_with_blank', 'word', 'wrong_text', 'base_form'])
        if (prompt.s(key) case final t?) Directed(t, tag: args.tag, style: context.text.titleMedium),
      if (prompt.s('gloss') case final g?)
        // The generator glosses Arabic content in English and everything
        // else in Arabic; hardcoding 'ar' laid English glosses out RTL.
        Directed(
          g,
          tag: prompt.s('gloss_lang') ?? (args.contentCode == 'ar' ? 'en' : 'ar'),
          style: context.text.bodyMedium,
        ),
      if (prompt.s('intended_meaning_note') case final n?)
        Directed(n, tag: 'ar', style: context.text.bodyMedium),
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

  Widget _ordering(BuildContext context, Rec prompt, Rec answer) {
    final pool = [...prompt.strings('tiles')];
    for (final t in _tiles) {
      pool.remove(t);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Directionality(
          textDirection: directionOfTag(widget.args.tag),
          child: Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            children: [
              for (final t in _tiles)
                InputChip(
                  label: Text(t),
                  onDeleted: _ok == null ? () => setState(() => _tiles.remove(t)) : null,
                ),
            ],
          ),
        ),
        const SizedBox(height: Space.sm),
        Directionality(
          textDirection: directionOfTag(widget.args.tag),
          child: Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            children: [
              for (final t in pool)
                ActionChip(
                  label: Text(t),
                  onPressed: _ok == null ? () => setState(() => _tiles.add(t)) : null,
                ),
            ],
          ),
        ),
        const SizedBox(height: Space.sm),
        FilledButton(
          onPressed: _ok == null && pool.isEmpty
              ? () => _answer(_tiles.join(' ') == answer.strings('tiles').join(' '))
              : null,
          child: Text(context.l10n.actionDone),
        ),
      ],
    );
  }

  Widget _typedCorrection(BuildContext context, Rec response) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Directionality(
        textDirection: directionOfTag(widget.args.tag),
        child: TextField(controller: _typed, enabled: _ok == null, minLines: 1, maxLines: 3),
      ),
      const SizedBox(height: Space.sm),
      FilledButton(
        onPressed: _ok == null
            ? () {
                if (_typed.text.trim().isEmpty) return; // empty is unanswered, not wrong
                String norm(String s) =>
                    s.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
                _answer(
                  response.strings('accepted_answers').map(norm).contains(norm(_typed.text)),
                );
              }
            : null,
        child: Text(context.l10n.actionDone),
      ),
    ],
  );
}
