import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/srs_scheduler.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';
import 'package:future_os/features/languages/domain/daily_path.dart';

/// The verb dose, ported from the Python model and shipped 'recommended'
/// by Omran's 2026-12-23 decision (see shipped_dose_test).
///
/// The parity run against the model lives with the program's harnesses,
/// because it needs the model; what belongs here is the behaviour a future
/// owner could break without noticing. Above all the dose may not flip on
/// its own: the model measured it with a gap counter that always ran across
/// days, and under the shipped per-lesson counter a one-verb quota is
/// always item one, so the gap half of the dose would never fire at all.
///
/// There is deliberately no test for a level suggestion policy here, because
/// there is no such policy. Omran cancelled the placement test and the
/// learner picks their own level; see the head of pacing_policies.dart.
void main() {
  final now = DateTime(2026, 12, 20, 9);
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

  ContentState st(String section, String id, {int dueDays = 30}) => ContentState(
    ContentRef('de', section, id),
    SrsCard(
      state: CardState.review,
      stability: 12,
      difficulty: 6,
      intervalDays: 40,
      repetitions: 5,
      dueAt: now.add(Duration(days: dueDays)),
      lastReviewAt: now.subtract(const Duration(days: 13)),
    ),
  );

  Lesson plan(
    int minutes, {
    String level = 'A1',
    int day = 0,
    List<ContentState> states = const [],
    PacingPolicies policies = const PacingPolicies(
      selection: 'recommended',
      verbDose: 'recommended',
    ),
  }) => DailyPath.plan(
    PathProfile(lang: 'de', level: level, minutes: minutes),
    catalog,
    states,
    now,
    day,
    policies: policies,
  );

  int verbs(Lesson l) => l.newItems.where((r) => r.section == 'verbs').length;

  test('the dose ships as recommended, and current stays priceable', () {
    expect(verbDosePolicy, 'recommended');
    expect(VerbDose.options(on: false, stage: 2, minutes: 30), (null, false, 5, false));
    // A rotation day without verbs stays a day without verbs.
    expect(
      verbs(
        plan(
          15,
          day: 1,
          policies: const PacingPolicies(selection: 'recommended', verbDose: 'current'),
        ),
      ),
      0,
    );
  });

  test('the dose on its own is refused by name', () {
    expect(
      () => const PacingPolicies(
        verbDose: 'recommended',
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
      () => const PacingPolicies(verbDose: 'generous').checked(leechPolicy: 'current'),
      throwsArgumentError,
    );
  });

  test('options are the model numbers, short days included', () {
    // A daily verb is 60 of a 5-minute day's 300 seconds, and measured it
    // collapsed that learner's sentences from 156 to 40 a year.
    for (final minutes in [5, 10]) {
      expect(VerbDose.options(on: true, stage: 0, minutes: minutes), (null, false, 5, true));
    }
    expect(VerbDose.options(on: true, stage: 0, minutes: 15), (1, false, 5, true));
    expect(VerbDose.options(on: true, stage: 2, minutes: 15), (1, true, 2, true));
  });

  test('fifteen minutes and up get one verb a day, inside the same cap', () {
    for (var day = 0; day < 7; day++) {
      final l = plan(15, day: day);
      expect(verbs(l), 1, reason: 'day $day');
      expect(l.newItems.length, lessThanOrEqualTo(DailyPath.newCap[15]!));
      expect(l.seconds, lessThanOrEqualTo(900));
    }
  });

  test('the protected rotation verb survives a crowded short day', () {
    // The measured failure: reviews crowd a 5-minute day and the trim used
    // to drop the 60-second verb first, so three slots a week became seven
    // verbs a year.
    final due = [for (var i = 0; i < 40; i++) st('words', 'due-$i', dueDays: -1)];
    expect(verbs(plan(5, states: due)), 1);
  });

  test('an entrant above A1 takes every second verb as a gap', () {
    // One verb already presented, so today's quota is the second item of the
    // cross-day counter and comes from below the entry point.
    final l = plan(15, level: 'B1', states: [st('verbs', 'verbs-2-0')]);
    final verb = l.newItems.singleWhere((r) => r.section == 'verbs');
    expect(verb.itemId.startsWith('verbs-0-'), isTrue, reason: verb.itemId);
    // Beginners have no gaps and keep the plain queue.
    final a1 = plan(15, states: [st('verbs', 'verbs-0-0')]);
    expect(a1.newItems.singleWhere((r) => r.section == 'verbs').itemId, 'verbs-0-1');
  });
}
