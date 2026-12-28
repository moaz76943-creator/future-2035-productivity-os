import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/presentation/handwriting_board.dart';
import 'package:future_os/features/languages/presentation/letters_screen.dart';
import 'package:future_os/features/languages/presentation/section_common.dart';
import 'package:material_ui/material_ui.dart';

import '../widget_helpers.dart';

/// The tracing board on a real letter page body: it appears for a
/// non-Latin grapheme, accepts a finger stroke, undoes and clears it,
/// and checking reports coverage and stray percents. It never claims
/// to recognise the letter, so no test here asks it to.
void main() {
  Future<void> pumpBoard(WidgetTester tester) async {
    await pumpScreen(
      tester,
      const Scaffold(
        body: SingleChildScrollView(
          child: HandwritingBoard(grapheme: 'あ', tag: 'ja'),
        ),
      ),
    );
    await tester.pump();
  }

  bool enabled(WidgetTester tester, String key) {
    final button = tester.widget(find.byKey(Key(key)));
    return switch (button) {
      IconButton b => b.onPressed != null,
      FilledButton b => b.onPressed != null,
      _ => false,
    };
  }

  testWidgets('buttons wake with ink, undo and clear put them back to sleep',
      (tester) async {
    await pumpBoard(tester);
    expect(find.byKey(const Key('handwritingBoard')), findsOneWidget);
    expect(enabled(tester, 'handwritingUndo'), isFalse);
    expect(enabled(tester, 'handwritingClear'), isFalse);
    expect(enabled(tester, 'handwritingCheck'), isFalse);

    final board = find.byKey(const Key('handwritingBoard'));
    await tester.drag(board, const Offset(120, 40));
    await tester.pump();
    expect(enabled(tester, 'handwritingUndo'), isTrue);
    expect(enabled(tester, 'handwritingCheck'), isTrue);

    await tester.tap(find.byKey(const Key('handwritingUndo')));
    await tester.pump();
    expect(enabled(tester, 'handwritingUndo'), isFalse);

    await tester.drag(board, const Offset(80, 80));
    await tester.pump();
    await tester.tap(find.byKey(const Key('handwritingClear')));
    await tester.pump();
    expect(enabled(tester, 'handwritingClear'), isFalse);
    expect(find.byKey(const Key('handwritingCoverage')), findsNothing);
  });

  testWidgets('checking a traced stroke reports coverage and stray',
      (tester) async {
    await pumpBoard(tester);
    final board = find.byKey(const Key('handwritingBoard'));
    final centre = tester.getCenter(board);
    final gesture = await tester.startGesture(centre - const Offset(90, 0));
    await gesture.moveBy(const Offset(60, 10));
    await gesture.moveBy(const Offset(60, -10));
    await gesture.moveBy(const Offset(60, 10));
    await gesture.up();
    await tester.pump();

    await tester.tap(find.byKey(const Key('handwritingCheck')));
    // Rasterising the ghost is real engine work, not fake-async timers.
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    expect(find.byKey(const Key('handwritingCoverage')), findsOneWidget);
    expect(find.byKey(const Key('handwritingStray')), findsOneWidget);
  });

  testWidgets('the letter page offers the board only where it belongs',
      (tester) async {
    Future<int> boardsFor(
      Map<String, dynamic> record,
      String content,
      String back, {
      required bool trace,
    }) async {
      late List<Widget> body;
      await pumpScreen(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) {
              body = letterBody(
                context,
                SectionArgs(content, back),
                record,
                trace: trace,
              );
              return SingleChildScrollView(
                child: Column(children: body),
              );
            },
          ),
        ),
      );
      await tester.pump();
      return find.byType(HandwritingBoard).evaluate().length;
    }

    // Cyrillic letter on its page: board.
    expect(
      await boardsFor(
        {'grapheme': 'Ж', 'script_name': 'Cyrl'},
        'ru',
        'en',
        trace: true,
      ),
      1,
    );
    // The same letter inside a lesson step: no board.
    expect(
      await boardsFor(
        {'grapheme': 'Ж', 'script_name': 'Cyrl'},
        'ru',
        'en',
        trace: false,
      ),
      0,
    );
    // A Latin letter never gets one, and neither does a rule card.
    expect(
      await boardsFor(
        {'grapheme': 'A', 'script_name': 'Latn'},
        'en',
        'en',
        trace: true,
      ),
      0,
    );
    expect(
      await boardsFor(
        {'script_name': 'Cyrl', 'title_en': 'How it works'},
        'ru',
        'en',
        trace: true,
      ),
      0,
    );
  });
}
