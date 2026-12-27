import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/application/learn_providers.dart';
import 'package:future_os/features/languages/domain/content_records.dart';
import 'package:future_os/features/languages/presentation/sentences_screen.dart';
import 'package:future_os/features/languages/presentation/verbs_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

/// The integrated path, whole: a sentence, the verb cell it proves, one
/// question about that cell, and back to the list with its filter and its
/// scroll where the learner left them. T09's return half lives here,
/// because a domain test cannot prove a route stayed mounted.
///
/// Not executed where this was written: no Flutter on that machine. CI
/// generates l10n before it analyses, and this test reads generated keys.

Map<String, dynamic> _table({bool past = false}) => {
  'verb_id': 'V1',
  'base_form': 'kommen',
  'lemma_en': 'come',
  'columns': [
    {'key': 'present', 'label_ar': 'المضارع', 'label_en': 'Present'},
    if (past) {'key': 'past', 'label_ar': 'الماضي', 'label_en': 'Past'},
  ],
  'cells': [
    {
      'column': 'present', 'person': '1sg', 'pronoun': 'ich',
      'form': 'komme', 'full_phrase': 'ich komme',
    },
    {
      'column': 'present', 'person': '2sg', 'pronoun': 'du',
      'form': 'kommst', 'full_phrase': 'du kommst',
    },
    {
      'column': 'present', 'person': '3sg', 'pronoun': 'er',
      'form': 'kommt', 'full_phrase': 'er kommt',
    },
    {
      'column': 'present', 'person': '1pl', 'pronoun': 'wir',
      'form': 'kommen', 'full_phrase': 'wir kommen',
    },
    if (past)
      {
      'column': 'past', 'person': '1sg', 'pronoun': 'ich',
      'form': 'kam', 'full_phrase': 'ich kam',
    },
  ],
};

SentenceItem _target({String facet = 'present|1sg'}) => SentenceItem(
  id: 'S-target',
  text: 'Ich komme aus Amman.',
  cefr: 'A2',
  meaning: 'I come from Amman.',
  verbLinks: [
    (
      verbId: 'V1',
      facet: facet,
      evidence: 'phrase',
      tier: 1,
      surface: 'Ich komme',
      start: 0,
      length: 9,
    ),
  ],
);

List<SentenceItem> _sentences({String facet = 'present|1sg'}) => [
  for (var i = 0; i < 24; i++)
    SentenceItem(
      id: 'S$i',
      text: 'Ein Satz ohne bewiesenes Verb, Nummer $i.',
      cefr: i.isEven ? 'A1' : 'A2',
      meaning: 'A sentence with no proven verb, number $i.',
    ),
  _target(facet: facet),
];

void main() {
  Future<TestEnv> pump(WidgetTester tester, {String facet = 'present|1sg'}) async {
    final env = TestEnv();
    await pumpScreen(
      tester,
      const SentencesScreen(contentCode: 'de', backTag: 'en'),
      env: env,
      overrides: [
        sentencesProvider(
          (learn: 'de', back: 'en'),
        ).overrideWith((ref) async => _sentences(facet: facet)),
        verbTableProvider((
          code: 'de',
          verbId: 'V1',
          tierFile: 'verbs_tier1',
        )).overrideWith((ref) async => _table()),
      ],
    );
    await settle(tester);
    return env;
  }

  testWidgets('sentence to proven cell to one question, and back in place', (tester) async {
    final env = await pump(tester);

    // Absence is a sentence, not a broken row: no chip where nothing was
    // proved, and the sentence and its meaning still stand.
    expect(find.byKey(const Key('learnSentence_S0')), findsOneWidget);
    expect(find.byKey(const Key('learnSentenceVerb_S0_V1')), findsNothing);

    // The chips scroll sideways and a label with its real font in it is
    // wider than the invisible one this test was written against, so
    // A2 starts just past the edge.
    await tester.ensureVisible(find.byKey(const Key('learnLevel_A2')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('learnLevel_A2')));
    await settle(tester);
    final chip = find.byKey(const Key('learnSentenceVerb_S-target_V1'));
    await scrollPageTo(tester, chip);
    await settle(tester);
    final scrollable = tester.state<ScrollableState>(
      find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first,
    );
    final offset = scrollable.position.pixels;
    expect(offset, greaterThan(0), reason: 'the list really scrolled');

    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await settle(tester);

    // The sentence it came from, the table with that one cell marked, and
    // one question about that cell.
    expect(find.byKey(const Key('learnSentenceVerbSource')), findsOneWidget);
    expect(find.byKey(const Key('learnVerbHighlightedCell')), findsOneWidget);
    await scrollPageTo(tester, find.byKey(const ValueKey('sentenceVerbCheck')));
    expect(find.byKey(const ValueKey('sentenceVerbCheck')), findsOneWidget);

    await tester.tap(find.text('komme').last);
    await settle(tester);
    // A second tap cannot improve the rating or write a second attempt:
    // the card answered once, and the transaction knows the identity.
    await tester.tap(find.text('kommst').last, warnIfMissed: false);
    await settle(tester);

    await tester.runAsync(() async {
      final states = await env.db.select(env.db.contentReviewStates).get();
      expect(states, hasLength(1));
      expect(states.single.itemId, 'V1');
      expect(states.single.facet, 'present|1sg');
      expect(await env.db.select(env.db.contentReviewLogs).get(), hasLength(1));
    });

    await tester.pageBack();
    await settle(tester);

    // Back by the same door: the list is still where it was scrolled to,
    // and the filter that put it there is still chosen. The header is out
    // of the cache extent at this offset, so the chip is checked after
    // jumping home rather than assumed built.
    expect(find.byKey(const Key('learnSentenceVerb_S-target_V1')), findsOneWidget);
    final back = tester.state<ScrollableState>(
      find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first,
    );
    expect(back.position.pixels, closeTo(offset, 1));
    back.position.jumpTo(0);
    await settle(tester);
    expect(tester.widget<ChoiceChip>(find.byKey(const Key('learnLevel_A2'))).selected, isTrue);
    expect(
      find.byKey(const Key('learnSentence_S0')),
      findsNothing,
      reason: 'S0 is A1, and the A2 filter still holds',
    );
    await closeEnv(tester, env);
  });

  testWidgets('a cell the content removed is explained, and nothing is recorded', (
    tester,
  ) async {
    // The link was derived when the table still had a past column.
    final env = await pump(tester, facet: 'past|1sg');
    final chip = find.byKey(const Key('learnSentenceVerb_S-target_V1'));
    await scrollPageTo(tester, chip);
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await settle(tester);

    expect(find.byKey(const Key('learnSentenceVerbCellMissing')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('sentenceVerbCheck')),
      findsNothing,
      reason: 'no other cell is asked in its place',
    );
    expect(find.byKey(const Key('learnSentenceVerbSource')), findsOneWidget);
    await tester.runAsync(() async {
      expect(await env.db.select(env.db.learningProgress).get(), isEmpty);
      expect(await env.db.select(env.db.contentReviewStates).get(), isEmpty);
      expect(await env.db.select(env.db.contentReviewLogs).get(), isEmpty);
    });
    await closeEnv(tester, env);
  });
}
