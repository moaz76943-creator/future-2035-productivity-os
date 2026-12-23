import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/srs_scheduler.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';
import 'package:future_os/features/languages/domain/daily_path.dart';
import 'package:future_os/features/languages/domain/leech_treatment.dart';

/// The review-load fix, ported from the Python model and shipped
/// 'recommended' by Omran's 2026-12-23 decision (see shipped_dose_test).
///
/// The parity run against the model lives with the program's harnesses,
/// because it needs the model; what belongs here is the behaviour a future
/// owner could break without noticing, above all the guards. Half of this
/// fix is worse than none of it, and a written rule would not stop anyone.
void main() {
  final now = DateTime(2026, 12, 19, 9);
  const sections = [
    'words',
    'sentences',
    'verbs',
    'conversations',
    'collocations',
    'grammar',
    'graded_texts',
    'numbers_time',
    'word_families',
    'synonyms_antonyms',
    'common_errors',
    'idioms',
    'prepositions',
  ];
  final catalog = {
    for (final s in sections)
      s: [
        for (var stage = 0; stage < 4; stage++)
          for (var i = 0; i < 90; i++) CatalogItem(s, '$s-$stage-$i', stage),
      ],
  };

  ContentState st(
    String section,
    String id, {
    int lapses = 0,
    int interval = 12,
    int dueDays = -1,
    bool suspended = false,
    CardState state = CardState.review,
    int ack = 0,
  }) => ContentState(
    ContentRef('de', section, id),
    SrsCard(
      state: state,
      stability: 12,
      difficulty: 6,
      intervalDays: interval,
      repetitions: 5,
      lapses: lapses,
      dueAt: now.add(Duration(days: dueDays)),
      lastReviewAt: now.subtract(const Duration(days: 13)),
    ),
    suspended,
    ack,
  );

  List<ContentState> stock(int n, {int interval = 12, int leechEvery = 0, bool due = true}) {
    const pool = ['words', 'sentences', 'verbs', 'grammar', 'collocations', 'graded_texts'];
    return [
      for (var i = 0; i < n; i++)
        st(
          pool[i % 6],
          'stock-$i',
          lapses: leechEvery > 0 && i % leechEvery == 0 ? 9 : i % 4,
          interval: interval,
          dueDays: due ? -(i % 20) : 1 + i % 9,
        ),
    ];
  }

  Lesson plan(
    int minutes,
    List<ContentState> states, {
    String policy = 'recommended',
    double? accuracy,
    int day = 1,
    int daysAway = 0,
  }) => DailyPath.plan(
    PathProfile(lang: 'de', minutes: minutes),
    catalog,
    states,
    now,
    day,
    accuracy7d: accuracy,
    daysAway: daysAway,
    leechPolicy: policy,
    // Pin the rest of the bundle to the same word, so 'current' here still
    // prices the old planner whole and not a half-flipped one.
    policies: PacingPolicies(reviewLoad: policy, selection: policy, verbDose: policy),
  );

  test('the ported bundle ships recommended, the unported stay current', () {
    expect(grammarRotationPolicy, 'current');
    expect(reviewLoadPolicy, 'recommended');
    expect(exposureRotationPolicy, 'current');
    expect(previousStagePolicy, 'current');
    expect(leechTreatmentPolicy, 'recommended');
    // And an explicit 'current' still has no backlog day to give anyone.
    expect(plan(10, stock(300), policy: 'current').mode, 'reviews_only');
  });

  group('the conditions are code, not a note in a report', () {
    test('exposure on its own is refused by name', () {
      // The mutation a future operator would actually make: one constant.
      expect(
        () => const PacingPolicies(
          exposure: 'recommended',
          reviewLoad: 'current',
          selection: 'current',
          verbDose: 'current',
        ).checked(leechPolicy: 'recommended'),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('exposure_without_review_load'),
          ),
        ),
      );
      // Through the planner too, before it plans anything.
      expect(
        () => DailyPath.plan(
          const PathProfile(lang: 'de'),
          catalog,
          const [],
          now,
          0,
          leechPolicy: 'recommended',
          policies: const PacingPolicies(
            exposure: 'recommended',
            reviewLoad: 'current',
            selection: 'current',
            verbDose: 'current',
          ),
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('exposure_without_review_load'),
          ),
        ),
      );
    });

    test('the load fix without the leech surface is refused by name', () {
      expect(
        () => const PacingPolicies(reviewLoad: 'recommended').checked(leechPolicy: 'current'),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('review_load_without_leech_surface'),
          ),
        ),
      );
    });

    test('a policy that is not ported refuses instead of doing nothing', () {
      for (final (policies, name) in [
        (const PacingPolicies(grammar: 'recommended'), 'grammar_rotation_not_ported'),
        (const PacingPolicies(previousStage: 'recommended'), 'previous_stage_not_ported'),
        (
          const PacingPolicies(exposure: 'recommended', reviewLoad: 'recommended'),
          'exposure_rotation_not_ported',
        ),
      ]) {
        expect(
          () => policies.checked(leechPolicy: 'recommended'),
          throwsA(isA<UnsupportedError>().having((e) => e.message, 'message', contains(name))),
        );
      }
      expect(
        () => const PacingPolicies(reviewLoad: 'sometimes').checked(leechPolicy: 'current'),
        throwsArgumentError,
      );
    });
  });

  test('thresholds follow the chosen minutes', () {
    // 60/120 were six days of debt at five minutes and one at thirty.
    expect(ReviewLoad.thresholds(300, on: true), (40, 20, 20));
    expect(ReviewLoad.thresholds(900, on: true), (120, 60, 60));
    expect(ReviewLoad.thresholds(1800, on: true), (240, 120, 120));
    expect(ReviewLoad.thresholds(300, on: false), (120, 60, 20));
    // A 30-minute learner with 130 due was stopped outright by a threshold
    // written for half their time; now the day is merely reduced.
    expect(plan(30, stock(130), policy: 'current').mode, 'reviews_only');
    expect(plan(30, stock(130)).mode, 'reduced');
  });

  test('a backlog day carries a floor, unless accuracy refuses it', () {
    final day = plan(10, stock(300, leechEvery: 2), accuracy: 0.65);
    expect(day.mode, 'backlog');
    expect(day.newItems, isNotEmpty);
    expect(day.reviews, isNotEmpty);
    expect(day.setAsideLeeches, isNotEmpty);
    // Below 55% there is no floor at all, which is where the app already
    // offers the step-down card. Exactly 55% still gets one.
    expect(plan(15, stock(300), accuracy: 0.54).mode, 'reviews_only');
    expect(plan(15, stock(300), accuracy: 0.54).newItems, isEmpty);
    expect(plan(15, stock(300), accuracy: 0.55).mode, 'backlog');
    expect(plan(5, stock(130), accuracy: 0.50).mode, 'reviews_only');
  });

  test('new material trickles before the due count reveals anything', () {
    // Nothing is due, and the stock still fills the day: this is the number
    // that passed a whole day's capacity by day 30 in the model while the
    // due count looked like an ordinary reduced day.
    final heavy = stock(400, interval: 4, due: false);
    final day = plan(10, heavy);
    expect(day.mode, 'normal');
    expect(day.loadLimited, isTrue);
    expect(day.newItems.length, lessThanOrEqualTo(ReviewLoad.trickle[10]!));
    expect(plan(10, heavy, policy: 'current').loadLimited, isFalse);
    expect(plan(10, heavy, policy: 'current').newItems.length, greaterThan(1));
  });

  test('the load line itself counts, not a hair under it', () {
    // 400 items at four days and 60 at three is exactly a 30-minute day's
    // capacity of 120. A plain floating-point loop makes it
    // 119.99999999999972 and the trickle never engages; the parity run
    // against the model caught this, so the boundary gets its own test.
    final states = [...stock(400, interval: 4, due: false), ...stock(60, interval: 3)];
    expect(ReviewLoad.expectedPerDay(states, aside: true), 120.0);
    expect(plan(30, states).loadLimited, isTrue);
  });

  test('the load reads the stock the learner will actually be shown', () {
    final states = [
      st('words', 'a', interval: 2),
      st('words', 'leech', interval: 1, lapses: 12),
      st('words', 'aside', interval: 1, suspended: true),
      const ContentState(ContentRef('de', 'words', 'fresh')),
      st('words', 'learning', interval: 0, state: CardState.learning),
      st('words', 'treated', interval: 2, lapses: 12, ack: 12),
    ];
    // Half + one learning card + half for the treated item, which is back
    // under watch and therefore back in the load.
    expect(ReviewLoad.expectedPerDay(states, aside: true), 2.0);
    expect(ReviewLoad.expectedPerDay(states, aside: false), 3.0);
  });

  test('no card is touched, and coming back still gets its gentle dose', () {
    final states = stock(300, leechEvery: 2);
    final before = [for (final s in states) (s.ref.key, s.card.intervalDays, s.card.dueAt)];
    final day = plan(10, states, accuracy: 0.65);
    expect([for (final s in states) (s.ref.key, s.card.intervalDays, s.card.dueAt)], before);
    // Deferred items keep their due date, so FSRS will read the true elapsed
    // time whenever they are finally shown.
    expect(day.dueCount, 300);
    expect(plan(15, states, daysAway: 20, accuracy: 0.65).mode, 'comeback');
  });
}
