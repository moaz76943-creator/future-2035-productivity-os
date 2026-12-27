import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/time/clock.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/srs_scheduler.dart';
import 'package:future_os/features/languages/data/content_srs_repository.dart';
import 'package:future_os/features/languages/data/learning_attempt_repository.dart';
import 'package:future_os/features/languages/data/learning_repository.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/domain/content_records.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';

/// T18 and T16: a save interrupted at each of its three moments, and
/// the wall between a lesson's schedule and the learner's own cards.
///
/// The interruptions are real SQLite aborts, not a mock that throws
/// where the test hopes the code is. A `BEFORE INSERT` trigger raising
/// `ABORT` on the table under test is what a full disk or a killed
/// process looks like from inside a transaction, so what survives it
/// here is what would survive there. What this file cannot do is kill
/// an actual process on a phone; that half of T18 stays a device test.
void main() {
  late AppDatabase db;
  late FixedClock clock;
  late LearningRepository progress;
  late LearningAttemptRepository attempts;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FixedClock(DateTime(2026, 12, 21, 10));
    progress = LearningRepository(db, clock);
    attempts = LearningAttemptRepository(db, progress, ContentSrsRepository(db, clock));
  });
  tearDown(() => db.close());

  const cell = ContentRef('de', 'verbs', 'V0005', 'present|2sg');

  Future<AttemptOutcome> answer(
    String attemptId, {
    bool correct = true,
    ReviewRating? rating,
    bool graded = true,
  }) => attempts.recordAttempt(
    attemptId: attemptId,
    contentCode: 'de',
    section: ContentSection.verbs,
    itemId: 'V0005',
    state: graded ? 'done' : 'opened',
    correct: graded && correct ? 1 : 0,
    total: graded ? 1 : 0,
    reviewRef: graded ? cell : null,
    rating: graded ? rating ?? ContentSrs.ratingFromAnswer(correct: correct) : null,
  );

  Future<void> abortInsertsInto(String table) => db.customStatement(
    'CREATE TRIGGER simulated_crash BEFORE INSERT ON "$table" '
    "BEGIN SELECT RAISE(ABORT, 'simulated crash'); END",
  );

  Future<void> counts({required int progressRows, required int states, required int logs}) async {
    expect(await db.select(db.learningProgress).get(), hasLength(progressRows));
    expect(await db.select(db.contentReviewStates).get(), hasLength(states));
    expect(await db.select(db.contentReviewLogs).get(), hasLength(logs));
  }

  test('T18: a crash before the first write leaves nothing, and the retry lands whole', () async {
    await abortInsertsInto(db.learningProgress.actualTableName);
    await expectLater(answer('attempt-1'), throwsA(anything));
    await counts(progressRows: 0, states: 0, logs: 0);

    await db.customStatement('DROP TRIGGER simulated_crash');
    expect(await answer('attempt-1'), AttemptOutcome.recorded);
    await counts(progressRows: 1, states: 1, logs: 1);
  });

  test('T18: a crash between progress and schedule keeps neither half', () async {
    // The old shape failed exactly here: progress had already left as
    // its own unawaited future, so the score stayed and the due date
    // never arrived.
    await abortInsertsInto(db.contentReviewStates.actualTableName);
    await expectLater(answer('attempt-1'), throwsA(anything));
    await counts(progressRows: 0, states: 0, logs: 0);

    await db.customStatement('DROP TRIGGER simulated_crash');
    expect(await answer('attempt-1'), AttemptOutcome.recorded);
    await counts(progressRows: 1, states: 1, logs: 1);
  });

  test('T18: a crash on the log itself also rolls the schedule back', () async {
    await abortInsertsInto(db.contentReviewLogs.actualTableName);
    await expectLater(answer('attempt-1'), throwsA(anything));
    await counts(progressRows: 0, states: 0, logs: 0);
  });

  test('T18: committed but never seen — the retry changes nothing at all', () async {
    expect(await answer('attempt-1'), AttemptOutcome.recorded);
    final state = (await db.select(db.contentReviewStates).get()).single;
    final log = (await db.select(db.contentReviewLogs).get()).single;
    expect(log.id, 'attempt-1', reason: 'the log row carries the attempt identity');

    // The caller never saw that result and tries again, even carrying
    // the opposite verdict. The identity decides, not the payload.
    expect(await answer('attempt-1', correct: false), AttemptOutcome.alreadyRecorded);
    await counts(progressRows: 1, states: 1, logs: 1);
    final after = (await db.select(db.contentReviewStates).get()).single;
    expect(after.repetitions, state.repetitions);
    expect(after.lapses, state.lapses);
    expect(after.dueAt, state.dueAt);
    expect(after.stability, state.stability);
    expect((await db.select(db.learningProgress).get()).single.correct, 1);
  });

  test('T18: two tries at one attempt at once still write one review', () async {
    final outcomes = await Future.wait([answer('attempt-1'), answer('attempt-1')]);
    expect(outcomes.toSet(), {AttemptOutcome.recorded, AttemptOutcome.alreadyRecorded});
    await counts(progressRows: 1, states: 1, logs: 1);
  });

  test('T18: a later honest review is a new attempt, never refused as a retry', () async {
    await answer('attempt-1');
    clock.advance(const Duration(minutes: 10));
    expect(await answer('attempt-2'), AttemptOutcome.recorded);
    await counts(progressRows: 1, states: 1, logs: 2);
    // The schedule really moved the second time: a first good answer
    // reaches the second learning step, the next one graduates.
    expect((await db.select(db.contentReviewStates).get()).single.intervalDays, 4);
  });

  test('an ungraded attempt records progress alone, however often it is tried', () async {
    expect(await answer('attempt-1', graded: false), AttemptOutcome.recorded);
    expect(await answer('attempt-1', graded: false), AttemptOutcome.recorded);
    await counts(progressRows: 1, states: 0, logs: 0);
    expect((await db.select(db.learningProgress).get()).single.state, 'opened');
  });

  test('T16: a lesson answer and a personal card never move each other', () async {
    final deckId = await progress.deckFor(
      contentCode: 'de',
      section: ContentSection.verbs,
      backCode: 'ar',
      name: 'Deutsch',
      frontTag: 'de',
      backTag: 'ar',
      color: 1,
    );
    final card = await progress.addToStudy(
      deckId: deckId,
      key: contentKey(contentCode: 'de', sectionId: 'verbs', itemId: 'V0005', backCode: 'ar'),
      front: 'akzeptieren',
      back: 'يقبل',
      contentVersion: 3,
    );

    // The lesson grades the cell. The card the learner made from the
    // same verb is not the lesson's to schedule.
    await answer('attempt-1', correct: false);
    var row = (await db.select(db.flashcards).get()).single;
    expect(row.state, 'new');
    expect(row.repetitions, 0);
    expect(row.lapses, 0);
    expect(row.dueAt, isNull);
    expect(row.front, 'akzeptieren');
    expect(await db.select(db.cardReviews).get(), isEmpty);

    // And the other way round: reviewing the card leaves the lesson's
    // state and log exactly as the lesson left them.
    final lessonState = (await db.select(db.contentReviewStates).get()).single;
    await FlashcardsRepository(db, clock).recordReview(card.cardId, ReviewRating.good);
    row = (await db.select(db.flashcards).get()).single;
    expect(row.state, isNot('new'));
    expect(await db.select(db.cardReviews).get(), hasLength(1));
    final after = (await db.select(db.contentReviewStates).get()).single;
    expect(after.dueAt, lessonState.dueAt);
    expect(after.lapses, lessonState.lapses);
    expect(after.repetitions, lessonState.repetitions);
    expect(await db.select(db.contentReviewLogs).get(), hasLength(1));
  });
}
