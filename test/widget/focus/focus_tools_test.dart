import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/focus/presentation/focus_screen.dart';
import 'package:future_os/features/notifications/application/notification_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../../unit/notifications/fake_notification_service.dart';
import '../widget_helpers.dart';

Future<void> _tap(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.tap(f);
  await settle(tester);
}

String _clock(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('focus-clock'))).data!;

void main() {
  for (final tag in ['en', 'ar']) {
    testWidgets('plus and minus change the length, the heart keeps the setup ($tag)', (
      tester,
    ) async {
      // Tall view: the timer and the tools are both built, no scrolling needed.
      tester.view.physicalSize = const Size(412, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final env = TestEnv();
      await pumpScreen(
        tester,
        const FocusScreen(),
        env: env,
        localeTag: tag,
        overrides: [notificationServiceProvider.overrideWithValue(FakeNotificationService())],
      );
      await settle(tester);
      expect(_clock(tester), '25:00');

      await _tap(tester, 'focusPlus');
      expect(_clock(tester), '30:00');
      await _tap(tester, 'focusMinus');
      await _tap(tester, 'focusMinus');
      expect(_clock(tester), '20:00');

      // Nothing saved yet: no list button. The heart saves this setup.
      expect(find.byKey(const Key('focusSavedPlans')), findsNothing);
      await _tap(tester, 'focusHeart');
      expect(find.byKey(const Key('focusSavedPlans')), findsOneWidget);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

      // Change the length, then use the saved plan again from the list.
      await _tap(tester, 'focusPlus');
      await _tap(tester, 'focusPlus');
      expect(_clock(tester), '30:00');
      await _tap(tester, 'focusSavedPlans');
      await tester.tap(find.byKey(const Key('focusPlan_pomodoro:20')));
      await settle(tester);
      expect(_clock(tester), '20:00');

      // The heart again forgets it.
      await _tap(tester, 'focusHeart');
      expect(find.byKey(const Key('focusSavedPlans')), findsNothing);
      await closeEnv(tester, env);
    });
  }

  testWidgets('plus and minus change a running timer', (tester) async {
    tester.view.physicalSize = const Size(412, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final env = TestEnv();
    await pumpScreen(
      tester,
      const FocusScreen(),
      env: env,
      overrides: [notificationServiceProvider.overrideWithValue(FakeNotificationService())],
    );
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('focus-start')));
    await settle(tester);
    expect(_clock(tester), '25:00');
    await _tap(tester, 'focusPlus');
    expect(_clock(tester), '30:00');
    await _tap(tester, 'focusMinus');
    await _tap(tester, 'focusMinus');
    expect(_clock(tester), '20:00');
    await closeEnv(tester, env);
  });

  testWidgets('settings opens the time sheet, reset and skip sit beside Start', (tester) async {
    tester.view.physicalSize = const Size(412, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final env = TestEnv();
    await pumpScreen(
      tester,
      const FocusScreen(),
      env: env,
      overrides: [notificationServiceProvider.overrideWithValue(FakeNotificationService())],
    );
    await settle(tester);

    // Nothing to skip or reset before the first start.
    expect(
      tester
          .widget<OutlinedButton>(
            find.descendant(
              of: find.byKey(const ValueKey('focus-skip')),
              matching: find.byType(OutlinedButton),
            ),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.descendant(
              of: find.byKey(const ValueKey('focus-reset')),
              matching: find.byType(OutlinedButton),
            ),
          )
          .onPressed,
      isNull,
    );

    await _tap(tester, 'focusSettings');
    expect(find.byKey(const Key('focusMinutesSlider')), findsOneWidget);
    await tester.tapAt(const Offset(200, 20)); // the scrim closes the sheet
    await settle(tester);

    // Running: Pause and Stop. Paused: Skip, Resume and Reset beside each other.
    await tester.tap(find.byKey(const ValueKey('focus-start')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('focus-pause')));
    await settle(tester);
    expect(find.byKey(const ValueKey('focus-resume')), findsOneWidget);
    expect(find.byKey(const ValueKey('focus-skip')), findsOneWidget);
    expect(find.byKey(const ValueKey('focus-stop')), findsOneWidget); // the Reset button
    await closeEnv(tester, env);
  });
}
