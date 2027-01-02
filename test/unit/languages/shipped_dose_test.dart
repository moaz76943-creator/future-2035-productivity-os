import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/srs_scheduler.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';
import 'package:future_os/features/languages/domain/daily_path.dart';
import 'package:future_os/features/languages/domain/leech_treatment.dart';

/// The shipped dose, as Omran decided it on 2026-12-23.
///
/// The sibling files price each policy by passing it explicitly; this one
/// passes nothing. Every plan below is the planner exactly as the app calls
/// it, so reverting any one of the four shipped constants — the negative
/// mutation a future operator would actually make — breaks this file, not
/// just a string comparison. No number here is new: the caps, floors and
/// session bounds asserted are the measured model's, read back through the
/// shipped defaults.
void main() {
  final now = DateTime(2026, 12, 23, 9);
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
  }) => ContentState(
    ContentRef('de', section, id),
    SrsCard(
      state: CardState.review,
      stability: 12,
      difficulty: 6,
      intervalDays: interval,
      repetitions: 5,
      lapses: lapses,
      dueAt: now.add(Duration(days: dueDays)),
      lastReviewAt: now.subtract(const Duration(days: 13)),
    ),
  );

  List<ContentState> stock(int n, {int leechEvery = 0}) {
    const pool = ['words', 'sentences', 'verbs', 'grammar', 'collocations', 'graded_texts'];
    return [
      for (var i = 0; i < n; i++)
        st(
          pool[i % 6],
          'stock-$i',
          lapses: leechEvery > 0 && i % leechEvery == 0 ? 9 : i % 4,
          dueDays: -(i % 20),
        ),
    ];
  }

  /// The app's own call: no policy argument anywhere.
  Lesson shipped(
    int minutes,
    List<ContentState> states, {
    double? accuracy,
    int day = 1,
  }) => DailyPath.plan(
    PathProfile(lang: 'de', minutes: minutes),
    catalog,
    states,
    now,
    day,
    accuracy7d: accuracy,
  );

  int verbs(Lesson l) => l.newItems.where((r) => r.section == 'verbs').length;

  test('the four ported constants ship recommended, the rest stay current', () {
    expect(reviewLoadPolicy, 'recommended');
    expect(selectionParityPolicy, 'recommended');
    expect(verbDosePolicy, 'recommended');
    expect(leechTreatmentPolicy, 'recommended');
    expect(leechSurfaceOn(), isTrue);
    // Grammar, exposure and the previous stage are measured, named, and not
    // ported; shipping the bundle does not claim them.
    expect(grammarRotationPolicy, 'current');
    expect(exposureRotationPolicy, 'current');
    expect(previousStagePolicy, 'current');
    // The defaults are the bundle, and the bundle passes its own guards.
    const policies = PacingPolicies();
    expect(policies.reviewLoadOn, isTrue);
    expect(policies.selectionOn, isTrue);
    expect(policies.verbDoseOn, isTrue);
    policies.checked(leechPolicy: leechTreatmentPolicy);
  });

  test('a treatment session is bounded by items and by chosen minutes', () {
    final leeches = [for (var i = 0; i < 20; i++) st('words', 'leech-$i', lapses: 8 + i)];
    // The shipped default holds them back and names them for the card.
    expect(dueLeeches(leeches, now), hasLength(20));
    final session = planTreatment(
      leeches,
      minutes: 15,
      newCostOf: (s) => DailyPath.costOf(s).$1,
    );
    expect(session.items, hasLength(treatmentMaxItems));
    expect(session.plannedSeconds, lessThanOrEqualTo(session.budgetSeconds));
    // A graded text is the whole five minutes, so the session is one item.
    final texts = [st('graded_texts', 't1', lapses: 12), st('graded_texts', 't2', lapses: 11)];
    final short = planTreatment(texts, minutes: 5, newCostOf: (s) => DailyPath.costOf(s).$1);
    expect(short.items, hasLength(1));
    expect(short.plannedSeconds, lessThanOrEqualTo(short.budgetSeconds));
  });

  test('reviews are served before new material, leeches aside', () {
    final leech = st('verbs', 'stuck-verb', lapses: 12);
    final due = [for (var i = 0; i < 30; i++) st('words', 'due-$i')];
    final day = shipped(15, [...due, leech]);
    // Every due non-leech is a review; the leech is named aside, not served.
    expect(day.reviews, hasLength(30));
    expect(day.reviews, isNot(contains(leech.ref)));
    expect(day.setAsideLeeches, [leech.ref]);
    // New material is catalog material, disjoint from the reviews, and the
    // whole day fits the minutes the learner chose.
    expect(day.newItems, isNotEmpty);
    final reviewKeys = {for (final r in day.reviews) r.key};
    expect(day.newItems.where((r) => reviewKeys.contains(r.key)), isEmpty);
    expect(day.seconds, lessThanOrEqualTo(15 * 60));
  });

  test('a backlog day still carries its floor of new material', () {
    final day = shipped(10, stock(300, leechEvery: 2), accuracy: 0.65);
    expect(day.mode, 'backlog');
    expect(day.reviews, isNotEmpty);
    expect(day.setAsideLeeches, isNotEmpty);
    // The floor, neither zero nor the full cap: reviews keep the day, and
    // the path still moves.
    expect(day.newItems, hasLength(ReviewLoad.backlogNewFloor[10]!));
    expect(day.seconds, lessThanOrEqualTo(10 * 60));
  });

  test('fifteen minutes and up get one protected verb a day', () {
    for (var day = 0; day < 7; day++) {
      final lesson = shipped(15, const [], day: day);
      expect(verbs(lesson), 1, reason: 'day $day');
      expect(lesson.newItems.length, lessThanOrEqualTo(DailyPath.newCap[15]!));
      expect(lesson.seconds, lessThanOrEqualTo(15 * 60));
    }
    // Crowded by a backlog, the daily verb is the last thing the trim eats.
    final crowded = shipped(
      15,
      [for (var i = 0; i < 200; i++) st('words', 'due-$i')],
      accuracy: 0.65,
      day: 0,
    );
    expect(crowded.mode, 'backlog');
    expect(verbs(crowded), 1);
    expect(crowded.seconds, lessThanOrEqualTo(15 * 60));
  });

  group('the negative mutations are refused by name', () {
    test('half the bundle does not ship', () {
      expect(
        // The shipped verb dose, with selection flipped back alone.
        () => const PacingPolicies(
          selection: 'current',
          reviewLoad: 'current',
        ).checked(leechPolicy: 'current'),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('verb_dose_without_selection_parity'),
          ),
        ),
      );
      expect(
        // The shipped load fix, with its surface flipped back alone.
        () => const PacingPolicies(
          selection: 'current',
          verbDose: 'current',
        ).checked(leechPolicy: 'current'),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('review_load_without_leech_surface'),
          ),
        ),
      );
    });

    test('the unported three refuse instead of doing nothing', () {
      for (final (policies, name) in [
        (const PacingPolicies(grammar: 'recommended'), 'grammar_rotation_not_ported'),
        (const PacingPolicies(exposure: 'recommended'), 'exposure_rotation_not_ported'),
        (const PacingPolicies(previousStage: 'recommended'), 'previous_stage_not_ported'),
      ]) {
        expect(
          () => policies.checked(leechPolicy: leechTreatmentPolicy),
          throwsA(isA<UnsupportedError>().having((e) => e.message, 'message', contains(name))),
        );
      }
    });

    test('an explicit current is still the old planner', () {
      // Same stock as the backlog test: without the bundle there is no floor
      // and no surface, which is what makes the shipped assertions above a
      // mutation test rather than a description of any planner.
      final old = DailyPath.plan(
        const PathProfile(lang: 'de', minutes: 10),
        catalog,
        stock(300, leechEvery: 2),
        now,
        1,
        accuracy7d: 0.65,
        leechPolicy: 'current',
        policies: const PacingPolicies(
          reviewLoad: 'current',
          selection: 'current',
          verbDose: 'current',
        ),
      );
      expect(old.mode, 'reviews_only');
      expect(old.newItems, isEmpty);
      expect(old.setAsideLeeches, isEmpty);
    });
  });
}
