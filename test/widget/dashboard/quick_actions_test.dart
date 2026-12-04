import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/design_system/components/luminous_glass_card.dart';
import 'package:future_os/features/dashboard/presentation/dashboard_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

const _keys = ['dashActionTask', 'dashActionNote', 'dashActionAgenda', 'dashActionGoal'];

Future<void> _open(WidgetTester tester, String locale, Size size) async {
  final env = TestEnv();
  await pumpScreen(tester, const DashboardScreen(), env: env, localeTag: locale, size: size);
  await settle(tester);
  addTearDown(() => closeEnv(tester, env));
}

/// The label may touch the card's edge (it spans the card width): compare inclusively.
bool _inside(Rect inner, Rect outer) =>
    inner.left >= outer.left - 0.5 &&
    inner.top >= outer.top - 0.5 &&
    inner.right <= outer.right + 0.5 &&
    inner.bottom <= outer.bottom + 0.5;

void main() {
  for (final (locale, size) in [
    ('en', const Size(320, 640)),
    ('en', const Size(412, 915)),
    ('en', const Size(900, 700)),
    ('ar', const Size(360, 740)),
  ]) {
    testWidgets(
      'four luminous action cards, art 720:468, no overflow ($locale ${size.width.toInt()})',
      (tester) async {
        await _open(tester, locale, size);
        expect(tester.takeException(), isNull);
        final rects = <Rect>[];
        for (final k in _keys) {
          final f = find.byKey(Key(k));
          expect(f, findsOneWidget, reason: k);
          expect(
            find.descendant(of: f, matching: find.byType(Image)),
            findsOneWidget,
            reason: '$k shows its illustration',
          );
          final art = tester.getSize(find.descendant(of: f, matching: find.byType(AspectRatio)));
          expect(
            art.width / art.height,
            closeTo(720 / 468, 0.01),
            reason: '$k keeps the art ratio',
          );
          rects.add(tester.getRect(f));
        }
        expect(find.byType(LuminousGlassCard), findsWidgets);
        // 2x2 grid, all cards the same size and inside the screen.
        for (final r in rects) {
          expect(r.width, closeTo(rects[0].width, 0.5));
          expect(r.height, closeTo(rects[0].height, 0.5));
          expect(r.left >= 0 && r.right <= size.width, isTrue);
        }
        expect(rects[0].top, closeTo(rects[1].top, 0.5));
        expect(rects[2].top, greaterThan(rects[0].bottom));
        // RTL: the first card (task) sits on the right in Arabic, on the left otherwise.
        expect(rects[0].center.dx > rects[1].center.dx, locale == 'ar');
      },
    );
  }

  testWidgets('labels stay inside their cards at large font sizes', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(tester, 'en', const Size(320, 1800));
    expect(tester.takeException(), isNull);
    for (final k in _keys) {
      final card = tester.getRect(find.byKey(Key(k)));
      final text = tester.getRect(
        find.descendant(of: find.byKey(Key(k)), matching: find.byType(Text)),
      );
      expect(_inside(text, card), isTrue, reason: k);
    }
  });

  // Longest translated labels (German, Finnish, Indonesian, ...) at the narrowest phone width,
  // also with a large font: nothing may overflow and every label stays inside its card.
  for (final locale in ['de', 'fi', 'id', 'nl', 'es', 'fr', 'hy', 'mn']) {
    testWidgets('long labels fit at 320 px with 1.3x font ($locale)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester, locale, const Size(320, 1800));
      expect(tester.takeException(), isNull);
      for (final k in _keys) {
        final card = tester.getRect(find.byKey(Key(k)));
        final text = tester.getRect(
          find.descendant(of: find.byKey(Key(k)), matching: find.byType(Text)),
        );
        expect(_inside(text, card), isTrue, reason: k);
      }
    });
  }
}
