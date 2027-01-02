import '../../../core/database/app_database.dart';
import '../../flashcards/domain/srs_scheduler.dart';
import '../domain/content_manifest.dart';
import '../domain/content_srs.dart';
import 'content_srs_repository.dart';
import 'learning_repository.dart';

/// What one call to [LearningAttemptRepository.recordAttempt] did.
enum AttemptOutcome {
  /// Progress, and the schedule where there was one, are written now.
  recorded,

  /// The same attempt had already committed, so nothing was written
  /// again. This is a success the caller could not see the first time,
  /// not a refusal.
  alreadyRecorded,
}

/// One answer, written once, however many times the write is tried.
///
/// A graded answer is two facts that only make sense together: the
/// progress row saying what the learner did, and the schedule saying
/// when the item comes back. They used to leave the screen as two
/// unawaited futures, so a process that died between them kept
/// whichever half had landed — a score with no due date, or a due date
/// for an answer nothing recorded — and a retry had no way to tell a
/// first try from a second one, which is how one answer could move
/// the schedule twice.
///
/// Both repositories take the same connection from the same provider,
/// so the fix needs no schema: one transaction around the two writes
/// the repositories already owned, and the attempt's identity carried
/// by the review log's own primary key. The identity names the
/// attempt, never the item. Keyed on the item it would also refuse
/// next week's honest review of the same word, which is the one thing
/// a schedule exists to ask for.
///
/// An attempt with no rating writes no log row, so it carries no
/// identity either, and it does not need one: the progress write is
/// an upsert that keeps `done` over `opened` and the better score, so
/// trying it again lands on the same row with the same values.
class LearningAttemptRepository {
  LearningAttemptRepository(this._db, this._progress, this._srs);

  final AppDatabase _db;
  final LearningRepository _progress;
  final ContentSrsRepository _srs;

  /// Records [attemptId] if it has not committed yet.
  ///
  /// [rating] arrives already judged, because the doors disagree on
  /// purpose: one auto-graded answer, a comprehension check of
  /// several questions and an exercise whose mismatch nobody proved
  /// wrong are three different verdicts, and this file is where they
  /// are stored, not where they are decided. A null rating, or no
  /// [reviewRef] to schedule, records progress alone.
  ///
  /// A failure gets one immediate retry under the same identity. That
  /// covers the case no caller can distinguish — the transaction
  /// committed and the answer about it never arrived — because the
  /// retry finds its own log row and stops. A second failure is
  /// thrown rather than swallowed: pretending an answer was saved is
  /// worse than losing it loudly.
  Future<AttemptOutcome> recordAttempt({
    required String attemptId,
    required String contentCode,
    required ContentSection section,
    required String itemId,
    required String state,
    int correct = 0,
    int total = 0,
    Map<String, Object?> data = const {},
    int contentVersion = 0,
    ContentRef? reviewRef,
    ReviewRating? rating,
  }) async {
    Future<AttemptOutcome> once() => _db.transaction(() async {
      final scheduled = rating != null && reviewRef != null && reviewRef.itemId.isNotEmpty
          ? reviewRef
          : null;
      if (scheduled != null) {
        // Inside the transaction, so two tries at the same attempt
        // cannot both look, both see nothing and both write. The
        // log's primary key stands behind this check regardless.
        final committed = await (_db.select(_db.contentReviewLogs)
              ..where((l) => l.id.equals(attemptId)))
            .getSingleOrNull();
        if (committed != null) return AttemptOutcome.alreadyRecorded;
      }
      await _progress.recordWithinTransaction(
        contentCode: contentCode,
        section: section,
        itemId: itemId,
        state: state,
        correct: correct,
        total: total,
        data: data,
        contentVersion: contentVersion,
      );
      if (scheduled != null) {
        await _srs.recordReviewWithinTransaction(scheduled, rating!, attemptId: attemptId);
      }
      return AttemptOutcome.recorded;
    });

    try {
      return await once();
    } on Object {
      return once();
    }
  }
}
