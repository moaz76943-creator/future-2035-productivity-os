import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/record_access.dart';
import 'package:future_os/features/languages/presentation/self_check_panel.dart';
import 'package:future_os/features/languages/presentation/word_order_tiles.dart';
import 'package:material_ui/material_ui.dart';

import '../widget_helpers.dart';

/// Word order on screen, where the direction and the mercy either happen or
/// do not. The arithmetic behind the tray is in
/// `test/unit/languages/word_order_dialects_test.dart`; this file is about
/// what a learner can see and tap.
void main() {
  Widget tiles(Rec prompt, Rec answer, String tag, {void Function(bool, String)? onChecked}) =>
      Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: WordOrderTiles(
            prompt: prompt,
            answer: answer,
            tag: tag,
            locked: false,
            onChecked: onChecked ?? (_, _) {},
          ),
        ),
      );

  const german = (
    prompt: <String, dynamic>{
      'fixed_first_tile': 'Sie',
      'final_punctuation': '.',
      'tiles': ['anrufen', 'Sie', 'uns', 'sagten,', 'würden', 'dass', 'Sie'],
    },
    answer: <String, dynamic>{
      'text': 'Sie sagten, dass Sie uns anrufen würden.',
      'tiles': ['Sie', 'sagten,', 'dass', 'Sie', 'uns', 'anrufen', 'würden'],
    },
  );

  testWidgets('the given tile is locked and its twin stays in the tray', (tester) async {
    await pumpScreen(tester, tiles(german.prompt, german.answer, 'de'));
    expect(find.byKey(const Key('learnTileGiven')), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    // Two "Sie" on screen: one given, one still to place.
    expect(find.text('Sie'), findsNWidgets(2));
    expect(find.byKey(const Key('learnTilePunctuation')), findsOneWidget);
    // Nothing to delete on the given tile, because it was not chosen.
    expect(tester.widget<Chip>(find.byKey(const Key('learnTileGiven'))).onDeleted, isNull);
  });

  testWidgets('nothing is checked until the tray is empty and the button is pressed', (
    tester,
  ) async {
    final checked = <(bool, String)>[];
    await pumpScreen(
      tester,
      tiles(
        {
          'fixed_first_tile': 'Ich',
          'final_punctuation': '.',
          'tiles': ['hier', 'Ich', 'wohne'],
        },
        {
          'text': 'Ich wohne hier.',
          'tiles': ['Ich', 'wohne', 'hier'],
        },
        'de',
        onChecked: (m, y) => checked.add((m, y)),
      ),
    );
    FilledButton check() => tester.widget<FilledButton>(find.byKey(const Key('learnTileCheck')));
    expect(check().onPressed, isNull);

    // A second correct-looking order must not be refused at the first tile.
    await tester.tap(find.text('hier'));
    await tester.pump();
    expect(checked, isEmpty);
    expect(check().onPressed, isNull);

    await tester.tap(find.text('wohne'));
    await tester.pump();
    expect(checked, isEmpty);
    await tester.tap(find.byKey(const Key('learnTileCheck')));
    await tester.pump();
    expect(checked, [(false, 'Ich hier wohne.')]);
  });

  testWidgets('a placed tile can go back before the check', (tester) async {
    await pumpScreen(tester, tiles(german.prompt, german.answer, 'de'));
    await tester.tap(find.text('uns'));
    await tester.pump();
    expect(find.byKey(const Key('learnTilePlaced_0')), findsOneWidget);
    tester.widget<InputChip>(find.byKey(const Key('learnTilePlaced_0'))).onDeleted!();
    await tester.pump();
    expect(find.byKey(const Key('learnTilePlaced_0')), findsNothing);
    expect(find.text('uns'), findsOneWidget);
  });

  testWidgets('Arabic starts at the right, whatever the interface does', (tester) async {
    await pumpScreen(
      tester,
      tiles(
        {
          'fixed_first_tile': 'ينام',
          'final_punctuation': '.',
          'tiles': ['في', 'ينام', 'سريره', 'الطفل'],
        },
        {
          'text': 'ينام الطفل في سريره.',
          'tiles': ['ينام', 'الطفل', 'في', 'سريره'],
        },
        'ar',
      ),
      // A German interface showing Arabic material: the sentence keeps its
      // own direction and the buttons keep theirs.
      localeTag: 'de',
    );
    final given = tester.getCenter(find.byKey(const Key('learnTileGiven')));
    final mark = tester.getCenter(find.byKey(const Key('learnTilePunctuation')));
    expect(given.dx, greaterThan(mark.dx));
    expect(
      Directionality.of(tester.element(find.byKey(const Key('learnTileGiven')))),
      TextDirection.rtl,
    );
  });

  testWidgets('Shahmukhi is right to left and Gurmukhi is not', (tester) async {
    Rec prompt(String tile) => {
      'fixed_first_tile': tile,
      'tiles': [tile, 'x'],
    };
    final answer = <String, dynamic>{
      'tiles': ['x'],
    };
    await pumpScreen(tester, tiles(prompt('میں'), answer, 'pa-Arab-PK'));
    expect(
      Directionality.of(tester.element(find.byKey(const Key('learnTileGiven')))),
      TextDirection.rtl,
    );
    await pumpScreen(tester, tiles(prompt('ਮੈਂ'), answer, 'pa'));
    expect(
      Directionality.of(tester.element(find.byKey(const Key('learnTileGiven')))),
      TextDirection.ltr,
    );
  });

  testWidgets('a mismatch panel says no verdict and offers both buttons', (tester) async {
    var continued = 0;
    var owned = 0;
    await pumpScreen(
      tester,
      Scaffold(
        body: SelfCheckPanel(
          yours: 'Ich hier wohne.',
          original: 'Ich wohne hier.',
          tag: 'de',
          note: 'Your order may also be correct.',
          onContinue: () => continued++,
          onIWasWrong: () => owned++,
        ),
      ),
    );
    expect(find.text('Ich hier wohne.'), findsOneWidget);
    expect(find.text('Ich wohne hier.'), findsOneWidget);
    // No cross, and no tile picked out: we do not know which position, if
    // any, broke a rule.
    expect(find.byIcon(Icons.close_rounded), findsNothing);
    expect(find.text('Not quite'), findsNothing);

    await tester.tap(find.byKey(const Key('learnSelfCheckContinue')));
    await tester.pump();
    expect((continued, owned), (1, 0));
    await tester.tap(find.byKey(const Key('learnSelfCheckIWasWrong')));
    await tester.pump();
    expect((continued, owned), (1, 1));
  });
}
