import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/dashboard/presentation/dashboard_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

void main() {
  testWidgets('home shows the five banners: calendar, goals, notes, habits, sounds', (
    tester,
  ) async {
    final env = TestEnv();
    await pumpScreen(tester, const DashboardScreen(), env: env);
    await settle(tester);
    const keys = [
      'homeBannerCalendar',
      'homeBannerGoals',
      'homeBannerNotes',
      'homeBannerHabits',
      'homeBannerSounds',
    ];
    for (final k in keys) {
      final f = find.byKey(Key(k), skipOffstage: false);
      expect(f, findsOneWidget, reason: k);
      await tester.scrollUntilVisible(f, 300);
    }
    expect(tester.takeException(), isNull);
    await env.dispose();
  });
}
