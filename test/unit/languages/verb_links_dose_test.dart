import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/domain/daily_path.dart';
import 'package:future_os/features/languages/presentation/daily_path_catalog.dart';

/// The shipped verb_links, exploited in the daily dose.
///
/// The packs now prove a verb cell inside 57,517 of 405,000 sentences,
/// and until this change the planner read the dose's linked flag and
/// set it aside, so a linked sentence reached the learner only by
/// queue position and the day's verb almost never matched it. What
/// belongs here is the behaviour a future owner could break without
/// noticing: above A1 a proved sentence comes first inside its stage
/// and the day's verb is one it proves; beginners keep the plain
/// queue, which is the model's finding; the learner's goal still
/// outranks a link; and where nothing is proved the lesson is the old
/// lesson, item for item. The year-long numbers are the dose
/// simulation's; this file pins the mechanism.
void main() {
  final now = DateTime(2026, 12, 27, 9);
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

  /// Every section stocked at stages 0-2, sentences and verbs shaped
  /// by hand: the linked sentence sits fourth in its stage, behind
  /// three plain ones, and the verb it proves sits ninth.
  Map<String, List<CatalogItem>> catalog({bool linked = true}) => {
    for (final s in sections)
      s: [
        for (var stage = 0; stage < 3; stage++)
          for (var i = 0; i < 30; i++)
            CatalogItem(
              s,
              '$s-$stage-$i',
              stage,
              '',
              '',
              i + 1,
              linked && s == 'sentences' && i == 3
                  ? ['verbs-$stage-9']
                  : const [],
            ),
      ],
  };

  Lesson plan(
    Map<String, List<CatalogItem>> cat, {
    String level = 'A2',
    String goal = 'general',
    PacingPolicies policies = const PacingPolicies(),
  }) => DailyPath.plan(
    PathProfile(lang: 'de', level: level, goal: goal, minutes: 15),
    cat,
    const [],
    now,
    0,
    policies: policies,
  );

  List<String> ids(Lesson l, String section) => [
    for (final r in l.newItems)
      if (r.section == section) r.itemId,
  ];

  test('the link preference ships as recommended, current priceable', () {
    expect(verbLinkPolicy, 'recommended');
    expect(
      () => const PacingPolicies(
        verbLinks: 'sometimes',
      ).checked(leechPolicy: 'current'),
      throwsArgumentError,
    );
  });

  test('above A1 the proved sentence and its verb reach the day', () {
    final before = plan(
      catalog(),
      policies: const PacingPolicies(verbLinks: 'current'),
    );
    // The old planner: queue position only, no proved sentence in the
    // three taken, and the verb is the queue's first.
    expect(ids(before, 'sentences'), [
      'sentences-1-0',
      'sentences-1-1',
      'sentences-1-2',
    ]);
    expect(before.linkedNewSentences, 0);
    expect(ids(before, 'verbs'), ['verbs-1-0']);
    expect(before.verbSentenceMatch, isFalse);

    final after = plan(catalog());
    expect(ids(after, 'sentences').first, 'sentences-1-3');
    expect(after.linkedNewSentences, 1);
    expect(ids(after, 'verbs'), ['verbs-1-9']);
    expect(after.verbSentenceMatch, isTrue);
    // Same dose, same minutes: preference reorders, it does not add.
    expect(after.newItems.length, before.newItems.length);
    expect(after.seconds, before.seconds);
  });

  test('beginners keep the plain queue, links or no links', () {
    final a1 = plan(catalog(), level: 'A1');
    expect(ids(a1, 'sentences').first, 'sentences-0-0');
    expect(a1.linkedNewSentences, 0);
    expect(a1.verbSentenceMatch, isFalse);
  });

  test('honest absence plans the old lesson item for item', () {
    final plain = catalog(linked: false);
    final after = plan(plain);
    final before = plan(
      plain,
      policies: const PacingPolicies(verbLinks: 'current'),
    );
    expect(
      after.newItems.map((r) => r.key),
      before.newItems.map((r) => r.key),
    );
    expect(after.linkedNewSentences, 0);
    expect(after.verbSentenceMatch, isFalse);
  });

  test('the dose off leaves the preference dormant, not half-flipped', () {
    final dormant = plan(
      catalog(),
      policies: const PacingPolicies(verbDose: 'current'),
    );
    final old = plan(
      catalog(),
      policies: const PacingPolicies(
        verbDose: 'current',
        verbLinks: 'current',
      ),
    );
    // Queue position may still hand over the linked sentence fourth;
    // dormancy means the preference changes nothing, not that links
    // are hidden from a learner who reaches them.
    expect(ids(dormant, 'sentences').first, 'sentences-1-0');
    expect(
      dormant.newItems.map((r) => r.key),
      old.newItems.map((r) => r.key),
    );
  });

  test("the learner's goal outranks a link inside the stage", () {
    final cat = catalog();
    cat['sentences'] = [
      const CatalogItem('sentences', 'plain-travel', 1, 'travel hotel'),
      const CatalogItem('sentences', 'linked-plain', 1, '', '', 1, ['verbs-1-9']),
      for (var i = 0; i < 28; i++) CatalogItem('sentences', 's1-$i', 1),
      for (var i = 0; i < 30; i++) CatalogItem('sentences', 's2-$i', 2),
    ];
    final l = plan(cat, goal: 'travel');
    expect(ids(l, 'sentences').take(2), ['plain-travel', 'linked-plain']);
    expect(l.linkedNewSentences, 1);
  });

  test('the catalog carries validated links and drops stale spans', () {
    Map<String, dynamic> row(String id, int start) => {
      'sentence_id': id,
      'text': 'Ich komme aus Amman.',
      'cefr_level': 'A2',
      'verb_links': {
        'v': 1,
        'links': [
          {
            'verb_id': 'V0116',
            'facet': 'present|1sg',
            'evidence': 'phrase',
            'tier': 1,
            'surface': 'Ich komme',
            'start': start,
            'length': 9,
          },
        ],
      },
    };
    final items = catalogItems(
      ContentSection.sentences,
      [row('S1', 0), row('S2', 3)],
      isDone: (_) => false,
    );
    expect(items.firstWhere((i) => i.itemId == 'S1').verbIds, ['V0116']);
    // A span that moved under a half-updated pack proves nothing.
    expect(items.firstWhere((i) => i.itemId == 'S2').verbIds, isEmpty);
  });
}
