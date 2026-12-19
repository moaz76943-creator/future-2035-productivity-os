import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:future_os/core/design_system/app_theme.dart';
import 'package:future_os/core/design_system/components/luminous_glass_card.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

Widget _host(Widget child, TextDirection dir) => MaterialApp(
  theme: AppTheme.build(brightness: Brightness.light, locale: const Locale('en')),
  home: Directionality(
    textDirection: dir,
    child: Scaffold(
      backgroundColor: const Color(0xFFDDEEF5),
      body: Center(child: SizedBox(width: 320, child: child)),
    ),
  ),
);

void main() {
  group('LuminousChoiceChip contrast', () {
    test('unselected ink on frosted white is >= 4.5:1', () {
      final surface = Color.alphaBlend(ChipInk.unselectedSurface, const Color(0xFFDDEEF5));
      expect(_contrast(ChipInk.ink, surface), greaterThanOrEqualTo(4.5));
    });

    test('selected white on both gradient stops is >= 4.5:1', () {
      expect(_contrast(ChipInk.onSelected, ChipInk.selectedFrom), greaterThanOrEqualTo(4.5));
      expect(_contrast(ChipInk.onSelected, ChipInk.selectedTo), greaterThanOrEqualTo(4.5));
    });
  });

  for (final dir in TextDirection.values) {
    group('render $dir', () {
      testWidgets('chips show readable label colors', (tester) async {
        await tester.pumpWidget(
          _host(
            Row(
              children: [
                LuminousChoiceChip(label: const Text('Off'), selected: false, onSelected: (_) {}),
                LuminousChoiceChip(label: const Text('On'), selected: true, onSelected: (_) {}),
              ],
            ),
            dir,
          ),
        );
        final off = tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Off'));
        final on = tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'On'));
        expect(off.labelStyle?.color, ChipInk.ink);
        expect(on.labelStyle?.color, ChipInk.onSelected);
        expect(on.labelStyle?.fontWeight, FontWeight.w700);
        expect(tester.takeException(), isNull);
      });

      testWidgets('glass card renders without overflow', (tester) async {
        await tester.pumpWidget(
          _host(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LuminousGlassCard(
                  accentColor: const Color(0xFF0D7A7E),
                  onTap: () {},
                  child: const Text('Review card with a fairly long label to wrap safely'),
                ),
                const LuminousGlassCard(selected: true, child: Text('Selected')),
                const LuminousGlassCard(muted: true, child: Text('Muted')),
              ],
            ),
            dir,
          ),
        );
        expect(find.byType(LuminousGlassCard), findsNWidgets(3));
        expect(tester.takeException(), isNull);
      });
    });
  }
}
