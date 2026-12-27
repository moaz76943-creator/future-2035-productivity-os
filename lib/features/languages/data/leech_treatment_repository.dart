import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/ids.dart';
import '../../../core/time/clock.dart';
import '../../flashcards/domain/srs_scheduler.dart';
import '../domain/content_srs.dart';
import '../domain/leech_treatment.dart';
import 'content_srs_repository.dart';

/// What the treatment surface writes: an acknowledgement, and a log row.
///
/// It deliberately does not schedule anything. A treated item's graded answer
/// already went through the record's own body, which recorded the review
/// exactly once, so this file recording it again would give FSRS two reviews
/// for one answer and quietly inflate the learner's stability. The one
/// exception is [knowThis], where there was no answer at all and the
/// learner's own word is the rating; even that goes through
/// [ContentSrsRepository.recordReview] rather than a second copy of it.
///
/// Every action here is the learner's. Nothing suspends an item by itself,
/// nothing deletes one, and there is no delete in this file to reach for
/// later: eight lapses earns an offer, and the offer is the whole of it.
class LeechTreatmentRepository {
  LeechTreatmentRepository(this._db, this._clock, this._srs);

  final AppDatabase _db;
  final Clock _clock;
  final ContentSrsRepository _srs;

  Future<ContentState?> _state(ContentRef ref) async {
    final row = await (_db.select(_db.contentReviewStates)..where((s) => s.language.equals(ref.lang) &
            s.section.equals(ref.section) &
            s.itemId.equals(ref.itemId) &
            s.facet.equals(ref.facet)))
        .getSingleOrNull();
    return row == null ? null : ContentSrsRepository.stateOf(row);
  }

  /// A new sitting. Items treated together share it, so the log can later
  /// tell five items in one session from five separate decisions to come.
  String newSession() => newId();

  /// Records that an item was opened, and returns the row to finish.
  ///
  /// Written at the start rather than the end on purpose: a session somebody
  /// walked away from should be visible as that, not as a session that never
  /// happened, because "people open this and leave" is exactly the finding
  /// that would change the design.
  Future<String?> start(String sessionId, ContentRef ref) async {
    final state = await _state(ref);
    if (state == null) return null;
    final id = newId();
    await _db
        .into(_db.contentTreatmentLogs)
        .insert(
          ContentTreatmentLogsCompanion.insert(
            id: id,
            sessionId: sessionId,
            language: ref.lang,
            section: ref.section,
            itemId: ref.itemId,
            facet: Value(ref.facet),
            lapsesBefore: Value(state.card.lapses),
            acknowledgedAfter: Value(state.acknowledgedLapses),
            startedAt: _clock.now().toUtc(),
          ),
        );
    return id;
  }

  /// Finishes an opened item from the rating its answer earned.
  ///
  /// Success writes the acknowledgement; failure and "there was nothing to
  /// ask" write nothing to the state at all, so the item stays on the list
  /// and stays honest about why. The acknowledgement copies the lapse count
  /// as it stands now, after the review, which for a successful answer is
  /// the same number it was before — a good or hard answer adds no lapse —
  /// and that is what makes this safe to call straight after the record's
  /// own body has recorded the review.
  Future<void> finish(
    String? logId,
    ContentRef ref,
    ReviewRating? rating, {
    int? elapsedMs,
  }) async {
    final result = TreatmentResult.ofRating(rating);
    final after = treatmentSucceeded(rating) ? await _acknowledge(ref) : await _state(ref);
    await _close(logId, result, after?.acknowledgedLapses, elapsedMs: elapsedMs);
  }

  /// "Put it back on the path", without a session.
  ///
  /// The item goes back under watch with its history intact, and three new
  /// lapses bring it back to the list. Nobody has to earn this by answering
  /// anything: it is their path.
  Future<ContentState?> returnToPath(ContentRef ref) async {
    final before = await _state(ref);
    if (before == null) return null;
    final after = await _acknowledge(ref);
    await _log(ref, TreatmentResult.returned, before, after);
    return after;
  }

  /// "I know this", in the learner's own words and nobody else's.
  ///
  /// The only door to Easy in the whole language layer. The review is
  /// recorded first and the acknowledgement second, awaited in that order, so
  /// the acknowledgement copies a lapse count the review has already settled.
  Future<ContentState?> knowThis(ContentRef ref) async {
    final before = await _state(ref);
    if (before == null) return null;
    await _srs.recordReview(ref, knowThisRating());
    final after = await _acknowledge(ref);
    await _log(ref, TreatmentResult.known, before, after);
    return after;
  }

  /// Puts an item aside, or brings it back. The screen offers an immediate
  /// undo and keeps a visible list of what is suspended, because a decision
  /// somebody cannot find again is not really theirs.
  Future<void> setSuspended(ContentRef ref, bool suspended) async {
    final before = await _state(ref);
    await _srs.setSuspended(ref, suspended);
    if (before != null && suspended) {
      await _log(ref, TreatmentResult.suspended, before, before);
    }
  }

  /// Skipped in a session: logged, and nothing else happens. A skipped item
  /// stays exactly as due and exactly as unacknowledged as it was.
  Future<void> skip(String? logId, ContentRef ref, {int? elapsedMs}) async {
    final state = await _state(ref);
    await _close(logId, TreatmentResult.skipped, state?.acknowledgedLapses, elapsedMs: elapsedMs);
  }

  Future<ContentState?> _acknowledge(ContentRef ref) => _db.transaction(() async {
    final state = await _state(ref);
    if (state == null) return null;
    // One column. Stability, difficulty, the due date and the lapse count
    // itself are not this file's to touch, and an update that named them
    // would be how they eventually got touched.
    await (_db.update(_db.contentReviewStates)..where((s) => s.language.equals(ref.lang) &
            s.section.equals(ref.section) &
            s.itemId.equals(ref.itemId) &
            s.facet.equals(ref.facet))).write(
      ContentReviewStatesCompanion(leechAcknowledgedLapses: Value(state.card.lapses)),
    );
    return state.acknowledged();
  });

  Future<void> _close(String? logId, String result, int? acknowledged, {int? elapsedMs}) async {
    if (logId == null) return;
    await (_db.update(_db.contentTreatmentLogs)..where((l) => l.id.equals(logId))).write(
      ContentTreatmentLogsCompanion(
        result: Value(result),
        acknowledgedAfter: acknowledged == null ? const Value.absent() : Value(acknowledged),
        finishedAt: Value(_clock.now().toUtc()),
        elapsedMs: Value(elapsedMs),
      ),
    );
  }

  /// An action taken outside a session still leaves a row, in a sitting of
  /// its own. Returning an item by hand is evidence about the threshold too.
  Future<void> _log(
    ContentRef ref,
    String result,
    ContentState before,
    ContentState? after,
  ) async {
    final now = _clock.now().toUtc();
    await _db
        .into(_db.contentTreatmentLogs)
        .insert(
          ContentTreatmentLogsCompanion.insert(
            id: newId(),
            sessionId: newId(),
            language: ref.lang,
            section: ref.section,
            itemId: ref.itemId,
            facet: Value(ref.facet),
            result: Value(result),
            lapsesBefore: Value(before.card.lapses),
            acknowledgedAfter: Value(after?.acknowledgedLapses ?? before.acknowledgedLapses),
            startedAt: now,
            finishedAt: Value(now),
          ),
        );
  }
}
