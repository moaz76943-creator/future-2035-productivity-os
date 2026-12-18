import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/learn_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/content_srs.dart';
import '../domain/exercise_grading.dart';
import '../domain/record_access.dart';
import 'section_common.dart';

/// Records one exercise outcome, graded or not.
///
/// [recordProgress] is the wrong door for this: it reads a total of one as
/// an auto-graded answer and sends a miss straight to Again, which is
/// exactly what a word-order mismatch must not become. Here the rating comes
/// from [ContentSrs.ratingFromExercise], whose null the repository already
/// treats as "no review at all", so the exception is exercised on every
/// answer instead of being a rule screens route around.
///
/// An ungraded item is recorded as `opened`, not `done`. That state already
/// exists and already means what we need: it does not count as finished, it
/// never downgrades an item that was finished before, and the daily path
/// does not treat it as done, so the item stays as due as it was and comes
/// back in a later session. It is not re-queued inside this one.
///
/// No neutral mismatch counter is kept. The specification allowed one
/// outside the FSRS columns, for hiding an item that mismatches often, but
/// `learning_progress.data` is replaced rather than merged, so a counter
/// there would need its own read-modify-write and would still only feed a
/// review queue nobody has built. Adding it when that queue exists is
/// cheaper than carrying a number nothing reads.
void recordExerciseOutcome(
  WidgetRef ref,
  SectionArgs args,
  ContentSection section,
  String itemId,
  ExerciseOutcome outcome, {
  Rec? srsRef,
}) {
  if (itemId.isEmpty) return;
  final (correct, total) = outcome.score;
  unawaited(
    ref
        .read(learningRepositoryProvider)
        .record(
          contentCode: args.contentCode,
          section: section,
          itemId: itemId,
          state: outcome.isGraded ? 'done' : 'opened',
          correct: correct,
          total: total,
          contentVersion: ref.read(contentManifestProvider).value?.version ?? 0,
        ),
  );
  // The sentence or verb cell behind the exercise is what comes back, when
  // anything comes back at all.
  unawaited(
    ref
        .read(contentSrsRepositoryProvider)
        .recordReview(
          ContentRef(
            args.contentCode,
            srsRef?.s('section') ?? section.id,
            srsRef?.s('item_id') ?? itemId,
            srsRef?.s('facet') ?? '',
          ),
          ContentSrs.ratingFromExercise(outcome),
        ),
  );
}
