import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/time/clock.dart';
import 'package:future_os/features/flashcards/domain/srs_scheduler.dart';
import 'package:future_os/features/languages/data/content_srs_repository.dart';
import 'package:future_os/features/languages/data/leech_treatment_repository.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';
import 'package:future_os/features/languages/domain/daily_path.dart';
import 'package:future_os/features/languages/domain/leech_treatment.dart';

/// The acceptance tests PACING_STARVED_SECTIONS.md asked the merge owner for.
///
/// The domain halves also run on a bare Dart SDK in the program's acceptance
/// harness, because this machine has no Flutter. What only this file can
/// prove is the writing: that an acknowledgement survives an ordinary review,
/// that a session spends none of today's new material, and that the log keeps
/// a session somebody walked away from.
void main() {
  late AppDatabase db;
  late FixedClock clock;
  late ContentSrsRepository srs;
  late LeechTreatmentRepository treatment;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FixedClock(DateTime(2026, 12, 19, 9));
    srs = ContentSrsRepository(db, clock);
    treatment = LeechTreatmentRepository(db, clock, srs);
  });
  tearDown(() => db.close());

  Future<void> seed(String section, String id, {int lapses = 12, int dueDays = -1}) =>
      db
          .into(db.contentReviewStates)
          .insert(
            ContentReviewStatesCompanion.insert(
              language: 'de',
              section: section,
              itemId: id,
              state: const Value('review'),
              stability: const Value(12.5),
              difficulty: const Value(7.2),
              intervalDays: const Value(12),
              repetitions: const Value(14),
              lapses: Value(lapses),
              dueAt: Value(clock.now().add(Duration(days: dueDays)).toUtc()),
              lastReviewAt: Value(clock.now().subtract(const Duration(days: 13)).toUtc()),
            ),
          );

  Future<ContentState> state(String id) async =>
      (await srs.watchStates('de').first).firstWhere((s) => s.ref.itemId == id);

  const verb = ContentRef('de', 'verbs', 'V0005');

  test('the shipped policy sets leeches aside with their surface', () {
    expect(leechTreatmentPolicy, 'recommended');
    expect(leechSurfaceOn(), isTrue);
    expect(() => leechSurfaceOn('sometimes'), throwsArgumentError);
  });

  test('a leech not due today is listed, and the path card is narrower', () async {
    await seed('verbs', 'V0005');
    await seed('words', 'W1', lapses: 9, dueDays: 6);
    final states = await srs.watchStates('de').first;
    expect(leechList(states).map((s) => s.ref.itemId), containsAll(['V0005', 'W1']));
    expect(dueLeeches(states, clock.now(), policy: 'recommended'), hasLength(1));
    // The shipped default is that same surface; 'current' holds nothing back.
    expect(dueLeeches(states, clock.now()), hasLength(1));
    expect(dueLeeches(states, clock.now(), policy: 'current'), isEmpty);
  });

  test('returning an item writes the acknowledgement and nothing else', () async {
    await seed('verbs', 'V0005');
    final after = await treatment.returnToPath(verb);
    expect(after!.acknowledgedLapses, 12);
    expect(after.isLeech, isFalse);
    final row = await db.select(db.contentReviewStates).getSingle();
    expect(row.lapses, 12); // history is not the price of a working button
    expect(row.stability, 12.5);
    expect(row.difficulty, 7.2);
    expect(row.repetitions, 14);
    final log = await db.select(db.contentTreatmentLogs).getSingle();
    expect(log.result, TreatmentResult.returned);
    expect(log.lapsesBefore, 12);
    expect(log.acknowledgedAfter, 12);
  });

  test('an ordinary review does not un-return a treated item', () async {
    await seed('verbs', 'V0005');
    await treatment.returnToPath(verb);
    await srs.recordAnswer(verb, correct: true);
    final s = await state('V0005');
    expect(s.acknowledgedLapses, 12);
    expect(s.isLeech, isFalse);
  });

  test('three new lapses set it aside again, not the old twelve', () async {
    await seed('verbs', 'V0005');
    await treatment.returnToPath(verb);
    // A lapse is an Again from the review state, so each one is a whole cycle
    // of losing the item and graduating it again.
    for (var i = 0; i < 2; i++) {
      clock.advance(const Duration(days: 15));
      await srs.recordAnswer(verb, correct: false);
      clock.advance(const Duration(minutes: 10));
      await srs.recordAnswer(verb, correct: true);
    }
    expect((await state('V0005')).isLeech, isFalse);
    clock.advance(const Duration(days: 15));
    await srs.recordAnswer(verb, correct: false);
    clock.advance(const Duration(minutes: 10));
    await srs.recordAnswer(verb, correct: true);
    final s = await state('V0005');
    expect(s.card.lapses, 15);
    expect(s.isLeech, isTrue);
  });

  test('a session spends none of today\'s new material', () async {
    for (var i = 0; i < 5; i++) {
      await seed('words', 'W$i', lapses: 8 + i);
    }
    final session = treatment.newSession();
    for (var i = 0; i < 5; i++) {
      final ref = ContentRef('de', 'words', 'W$i');
      final logId = await treatment.start(session, ref);
      // The record's own body records the graded answer, once.
      await srs.recordAnswer(ref, correct: true);
      await treatment.finish(logId, ref, ReviewRating.good, elapsedMs: 42000);
    }
    // Today's dose counts log rows whose item was new, and none of these was.
    expect((await srs.pacing('de')).introducedToday, 0);
    final logs = await db.select(db.contentTreatmentLogs).get();
    expect(logs, hasLength(5));
    expect(logs.map((l) => l.sessionId).toSet(), {session});
    expect(logs.every((l) => l.result == TreatmentResult.succeeded && l.elapsedMs == 42000),
        isTrue);
    expect(leechList(await srs.watchStates('de').first), isEmpty);
  });

  test('failure, no check and walking away are three different facts', () async {
    await seed('verbs', 'V0005');
    await seed('words', 'W1', lapses: 9);
    await seed('words', 'W2', lapses: 9);
    final session = treatment.newSession();
    await treatment.finish(await treatment.start(session, verb), verb, ReviewRating.again);
    await treatment.finish(
      await treatment.start(session, const ContentRef('de', 'words', 'W1')),
      const ContentRef('de', 'words', 'W1'),
      null,
    );
    await treatment.start(session, const ContentRef('de', 'words', 'W2'));
    expect((await state('V0005')).acknowledgedLapses, 0);
    expect((await state('W1')).acknowledgedLapses, 0);
    final logs = await db.select(db.contentTreatmentLogs).get();
    expect(logs.map((l) => l.result),
        containsAll([TreatmentResult.failed, TreatmentResult.noCheck, TreatmentResult.started]));
    expect(logs.firstWhere((l) => l.result == TreatmentResult.started).finishedAt, isNull);
  });

  test('suspension hides an item from both, and undo returns it to both', () async {
    await seed('verbs', 'V0005');
    await treatment.setSuspended(verb, true);
    var states = await srs.watchStates('de').first;
    expect(leechList(states), isEmpty);
    expect(suspendedLeeches(states), hasLength(1));
    expect(ContentSrs.dueQueue(states, clock.now()), isEmpty);
    await treatment.setSuspended(verb, false);
    states = await srs.watchStates('de').first;
    expect(leechList(states), hasLength(1));
    expect(dueLeeches(states, clock.now(), policy: 'recommended'), hasLength(1));
  });

  test('"I know this" is the only Easy, and it still goes back under watch', () async {
    await seed('verbs', 'V0005');
    expect(ContentSrs.ratingFromAnswer(correct: true), ReviewRating.good);
    await treatment.knowThis(verb);
    expect((await db.select(db.contentReviewLogs).getSingle()).rating, 4);
    final s = await state('V0005');
    expect(s.acknowledgedLapses, 12);
    expect(s.card.lapses, 12);
  });

  test('a session is five items, or the chosen minutes, whichever runs out', () async {
    for (var i = 0; i < 20; i++) {
      await seed('words', 'W$i', lapses: 8 + i, dueDays: 3);
    }
    final states = await srs.watchStates('de').first;
    expect(
      planTreatment(states, minutes: 15, newCostOf: (s) => DailyPath.costOf(s).$1).items,
      hasLength(5),
    );
    await seed('graded_texts', 'T1', lapses: 40);
    await seed('graded_texts', 'T2', lapses: 39);
    final short = planTreatment(
      await srs.watchStates('de').first,
      minutes: 5,
      newCostOf: (s) => DailyPath.costOf(s).$1,
    );
    expect(short.items, hasLength(1)); // a text is the whole five minutes
  });
}
