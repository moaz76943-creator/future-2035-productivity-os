import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/design_system/app_theme.dart';
import 'package:future_os/core/widgets/deep_focus_glass.dart';
import 'package:material_ui/material_ui.dart';

/// The chips inside a module page, in both states.
///
/// This exists because a screenshot caught what the widget tests could
/// not: the teal scope put a `WidgetStateTextStyle` in the chip theme,
/// the chip never resolved it, and every unselected chip on a module
/// page drew its label with no font and no colour. The text was still
/// in the tree, so `find.text` was happy, while a person saw white
/// boxes on a pale pill. The assertion therefore reads the style the
/// label actually rendered with.
void main() {
  testWidgets('an unselected chip keeps the theme font and ink', (tester) async {
    final theme = AppTheme.build(brightness: Brightness.light, locale: const Locale('en'));
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: DeepFocusTealScope(
          child: Scaffold(
            body: Row(
              children: [
                ChoiceChip(
                  key: const Key('idle'),
                  label: const Text('Foundation'),
                  selected: false,
                  onSelected: (_) {},
                ),
                ChoiceChip(
                  key: const Key('lit'),
                  label: const Text('Library'),
                  selected: true,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    TextStyle rendered(String key) {
      final text = find.descendant(of: find.byKey(Key(key)), matching: find.byType(RichText));
      return tester.widget<RichText>(text.first).text.style!;
    }

    final idle = rendered('idle');
    expect(idle.fontFamily, theme.textTheme.labelLarge!.fontFamily);
    expect(idle.fontFamily, isNotNull);
    expect(idle.color, theme.textTheme.labelLarge!.color);
    expect(idle.color, isNot(Colors.white), reason: 'white on a pale pill is invisible');

    final lit = rendered('lit');
    expect(lit.fontFamily, isNotNull);
    expect(lit.color, Colors.white, reason: 'the selected pill is teal');
  });
}
