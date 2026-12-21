import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/ids.dart';
import '../../../core/time/clock.dart';
import '../../flashcards/domain/srs_scheduler.dart';
import '../domain/content_srs.dart';
import '../domain/daily_path.dart';

/// The SRS tables, and the three facts the daily path needs from them.
///
/// The maths is not here. `ContentSrs` turns a graded answer into a rating
/// and a pile of states into a queue, and the app's own `SrsScheduler` does
/// the FSRS; this file only moves rows in and out, in one transaction per
/// answer, exactly as the flashcards repository does for a card. Time follows
/// that repository too: the scheduler sees local time, because a due date is
/// a local calendar day, and the database keeps UTC.
///
/// Only a graded answer reaches this file. Opening a dialogue or scrolling a
/// text records progress and schedules nothing, because a schedule built on
/// having been displayed would be a schedule nobody tested — which is the
/// reason the daily path showed no reviews at all before these tables.
class ContentSrsRepository {
  ContentSrsRepository(this._db, this._clock, {this.scheduler = const SrsScheduler()});

  final AppDatabase _db;
  final Clock _clock;
  final SrsScheduler scheduler;

  /// Reviews needed before a week's accuracy may change the dose. One wrong
  /// answer is not a 0% learner, and halving their new material for it
  /// would teach them that trying something hard is punished.
  static const accuracySample = 10;

  static ContentState stateOf(ContentReviewStateRow r) => ContentState(
    ContentRef(r.language, r.section, r.itemId, r.facet),
    SrsCard(
      state: cardStateFromDb(r.state),
      stability: r.stability,
      difficulty: r.difficulty,
      intervalDays: r.intervalDays,
      repetitions: r.repetitions,
      lapses: r.lapses,
      learningStep: r.learningStep,
      dueAt: r.dueAt?.toLocal(),
      lastReviewAt: r.lastReviewAt?.toLocal(),
    ),
    r.suspended,
    r.leechAcknowledgedLapses,
  );

  /// Every scheduled item of one language, live.
  ///
  /// All of them rather than only the due ones, because the daily path also
  /// needs to know what has already been introduced: new material is what
  /// has no state, and a query for due rows alone would hand the learner
  /// yesterday's words again as today's new ones.
  Stream<List<ContentState>> watchStates(String contentCode) =>
      (_db.select(_db.contentReviewStates)..where((s) => s.language.equals(contentCode)))
          .watch()
          .map((rows) => [for (final r in rows) stateOf(r)]);

  Future<ContentState?> _state(ContentRef ref) async {
    final row =
        await (_db.select(_db.contentReviewStates)
              ..where(
                (s) =>
                    s.language.equals(ref.lang) &
                    s.section.equals(ref.section) &
                    s.itemId.equals(ref.itemId) &
                    s.facet.equals(ref.facet),
              ))
            .getSingleOrNull();
    return row == null ? null : stateOf(row);
  }

  /// Applies one rating and logs it, or does nothing when there is no rating.
  ///
  /// A null rating is a real answer from `ContentSrs`: exposure without a
  /// comprehension check is not a review. Passing it through here rather
  /// than making every screen remember keeps that rule in one place.
  Future<ContentState?> recordReview(
    ContentRef ref,
    ReviewRating? rating, {
    int? elapsedMs,
    String? attemptId,
  }) async {
    if (rating == null || ref.itemId.isEmpty) return null;
    return _db.transaction(
      () => recordReviewWithinTransaction(
        ref,
        rating,
        elapsedMs: elapsedMs,
        attemptId: attemptId,
      ),
    );
  }

  /// [recordReview] without its own transaction, for a caller that
  /// already holds one and writes progress in the same breath
  /// (learning_attempt_repository.dart). [attemptId], when the caller
  /// has one, becomes the log row's own id: the primary key the table
  /// already carries is the attempt's identity, so a retry that finds
  /// its id there knows the first try committed, and no second table
  /// has to remember attempts the log already names. Callers with no
  /// identity to keep — a leech acknowledged once, say — still get a
  /// fresh id here, exactly as before.
  Future<ContentState> recordReviewWithinTransaction(
    ContentRef ref,
    ReviewRating rating, {
    int? elapsedMs,
    String? attemptId,
  }) async {
    final before = await _state(ref) ?? ContentState(ref);
    final now = _clock.now();
    final after = ContentSrs.applyReview(before, rating, now, scheduler: scheduler);
    await _db
        .into(_db.contentReviewStates)
        .insertOnConflictUpdate(
          ContentReviewStatesCompanion.insert(
            language: ref.lang,
            section: ref.section,
            itemId: ref.itemId,
            facet: Value(ref.facet),
            state: Value(cardStateToDb(after.card.state)),
            stability: Value(after.card.stability),
            difficulty: Value(after.card.difficulty),
            intervalDays: Value(after.card.intervalDays),
            repetitions: Value(after.card.repetitions),
            lapses: Value(after.card.lapses),
            learningStep: Value(after.card.learningStep),
            dueAt: Value(after.card.dueAt?.toUtc()),
            lastReviewAt: Value(after.card.lastReviewAt?.toUtc()),
            // Reviewing something the learner had put aside does not
            // quietly un-put it aside, and it acknowledges nothing either:
            // writing the default here would un-return every treated item
            // at its first ordinary review.
            suspended: Value(before.suspended),
            leechAcknowledgedLapses: Value(before.leechAcknowledgedLapses),
          ),
        );
    await _db
        .into(_db.contentReviewLogs)
        .insert(
          ContentReviewLogsCompanion.insert(
            id: attemptId ?? newId(),
            language: ref.lang,
            section: ref.section,
            itemId: ref.itemId,
            facet: Value(ref.facet),
            reviewedAt: now.toUtc(),
            rating: rating.value,
            stateBefore: cardStateToDb(before.card.state),
            intervalBefore: before.card.intervalDays,
            intervalAfter: after.card.intervalDays,
            stabilityBefore: Value(before.card.stability),
            stabilityAfter: Value(after.card.stability),
            difficultyBefore: Value(before.card.difficulty),
            difficultyAfter: Value(after.card.difficulty),
            elapsedMs: Value(elapsedMs),
          ),
        );
    return after;
  }

  /// One auto-graded answer: an exercise, a dictation.
  Future<ContentState?> recordAnswer(
    ContentRef ref, {
    required bool correct,
    int attempts = 1,
    bool hintUsed = false,
  }) => recordReview(
    ref,
    ContentSrs.ratingFromAnswer(correct: correct, attempts: attempts, hintUsed: hintUsed),
  );

  /// A text, an episode or a track item, judged by its questions.
  Future<ContentState?> recordExposure(
    ContentRef ref, {
    required int correct,
    required int total,
  }) => recordReview(
    ref,
    ContentSrs.ratingFromExposure(questionsTotal: total, questionsCorrect: correct),
  );

  Future<void> setSuspended(ContentRef ref, bool suspended) async {
    await (_db.update(_db.contentReviewStates)
          ..where(
            (s) =>
                s.language.equals(ref.lang) &
                s.section.equals(ref.section) &
                s.itemId.equals(ref.itemId) &
                s.facet.equals(ref.facet),
          ))
        .write(ContentReviewStatesCompanion(suspended: Value(suspended)));
  }

  /// What shapes today's lesson besides the states themselves.
  ///
  /// Accuracy counts a hard answer as an answer the learner got, because
  /// hard means correct after a hint or a partial comprehension check;
  /// only `again` is a miss. Days away comes from the last graded answer in
  /// this language, and new material introduced today is counted from log
  /// rows whose item was new, so reopening the app cannot grant a second
  /// dose of new words.
  Future<({double? accuracy7d, int daysAway, int introducedToday})> pacing(
    String contentCode,
  ) async {
    final now = _clock.now();
    final week = Days.addDays(Days.startOfDay(now), -6).toUtc();
    final today = Days.startOfDay(now).toUtc();
    final logs = _db.contentReviewLogs;
    final recent =
        await (_db.select(logs)
              ..where(
                (l) => l.language.equals(contentCode) & l.reviewedAt.isBiggerOrEqualValue(week),
              ))
            .get();
    // The gap is measured from the last review BEFORE today. From the
    // latest review of all, a learner back after five days stopped being
    // a comeback learner the moment they answered one item, and a replan
    // handed them the full dose the comeback rule exists to prevent.
    final latest = logs.reviewedAt.max();
    final last =
        (await (_db.selectOnly(logs)
                  ..addColumns([latest])
                  ..where(
                    logs.language.equals(contentCode) & logs.reviewedAt.isSmallerThanValue(today),
                  ))
                .getSingle())
            .read(latest)
            ?.toLocal();
    return (
      accuracy7d: recent.length < accuracySample
          ? null
          : recent.where((l) => l.rating > 1).length / recent.length,
      daysAway: last == null
          ? 0
          : DateTime.utc(now.year, now.month, now.day)
                .difference(DateTime.utc(last.year, last.month, last.day))
                .inDays
                .clamp(0, 36500),
      introducedToday: {
        for (final l in recent)
          if (l.stateBefore == 'new' && !l.reviewedAt.isBefore(today))
            '${l.section}|${l.itemId}|${l.facet}',
      }.length,
    );
  }

  // The learner's chosen level, goal and minutes, per language. A key-value
  // row rather than a table: one small choice, read with a default so an
  // older install works unchanged (DATA_SAFETY rule 6). Per language,
  // because the same person is B2 in one and A1 in another.

  static String _profileKey(String contentCode) => 'learn.path.$contentCode';

  Future<PathProfile> profile(String contentCode) async {
    final raw = await _db.readValue(_profileKey(contentCode));
    if (raw == null) return PathProfile(lang: contentCode);
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      // Anything unrecognised falls back field by field. A choice written by
      // a later version must not crash today's screen.
      final level = j['level'];
      final goal = j['goal'];
      final minutes = j['minutes'];
      return PathProfile(
        lang: contentCode,
        level: DailyPath.levels.contains(level) ? level as String : 'A1',
        goal: DailyPath.goals.containsKey(goal) ? goal as String : 'general',
        minutes: DailyPath.minuteChoices.contains(minutes) ? minutes as int : 15,
      );
    } on Object {
      return PathProfile(lang: contentCode);
    }
  }

  Future<void> saveProfile(PathProfile p) => _db.writeValue(
    _profileKey(p.lang),
    jsonEncode({'level': p.level, 'goal': p.goal, 'minutes': p.minutes}),
  );

  // The last level suggestion the learner waved away, per language. B1
  // says a suggestion is shown once and never applied quietly, and a card
  // that returns every morning after being dismissed is a placement test
  // wearing a friendlier hat. A different suggestion — another level, or
  // the other direction — is a different string, so it may still appear.

  static String _suggestionKey(String contentCode) => 'learn.path.suggestion.$contentCode';

  Future<String?> dismissedSuggestion(String contentCode) =>
      _db.readValue(_suggestionKey(contentCode));

  Future<void> dismissSuggestion(String contentCode, String suggestion) =>
      _db.writeValue(_suggestionKey(contentCode), suggestion);
}
