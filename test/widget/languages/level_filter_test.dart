import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/application/learn_providers.dart';
import 'package:future_os/features/languages/application/level_providers.dart';
import 'package:future_os/features/languages/domain/content_levels.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/domain/record_access.dart';
import 'package:future_os/features/languages/presentation/section_common.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

/// The level chips on a real section screen, in both directions.
///
/// A domain test cannot prove the part that matters most here: that
/// "all" is what a learner lands on, that the library is a chip with a
/// name rather than somewhere content went, and that searching while a
/// level is lit still finds a word from another one.

const _definitions = [
  LevelDefinition(level: 1, key: 'foundation', names: {'ar': 'الأساس', 'en': 'Foundation'}),
  LevelDefinition(level: 2, key: 'building', names: {'ar': 'البناء', 'en': 'Building'}),
  LevelDefinition(level: 3, key: 'expanding', names: {'ar': 'التوسّع', 'en': 'Expanding'}),
  LevelDefinition(level: 4, key: 'mastery', names: {'ar': 'الإتقان', 'en': 'Mastery'}),
  LevelDefinition(level: 5, key: 'advanced', names: {'ar': 'المتقدّم', 'en': 'Advanced'}),
  LevelDefinition(level: 6, key: 'library', names: {'ar': 'المكتبة الموسّعة', 'en': 'Extended library'}),
];

List<Rec> _words() => [
  {'id': 'W1', 'value': 'Wasser'},
  {'id': 'W2', 'value': 'Bahnhof'},
  {'id': 'W3', 'value': 'Verantwortung'},
  {'id': 'W4', 'value': 'Donaudampfschiff'},
];

LevelIndex _index() => LevelIndex.parse([
  for (final (id, level) in [('W1', 1), ('W2', 2), ('W3', 4), ('W4', 6)])
    {
      'section': 'words',
      'id': id,
      'level': level,
      'shelf': level == 6 ? 'library' : 'core',
      'unit': 1,
      'order': 1,
      'basis': 'concept_frequency',
    },
]);

void main() {
  Future<TestEnv> pump(WidgetTester tester, {String locale = 'en', bool levels = true}) async {
    final env = TestEnv();
    await pumpScreen(
      tester,
      SectionList(
        args: SectionArgs('de', 'en'),
        section: ContentSection.words,
        title: 'Words',
        searchText: (r) => r.s('value') ?? '',
        tile: (c, ref, r) => ListTile(key: Key('row_${r['id']}'), title: Text(r.s('value') ?? '')),
      ),
      env: env,
      localeTag: locale,
      overrides: [
        sectionRecordsProvider((code: 'de', file: 'words')).overrideWith((ref) async => _words()),
        levelIndexProvider('de').overrideWith(
          (ref) async => levels ? (index: _index(), definitions: _definitions) : null,
        ),
      ],
    );
    await settle(tester);
    return env;
  }

  testWidgets('all is the landing, and the library is named beside it', (tester) async {
    final env = await pump(tester);
    for (final id in ['W1', 'W2', 'W3', 'W4']) {
      expect(find.byKey(Key('row_$id')), findsOneWidget);
    }
    expect(tester.widget<ChoiceChip>(find.byKey(const Key('learnLevelsAll_words'))).selected, isTrue);
    expect(find.textContaining('Extended library'), findsOneWidget);
    // Levels this section has nothing at get no chip at all.
    expect(find.byKey(const Key('learnLevels_words_3')), findsNothing);
    expect(find.byKey(const Key('learnLevels_words_5')), findsNothing);
    await closeEnv(tester, env);
  });

  testWidgets('a chosen level filters, is saved for the language, and search still sees all', (
    tester,
  ) async {
    final env = await pump(tester);
    await tester.ensureVisible(find.byKey(const Key('learnLevels_words_6')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('learnLevels_words_6')));
    await settle(tester);
    expect(find.byKey(const Key('row_W4')), findsOneWidget);
    expect(find.byKey(const Key('row_W1')), findsNothing);
    await tester.runAsync(() async {
      expect(await env.db.readValue(browseLevelKey('de')), '6');
      expect(await env.db.readValue(browseLevelKey('ja')), isNull);
    });

    // The learner heard a word and does not know its level. A search that
    // answered "no results" because of a chip would be lying.
    await tester.enterText(find.byKey(const Key('learnSearch_words')), 'Wasser');
    await settle(tester);
    expect(find.byKey(const Key('row_W1')), findsOneWidget);
    expect(find.textContaining('Foundation'), findsWidgets, reason: 'the result says where it sits');

    await tester.enterText(find.byKey(const Key('learnSearch_words')), '');
    await settle(tester);
    await tester.ensureVisible(find.byKey(const Key('learnLevelsAll_words')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('learnLevelsAll_words')));
    await settle(tester);
    expect(find.byKey(const Key('row_W1')), findsOneWidget);
    await tester.runAsync(() async {
      expect(await env.db.readValue(browseLevelKey('de')), isNull);
    });
    await closeEnv(tester, env);
  });

  testWidgets('Arabic gets its own names, right to left', (tester) async {
    final env = await pump(tester, locale: 'ar');
    expect(find.textContaining('المكتبة الموسّعة'), findsOneWidget);
    expect(find.textContaining('الأساس'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byKey(const Key('learnLevelsAll_words')))),
      TextDirection.rtl,
    );
    await closeEnv(tester, env);
  });

  testWidgets('a third interface reads its own names and hint, never English', (tester) async {
    final env = await pump(tester, locale: 'ja');
    // The manifest in this test carries only Arabic and English names, so
    // Japanese on the chips can only have come from ARB.
    expect(find.textContaining('拡張ライブラリ'), findsOneWidget);
    expect(find.textContaining('基礎'), findsOneWidget);
    expect(find.textContaining('Extended library'), findsNothing);
    expect(find.textContaining('Foundation'), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('learnLevels_words_6')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('learnLevels_words_6')));
    await settle(tester);
    expect(find.textContaining('いつでも自由に眺めて検索できます'), findsOneWidget);
    await closeEnv(tester, env);
  });

  testWidgets('content downloaded before levels still opens whole', (tester) async {
    final env = await pump(tester, levels: false);
    for (final id in ['W1', 'W2', 'W3', 'W4']) {
      expect(find.byKey(Key('row_$id')), findsOneWidget);
    }
    expect(find.byKey(const Key('learnLevelsAll_words')), findsNothing);
    await closeEnv(tester, env);
  });
}
