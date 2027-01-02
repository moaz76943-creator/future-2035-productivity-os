import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';
import 'package:future_os/features/languages/presentation/lesson_verb_step.dart';
import 'package:future_os/features/languages/presentation/section_common.dart';
import 'package:future_os/features/languages/presentation/verbs_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

/// T13 at the screen, where the recording would have happened. The
/// domain test proves the table says "missing"; this one proves the
/// step explains it, asks nothing in its place and writes nothing at
/// all — no question, no Done button, no progress row, no log.
///
/// It reads `learnVerbCellMissing`, so it only compiles where
/// gen-l10n has run. CI generates before it analyses; a local build
/// against the stale checked-in gen/ will not, and that failure says
/// nothing about this test.

Map<String, dynamic> _table() => {
  'verb_id': 'V1',
  'base_form': 'akzeptieren',
  'lemma_en': 'to accept',
  'columns': [
    {'key': 'present', 'label_ar': 'المضارع', 'label_en': 'Present'},
  ],
  'cells': [
    {'column': 'present', 'person': '1sg', 'pronoun': 'ich', 'form': 'akzeptiere'},
    {'column': 'present', 'person': '2sg', 'pronoun': 'du', 'form': 'akzeptierst'},
    {'column': 'present', 'person': '3sg', 'pronoun': 'er', 'form': 'akzeptiert'},
    {'column': 'present', 'person': '1pl', 'pronoun': 'wir', 'form': 'akzeptieren'},
  ],
};

void main() {
  Future<({TestEnv env, List<String> answered, List<int> finished})> pump(
    WidgetTester tester,
    String facet,
  ) async {
    final env = TestEnv();
    final answered = <String>[];
    final finished = <int>[];
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: LessonVerbStep(
            args: SectionArgs('de', 'en'),
            item: ContentRef('de', 'verbs', 'V1', facet),
            record: const {'verb_id': 'V1', 'tier': 1, 'base_form': 'akzeptieren'},
            review: facet.isNotEmpty,
            answered: false,
            onCellAnswered: (ok, f) => answered.add(f),
            onFinished: (correct, total) => finished.add(total),
          ),
        ),
      ),
      env: env,
      overrides: [
        verbTableProvider((
          code: 'de',
          verbId: 'V1',
          tierFile: 'verbs_tier1',
        )).overrideWith((ref) async => _table()),
      ],
    );
    await settle(tester);
    return (env: env, answered: answered, finished: finished);
  }

  testWidgets('T13: a due cell the content removed is explained, never swapped', (
    tester,
  ) async {
    // The review was scheduled when the table still had a past column.
    final s = await pump(tester, 'past|1sg');

    expect(find.byKey(const Key('learnLessonVerbCellMissing')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('lessonVerbCheck')),
      findsNothing,
      reason: 'no other cell is asked in its place',
    );
    expect(
      find.byKey(const Key('learnLessonVerbDone')),
      findsNothing,
      reason: 'marking it done would invent the other half of the lie',
    );
    // The table is still there to read, and the player's skip is the
    // way past it: no penalty, and the review stays due.
    expect(find.text('akzeptiere'), findsWidgets);
    expect(s.answered, isEmpty);
    expect(s.finished, isEmpty);
    await tester.runAsync(() async {
      expect(await s.env.db.select(s.env.db.learningProgress).get(), isEmpty);
      expect(await s.env.db.select(s.env.db.contentReviewStates).get(), isEmpty);
      expect(await s.env.db.select(s.env.db.contentReviewLogs).get(), isEmpty);
    });
    await closeEnv(tester, s.env);
  });

  testWidgets('a cell that is still there is asked about, by its own facet', (tester) async {
    final s = await pump(tester, 'present|2sg');
    expect(find.byKey(const ValueKey('lessonVerbCheck')), findsOneWidget);
    expect(find.byKey(const Key('learnLessonVerbCellMissing')), findsNothing);

    await tester.tap(find.text('akzeptierst').last);
    await settle(tester);
    expect(s.answered, ['present|2sg']);
    await closeEnv(tester, s.env);
  });

  testWidgets('a new verb, with nothing scheduled, still starts where its table starts', (
    tester,
  ) async {
    final s = await pump(tester, '');
    expect(find.byKey(const ValueKey('lessonVerbCheck')), findsOneWidget);
    expect(find.byKey(const Key('learnLessonVerbCellMissing')), findsNothing);
    await closeEnv(tester, s.env);
  });
}
