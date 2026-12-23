import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/srs_scheduler.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';
import 'package:future_os/features/languages/domain/daily_path.dart';

/// The gap counter that restarted every lesson, and the two drifts beside it.
///
/// The parity run against the Python model lives with the program's
/// harnesses, because it needs the model: 162 shared cases went from 122
/// identical lessons to 162, and the selection cases cover entrants, exact
/// halves and trim ties on both planners from one file. What belongs here is
/// the behaviour a future owner could break without noticing, above all that
/// an explicit 'current' is still the old code and that the fix, shipped
/// 'recommended' on 2026-12-23, does not excuse half of the load fix.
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
          for (var i = 0; i < 120; i++) CatalogItem(s, '$s-$stage-$i', stage),
      ],
  };

  ContentState st(String section, String id, {bool suspended = false, String facet = ''}) =>
      ContentState(
        ContentRef('de', section, id, facet),
        SrsCard(
          state: CardState.review,
          stability: 40,
          difficulty: 6,
          intervalDays: 40,
          repetitions: 5,
          dueAt: now.add(const Duration(days: 30)),
          lastReviewAt: now.subtract(const Duration(days: 13)),
        ),
        suspended,
      );

  /// [n] items of [section] the learner has already met at [stage].
  List<ContentState> met(String section, int stage, int n) => [
    for (var i = 0; i < n; i++) st(section, '$section-$stage-$i'),
  ];

  Lesson plan(
    String level,
    int minutes,
    List<ContentState> states, {
    String selection = 'recommended',
    String load = 'current',
    int day = 0,
    int introduced = 0,
    double? accuracy,
  }) => DailyPath.plan(
    PathProfile(lang: 'de', level: level, minutes: minutes),
    catalog,
    states,
    now,
    day,
    accuracy7d: accuracy,
    introducedToday: introduced,
    leechPolicy: load,
    // Pin the verb dose off: it ships recommended now, and this file prices
    // the counter alone, including under an explicit selection 'current'.
    policies: PacingPolicies(reviewLoad: load, selection: selection, verbDose: 'current'),
  );

  List<String> ids(Lesson l, String section) => [
    for (final r in l.newItems)
      if (r.section == section) r.itemId,
  ];

  test('the fix ships as recommended, and current is the old code', () {
    expect(selectionParityPolicy, 'recommended');
    // A B1 entrant who has met four verbs: the fifth verb should be a gap
    // from below the entry point, and under 'current' it is not, because the
    // counter started again this morning and a rotating section takes one
    // verb a day at fifteen minutes. That is the defect, pinned.
    final states = met('verbs', 2, 4);
    expect(ids(plan('B1', 15, states, selection: 'current'), 'verbs'), ['verbs-2-4']);
    expect(ids(plan('B1', 15, states), 'verbs'), ['verbs-0-0']);
  });

  test('every fifth item is a gap, counted across days', () {
    // One verb a day, so the gap has to arrive on the fifth day the section
    // comes round and again on the tenth. Nothing is stored to make that
    // happen: the count is the verbs the learner has already met.
    for (final (already, gap) in [
      (0, false),
      (3, false),
      (4, true),
      (5, false),
      (9, true),
      (24, true),
    ]) {
      final verb = ids(plan('B1', 15, met('verbs', 2, already)), 'verbs').single;
      expect(verb.startsWith('verbs-0-'), gap, reason: '$already already met gave $verb');
    }
    // Exposure is capped at one item by design, which is why conversations
    // and graded texts were the sections nobody could ever reach a gap in,
    // at any length. Day 0 closes with a conversation.
    expect(ids(plan('B2', 30, met('conversations', 3, 4)), 'conversations'), [
      'conversations-0-0',
    ]);
    expect(
      ids(plan('B2', 30, met('conversations', 3, 4), selection: 'current'), 'conversations'),
      ['conversations-3-4'],
    );
  });

  test('the counter reads the stock, so a dropped gap comes round again', () {
    // Facets of one verb count once and a suspended verb still counts,
    // because the learner has met it either way.
    final states = [
      st('verbs', 'verbs-2-0', facet: 'present|1sg'),
      st('verbs', 'verbs-2-0', facet: 'past|1sg'),
      st('verbs', 'verbs-2-1', suspended: true),
      ...met('verbs', 2, 4).skip(2),
    ];
    expect(ids(plan('B1', 15, states), 'verbs'), ['verbs-0-0']);
    // Same stock, same lesson: a gap the trim dropped, or a lesson the
    // learner never finished, is offered again rather than spent.
    expect(
      [for (final r in plan('B1', 15, states).newItems) r.key],
      [for (final r in plan('B1', 15, states).newItems) r.key],
    );
    // A1 has nothing below it, so the counter alone changes nothing there.
    expect(ids(plan('A1', 15, met('verbs', 0, 4)), 'verbs'), ['verbs-0-4']);
  });

  test('a share rounds the way the measured model rounds it', () {
    // Neither language is truer. Half to even is the mix every simulation
    // that priced these policies actually measured, and leaving the number
    // to whichever language was running is how the app took three rotating
    // items where the model took two, then trimmed the difference out of
    // the words.
    expect(SelectionFix.roundedShare(2.5, on: true), 2);
    expect(SelectionFix.roundedShare(4.5, on: true), 4);
    expect(SelectionFix.roundedShare(3.5, on: true), 4);
    expect(SelectionFix.roundedShare(6.5, on: true), 6);
    expect(SelectionFix.roundedShare(0.5, on: true), 0);
    // 0.30/3 is a hair under a tenth in binary, so this is not a half at all
    // and adding a half before flooring would have rounded it up.
    expect(SelectionFix.roundedShare(5 * (0.30 / 3), on: true), 0);
    expect(SelectionFix.roundedShare(25 * (0.30 / 3), on: true), 2);
    expect(SelectionFix.roundedShare(2.5, on: false), 3);
    expect(SelectionFix.roundedShare(2.4, on: true), 2);
    expect(SelectionFix.roundedShare(2.6, on: true), 3);
  });

  test('a cost tie drops what returns tomorrow, not next week', () {
    // Day 5 rotates verbs, idioms and a graded text. With two slots left the
    // trim drops the text, then the verb, and then sentences and idioms tie
    // at 40 seconds. The shipped comparison dropped the idioms, which come
    // round once a week; the fix keeps them and lets a sentence wait a day.
    final fixed = plan('A1', 15, const [], day: 5, introduced: 12);
    final shipped = plan('A1', 15, const [], day: 5, introduced: 12, selection: 'current');
    expect([for (final r in fixed.newItems) r.section], ['words', 'idioms']);
    expect([for (final r in shipped.newItems) r.section], ['words', 'sentences']);
  });

  test('the fix neither needs the load fix nor excuses half of it', () {
    // A gap replaces a main item of the same section, so the day carries the
    // same items at the same cost and this may flip on its own.
    expect(plan('B1', 15, met('verbs', 2, 4)).newItems, isNotEmpty);
    expect(
      () => const PacingPolicies(
        exposure: 'recommended',
        selection: 'recommended',
        reviewLoad: 'current',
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
    expect(
      () => const PacingPolicies(
        reviewLoad: 'recommended',
        selection: 'recommended',
      ).checked(leechPolicy: 'current'),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('review_load_without_leech_surface'),
        ),
      ),
    );
    expect(
      () => const PacingPolicies(selection: 'sometimes').checked(leechPolicy: 'current'),
      throwsArgumentError,
    );
    // Inside the measured combination it still plans, and the gap still comes.
    expect(ids(plan('B1', 15, met('verbs', 2, 4), load: 'recommended'), 'verbs'), ['verbs-0-0']);
  });
}
