import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../application/learn_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/exercise_grading.dart';
import '../domain/record_access.dart';
import 'exercise_card.dart';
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
      levelOf: (r) => r.nested('level')?.s('value'),
      searchText: (r) => r.s('type') ?? '',
      groupOf: (r) => exerciseInstruction(context.l10n, r.s('type')),
      tile: (c, ref, r) {
        final prompt = r.nested('prompt') ?? const <String, dynamic>{};
        final preview =
            prompt.s('text_with_blank') ??
            prompt.s('word') ??
            prompt.s('wrong_text') ??
            prompt.s('base_form') ??
            prompt.strings('tiles').join(' ');
        return MaterialTile(
          key: Key('learnExerciseRow_${r.s('exercise_id')}'),
          text: preview,
          tag: args.tag,
          caption: r.nested('level')?.s('value'),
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
List<Rec> exerciseSlice(List<Rec> records, int? seed, {int size = exerciseSessionSize}) {
  // A word-order item with no meaning gives the learner nothing to build
  // towards. It stays in the catalogue; a session does not offer it.
  final all = [
    for (final r in records)
      if (sessionReady(r)) r,
  ];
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
  return [for (var k = 0; k < size && k < all.length; k++) all[(start + k * step) % all.length]];
}

class ExerciseSession extends ConsumerStatefulWidget {
  const ExerciseSession({super.key, required this.args, this.seed});

  final SectionArgs args;
  final int? seed;

  @override
  ConsumerState<ExerciseSession> createState() => _ExerciseSessionState();
}

class _ExerciseSessionState extends ConsumerState<ExerciseSession> {
  final _answered = <String, ExerciseOutcome>{};

  @override
  Widget build(BuildContext context) {
    final records = ref.watch(
      sectionRecordsProvider((code: widget.args.contentCode, file: 'exercises')),
    );
    return DetailPage(
      title: widget.seed == null ? context.l10n.secExercises : context.l10n.learnDailyChallenge,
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
                    onAnswered: (o) => setState(() => _answered[r.s('exercise_id') ?? ''] = o),
                  ),
                if (done) ...[
                  const SizedBox(height: Space.md),
                  // Only graded answers are scored, in either number.
                  if (_answered.values.any((v) => v.isGraded))
                    Text(
                      context.l10n.learnScore(
                        _answered.values.where((v) => v == ExerciseOutcome.correct).length,
                        _answered.values.where((v) => v.isGraded).length,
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
