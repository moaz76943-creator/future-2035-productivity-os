import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/time/clock.dart';
import 'package:future_os/features/flashcards/domain/srs_scheduler.dart';
import 'package:future_os/features/languages/data/content_srs_repository.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';
import 'package:future_os/features/languages/domain/daily_path.dart';

/// A graded answer becomes a due date, and the daily path sees it.
///
/// The numbers are the app's own FSRS, not a second implementation: a first
/// good answer goes to the second learning step, and the answer after that
/// graduates at four days, which is what `srs_scheduler_test.dart` already
/// pins for a card.
void main() {
  late AppDatabase db;
  late FixedClock clock;
  late ContentSrsRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FixedClock(DateTime(2026, 12, 18, 10));
    repo = ContentSrsRepository(db, clock);
  });
  tearDown(() => db.close());

  const sentence = ContentRef('de', 'sentences', 'S0014');
  const cell = ContentRef('de', 'verbs', 'V0005', 'imperative|1pl');

  test('an exercise answer schedules its sentence and logs itself', () async {
    final after = await repo.recordAnswer(sentence, correct: true);
    expect(after!.card.state, CardState.learning);
    expect(after.card.dueAt, DateTime(2026, 12, 18, 10, 10));
    clock.advance(const Duration(minutes: 10));
    final graduated = await repo.recordAnswer(sentence, correct: true);
    expect(graduated!.card.state, CardState.review);
    expect(graduated.card.intervalDays, 4);
    expect(graduated.card.dueAt, DateTime(2026, 12, 22));

    final logs = await db.select(db.contentReviewLogs).get();
    expect(logs, hasLength(2));
    expect(logs.first.stateBefore, 'new');
    expect(logs.first.rating, 3);
    expect(await db.select(db.contentReviewStates).get(), hasLength(1));
  });

  test('a verb cell is its own item, apart from the verb', () async {
    await repo.recordAnswer(cell, correct: false);
    await repo.recordAnswer(const ContentRef('de', 'verbs', 'V0005'), correct: true);
    final states = await repo.watchStates('de').first;
    expect(states, hasLength(2));
    expect(states.firstWhere((s) => s.ref.facet.isNotEmpty).card.learningStep, 0);
  });

  test('exposure without questions schedules nothing at all', () async {
    expect(
      await repo.recordExposure(
        const ContentRef('de', 'conversations', 'D0001'),
        correct: 0,
        total: 0,
      ),
      isNull,
    );
    expect(await db.select(db.contentReviewStates).get(), isEmpty);
    expect(await db.select(db.contentReviewLogs).get(), isEmpty);
  });

  test('a partial comprehension check is hard, not a miss', () async {
    await repo.recordExposure(const ContentRef('de', 'stories', 'ST-DE-A1-01#1'),
        correct: 3, total: 4);
    expect((await db.select(db.contentReviewLogs).getSingle()).rating, 2);
  });

  test('the daily path carries the review and does not re-offer it as new', () async {
    await repo.recordAnswer(sentence, correct: true);
    clock.advance(const Duration(minutes: 10));
    await repo.recordAnswer(sentence, correct: true);
    clock.advance(const Duration(days: 4));

    final catalog = {
      'words': [for (var i = 0; i < 40; i++) CatalogItem('words', 'W$i', 0)],
      'sentences': [
        const CatalogItem('sentences', 'S0014', 0),
        for (var i = 0; i < 40; i++) CatalogItem('sentences', 'S$i', 0),
      ],
      'stories': const <CatalogItem>[],
    };
    final pacing = await repo.pacing('de');
    final lesson = DailyPath.plan(
      const PathProfile(lang: 'de'),
      catalog,
      await repo.watchStates('de').first,
      clock.now(),
      0,
      accuracy7d: pacing.accuracy7d,
      daysAway: pacing.daysAway,
      introducedToday: pacing.introducedToday,
    );
    expect(lesson.reviews, [sentence]);
    expect(lesson.newItems, isNot(contains(sentence)));
    // Four days away is a comeback dose, and two answers are not a week's
    // accuracy anybody should act on.
    expect(pacing.daysAway, 4);
    expect(pacing.accuracy7d, isNull);
    expect(pacing.introducedToday, 0);
  });

  test('a story review is timed rather than crashing the plan', () async {
    const episode = ContentRef('de', 'stories', 'ST-DE-A1-01#1');
    await repo.recordExposure(episode, correct: 4, total: 4);
    clock.advance(const Duration(minutes: 10));
    await repo.recordExposure(episode, correct: 4, total: 4);
    clock.advance(const Duration(days: 4));
    final lesson = DailyPath.plan(
      const PathProfile(lang: 'de', minutes: 30),
      const {},
      await repo.watchStates('de').first,
      clock.now(),
      0,
    );
    expect(lesson.reviews, [episode]);
    expect(lesson.seconds, 90);
  });

  test("today's new dose survives a restart", () async {
    for (var i = 0; i < 5; i++) {
      await repo.recordAnswer(ContentRef('de', 'words', 'W$i'), correct: i.isEven);
    }
    // Answering one of them again is not introducing a sixth.
    await repo.recordAnswer(const ContentRef('de', 'words', 'W0'), correct: true);
    expect((await repo.pacing('de')).introducedToday, 5);
  });

  test('accuracy waits for a sample worth acting on', () async {
    for (var i = 0; i < 12; i++) {
      await repo.recordAnswer(ContentRef('de', 'words', 'W$i'), correct: i < 9);
    }
    expect((await repo.pacing('de')).accuracy7d, closeTo(0.75, 0.001));
  });

  test('another language has its own queue and its own choice', () async {
    await repo.recordAnswer(sentence, correct: true);
    expect(await repo.watchStates('ja').first, isEmpty);
    await repo.saveProfile(const PathProfile(lang: 'de', level: 'B2', goal: 'work', minutes: 30));
    final de = await repo.profile('de');
    expect((de.level, de.goal, de.minutes), ('B2', 'work', 30));
    expect((await repo.profile('ja')).level, 'A1');
  });

  test('a choice from a later version falls back field by field', () async {
    await db.writeValue('learn.path.de', '{"level":"C2","goal":"moon","minutes":45}');
    final p = await repo.profile('de');
    expect((p.level, p.goal, p.minutes), ('A1', 'general', 15));
    await db.writeValue('learn.path.de', 'not json at all');
    expect((await repo.profile('de')).level, 'A1');
  });

  test('suspending a leech keeps its history', () async {
    await repo.recordAnswer(sentence, correct: false);
    await repo.setSuspended(sentence, true);
    final state = (await repo.watchStates('de').first).single;
    expect(state.suspended, isTrue);
    expect(ContentSrs.dueQueue([state], clock.now().add(const Duration(days: 30))), isEmpty);
    expect(await db.select(db.contentReviewLogs).get(), hasLength(1));
  });
}
