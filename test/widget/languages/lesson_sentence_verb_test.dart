import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';
import 'package:future_os/features/languages/presentation/daily_path_catalog.dart';
import 'package:future_os/features/languages/presentation/lesson_step.dart';
import 'package:future_os/features/languages/presentation/section_common.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

/// A linked sentence inside the daily lesson carries its verb chip,
/// as the sentences list always did; a sentence that proves no cell
/// carries nothing. The lesson was the one place the shipped
/// verb_links arrived without their door, and the dose now prefers
/// these sentences above A1, so the door is part of the dose.
void main() {
  const catalog = DailyCatalog(
    catalog: {},
    titles: {},
    present: {},
    stages: {},
    records: {},
    bySection: {},
    meanings: {'sentences|S1': 'I come from Amman.'},
    branches: {},
  );

  Map<String, dynamic> record({required bool linked}) => {
    'sentence_id': 'S1',
    'text': 'Ich komme aus Amman.',
    'cefr_level': 'A2',
    if (linked)
      'verb_links': {
        'v': 1,
        'links': [
          {
            'verb_id': 'V0116',
            'facet': 'present|1sg',
            'evidence': 'phrase',
            'tier': 1,
            'surface': 'Ich komme',
            'start': 0,
            'length': 9,
          },
        ],
      },
  };

  Future<void> pump(WidgetTester tester, {required bool linked}) async {
    final env = TestEnv();
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: LessonStep(
            args: SectionArgs('de', 'en'),
            catalog: catalog,
            item: const ContentRef('de', 'sentences', 'S1'),
            record: record(linked: linked),
            review: false,
            answered: false,
            choice: null,
            onFinished: (_, _) {},
          ),
        ),
      ),
      env: env,
    );
    await settle(tester);
    addTearDown(() => closeEnv(tester, env));
  }

  testWidgets('a proved sentence shows its verb chip in the lesson', (
    tester,
  ) async {
    await pump(tester, linked: true);
    expect(
      find.byKey(const Key('learnLessonSentenceVerb_S1_V0116')),
      findsOneWidget,
    );
    expect(find.textContaining('Ich komme'), findsWidgets);
  });

  testWidgets('a sentence proving no cell shows no chip', (tester) async {
    await pump(tester, linked: false);
    expect(
      find.byKey(const Key('learnLessonSentenceVerb_S1_V0116')),
      findsNothing,
    );
    expect(find.textContaining('Ich komme'), findsWidgets);
  });
}
