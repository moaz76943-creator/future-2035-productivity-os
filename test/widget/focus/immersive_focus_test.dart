import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/app/shell/banner_slot.dart';
import 'package:future_os/core/platform/focus_tools.dart';
import 'package:future_os/features/focus/application/focus_draft.dart';
import 'package:future_os/features/focus/domain/focus_timer_state.dart';
import 'package:future_os/features/focus/presentation/immersive_focus_screen.dart';
import 'package:future_os/features/notifications/application/notification_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../unit/notifications/fake_notification_service.dart';
import '../widget_helpers.dart';

void main() {
  testWidgets('the full-screen timer keeps the screen awake and plays/pauses', (tester) async {
    final tools = MemoryFocusTools();
    await pumpScreen(
      tester,
      const ImmersiveFocusScreen(),
      overrides: [
        focusToolsProvider.overrideWithValue(tools),
        notificationServiceProvider.overrideWithValue(FakeNotificationService()),
      ],
    );
    await settle(tester);
    expect(tools.awake, [true]);
    expect(tester.widget<Text>(find.byKey(const Key('immersiveClock'))).data, '25:00');
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    await tester.tap(find.byKey(const Key('immersivePlay')));
    await settle(tester);
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(tools.awake.last, false);
  });

  testWidgets('it has no banner of its own (the app-wide one sits under it), and no flip hint', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ImmersiveFocusScreen(),
      overrides: [
        focusToolsProvider.overrideWithValue(MemoryFocusTools()),
        notificationServiceProvider.overrideWithValue(FakeNotificationService()),
      ],
    );
    await settle(tester);
    expect(find.byType(BannerSlot), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('uses the chosen timer', (tester) async {
    await pumpScreen(
      tester,
      const ImmersiveFocusScreen(),
      overrides: [
        focusToolsProvider.overrideWithValue(MemoryFocusTools()),
        notificationServiceProvider.overrideWithValue(FakeNotificationService()),
      ],
    );
    await settle(tester);
    final c = ProviderScope.containerOf(tester.element(find.byType(ImmersiveFocusScreen)));
    c.read(focusDraftProvider.notifier)
      ..setMode(FocusMode.countdown)
      ..setMinutes(10);
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('immersiveClock'))).data, '10:00');
    expect(find.byKey(const Key('immersiveRing')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
