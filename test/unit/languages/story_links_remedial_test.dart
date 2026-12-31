import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/srs_scheduler.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';
import 'package:future_os/features/languages/domain/daily_path.dart';
import 'package:future_os/features/languages/domain/leech_treatment.dart';
import 'package:future_os/features/languages/domain/record_access.dart';
import 'package:future_os/features/languages/domain/story_links.dart';

/// Story links and the automatic remedial dose.
///
/// The negative cases are the point: an ambiguous word, a gloss that
/// matches nothing, a held record and a dangling exercise must all stay
/// unlinked, because a wrong link teaches a wrong word with the app's
/// authority behind it. The remedial cases pin the dose inside the day:
/// words only, due only, never suspended, at most two, a fifth of the
/// minutes at most, and out of new material rather than on top of it.
void main() {
  Rec episode(List<Rec> targetWords) => {'target_words': targetWords};

  final words = <Rec>[
    {'id': 'W00001', 'value': 'retreat'},
    {'id': 'W00002', 'value': 'bank'},
    {'id': 'W00003', 'value': 'bank'},
    {'id': 'W00004', 'value': 'heldword', 'status': 'blocked_religious'},
    {'id': 'W00005', 'value': 'accept'},
  ];
  final glossAr = <Rec>[
    {'id': 'W00002', 'value': 'ضفة'},
    {'id': 'W00003', 'value': 'مصرف'},
  ];
  final verbIndex = <Rec>[
    {
      'verb_id': 'V0001',
      'base_form': 'accept',
      'lemma_en': 'accept',
      'tier': 1,
      'concept_ids': ['W00005'],
    },
    {
      'verb_id': 'V0002',
      'base_form': 'retreat',
      'lemma_en': 'retreat',
      'tier': 2,
      'concept_ids': ['W00001', 'W00099'],
    },
    {
      'verb_id': 'V0003',
      'base_form': 'bank',
      'lemma_en': 'bank',
      'tier': 2,
      'concept_ids': <String>[],
    },
    {
      'verb_id': 'V0004',
      'base_form': 'bank',
      'lemma_en': 'bank on',
      'tier': 3,
      'concept_ids': <String>[],
    },
  ];
  final exercises = <Rec>[
    {
      'exercise_id': 'E2',
      'type': 'verb_form',
      'srs_ref': {'section': 'verbs', 'item_id': 'V0001'},
    },
    {
      'exercise_id': 'E1',
      'type': 'word_meaning',
      'srs_ref': {'section': 'words', 'item_id': 'W00001'},
    },
    {
      'exercise_id': 'E3',
      'type': 'word_meaning',
      'srs_ref': {'section': 'words', 'item_id': 'W40404'},
    },
    {
      'exercise_id': 'E4',
      'type': 'fill_blank',
      'srs_ref': {'section': 'sentences', 'item_id': 'W00001'},
    },
  ];

  StoryLinks resolve(List<Rec> targets, {bool gloss = true}) => resolveStoryLinks(
    episode(targets),
    backCode: 'ar',
    words: words,
    glossWords: gloss ? {'ar': glossAr} : const {},
    verbIndex: verbIndex,
    exercises: exercises,
  );

  group('story links', () {
    test('a unique value resolves, with its verb and exercises', () {
      final links = resolve([
        {'word': 'Retreat', 'meaning_ar': 'يتراجع'},
        {'word': 'accept', 'meaning_ar': 'يقبل'},
      ]);
      expect(links.words.map((w) => w.conceptId), ['W00001', 'W00005']);
      expect(links.words.map((w) => w.verbId), ['V0002', 'V0001']);
      expect(links.verbs.map((v) => v.s('verb_id')), ['V0002', 'V0001']);
      // Id order, and only exercises whose own srs_ref names a resolved
      // word or verb: the dangling and sentence ones stay out.
      expect(links.exercises.map((e) => e.s('exercise_id')), ['E1', 'E2']);
    });

    test('an ambiguous value resolves only through its gloss', () {
      final withGloss = resolve([
        {'word': 'bank', 'meaning_ar': 'مصرف'},
      ]);
      expect(withGloss.words.single.conceptId, 'W00003');
      // Two verbs share the base form, so no verb is claimed either.
      expect(withGloss.words.single.verbId, isNull);
      expect(withGloss.verbs, isEmpty);

      final noGlossSection = resolve([
        {'word': 'bank', 'meaning_ar': 'مصرف'},
      ], gloss: false);
      expect(noGlossSection.words.single.conceptId, isNull);

      final wrongGloss = resolve([
        {'word': 'bank', 'meaning_ar': 'شاطئ'},
      ]);
      expect(wrongGloss.words.single.conceptId, isNull);
    });

    test('absence and held records stay unlinked, rows stay', () {
      final links = resolve([
        {'word': 'heldword', 'meaning_ar': 'محجوب'},
        {'word': 'nowhere', 'meaning_ar': 'لا مكان'},
        {'word': 'nowhere', 'meaning_ar': 'لا مكان'},
      ]);
      expect(links.words.length, 2);
      expect(links.words.every((w) => w.conceptId == null && w.verbId == null), isTrue);
      expect(links.verbs, isEmpty);
      expect(links.exercises, isEmpty);
    });

    test('missing sections resolve nothing and invent nothing', () {
      final links = resolveStoryLinks(
        episode([
          {'word': 'retreat', 'meaning_ar': 'يتراجع'},
        ]),
        backCode: 'ar',
      );
      expect(links.words.single.word, 'retreat');
      expect(links.words.single.conceptId, isNull);
      expect(links.verbs, isEmpty);
      expect(links.exercises, isEmpty);
    });
  });

  group('automatic remedial dose', () {
    final now = DateTime(2026, 12, 31, 9);
    ContentState state(
      String section,
      String id, {
      int lapses = 9,
      int acknowledged = 0,
      bool suspended = false,
      int dueDays = -1,
    }) => ContentState(
      ContentRef('en', section, id),
      SrsCard(
        state: CardState.review,
        stability: 5,
        difficulty: 7,
        repetitions: 12,
        lapses: lapses,
        dueAt: now.add(Duration(days: dueDays)),
        lastReviewAt: now.subtract(const Duration(days: 6)),
      ),
      suspended,
      acknowledged,
    );

    RemedialDose dose(List<ContentState> states, {int budget = 900, String policy = 'recommended'}) =>
      remedialDose(states, now, budgetSeconds: budget, newCostOf: (s) => DailyPath.costOf(s).$1, policy: policy);

    test('due leech words only, neediest first, at most two', () {
      final d = dose([
        state('words', 'W1', lapses: 8),
        state('words', 'W2', lapses: 14),
        state('words', 'W3', lapses: 11),
        state('sentences', 'S1', lapses: 20),
        state('words', 'W4', lapses: 20, dueDays: 3),
        state('words', 'W5', lapses: 20, suspended: true),
        state('words', 'W6', lapses: 7),
        state('words', 'W7', lapses: 10, acknowledged: 9),
      ]);
      expect(d.items.map((s) => s.ref.itemId), ['W2', 'W3']);
      expect(d.plannedSeconds, 50);
    });

    test('the dose stays inside a fifth of the chosen minutes', () {
      // One minute chosen: a fifth is twelve seconds, no word fits.
      expect(dose([state('words', 'W1')], budget: 60).items, isEmpty);
      // Five minutes: a fifth is sixty seconds, two words fit.
      expect(
        dose([state('words', 'W1'), state('words', 'W2')], budget: 300).items.length,
        2,
      );
      expect(dose([state('words', 'W1')], policy: 'current').items, isEmpty);
    });

    test('the planner serves the dose out of new material', () {
      final catalog = <String, List<CatalogItem>>{
        'words': [for (var i = 0; i < 40; i++) CatalogItem('words', 'N$i', 0)],
        'sentences': [for (var i = 0; i < 40; i++) CatalogItem('sentences', 'T$i', 0)],
      };
      const profile = PathProfile(lang: 'en', minutes: 15);
      final plain = DailyPath.plan(profile, catalog, const [], now, 0);
      final withLeeches = DailyPath.plan(profile, catalog, [
        state('words', 'W1', lapses: 12),
        state('words', 'W2', lapses: 10),
      ], now, 0);
      expect(withLeeches.remedial.map((r) => r.itemId), ['W1', 'W2']);
      expect(withLeeches.setAsideLeeches.length, 2);
      expect(withLeeches.reviews, isEmpty);
      // Slots and seconds come out of the day, never on top of it.
      expect(withLeeches.newItems.length, plain.newItems.length - 2);
      expect(withLeeches.seconds, lessThanOrEqualTo(15 * 60));
    });

    test('a reviews-only day keeps the card, not a dose on top', () {
      final catalog = <String, List<CatalogItem>>{
        'words': [for (var i = 0; i < 40; i++) CatalogItem('words', 'N$i', 0)],
      };
      final due = [
        for (var i = 0; i < 200; i++) state('words', 'D$i', lapses: 0),
        state('words', 'W1', lapses: 12),
      ];
      final lesson = DailyPath.plan(
        const PathProfile(lang: 'en', minutes: 5),
        catalog,
        due,
        now,
        0,
      );
      expect(lesson.mode, 'reviews_only');
      expect(lesson.remedial, isEmpty);
      expect(lesson.setAsideLeeches.map((r) => r.itemId), ['W1']);
    });
  });
}
