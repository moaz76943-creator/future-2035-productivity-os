import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/providers/core_providers.dart';
import 'package:future_os/features/focus/application/focus_controller.dart';
import 'package:future_os/features/focus/application/focus_draft.dart';
import 'package:future_os/features/focus/application/focus_plans.dart';
import 'package:future_os/features/focus/domain/focus_timer_state.dart';
import 'package:future_os/features/notifications/application/notification_providers.dart';
import 'package:future_os/features/notifications/domain/notification_ids.dart';
import 'package:future_os/features/settings/application/settings_providers.dart';
import 'package:future_os/features/settings/data/settings_repository.dart';

import '../../helpers.dart';
import '../notifications/fake_notification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TestEnv env;
  late FakeNotificationService notifications;

  setUp(() {
    env = TestEnv();
    notifications = FakeNotificationService();
  });
  tearDown(() => env.dispose());

  ProviderContainer launch() {
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(env.db),
        clockProvider.overrideWithValue(env.clock),
        notificationServiceProvider.overrideWithValue(notifications),
        initialSettingsProvider.overrideWithValue(const AppSettings()),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('plans decode tolerantly and drop junk', () {
    final p = FocusPlans.fromJson({
      'saved': [
        {'mode': 'pomodoro', 'minutes': 50},
        {'mode': 'pomodoro', 'minutes': 50},
        {'mode': 'nope', 'minutes': 5},
        {'mode': 'countdown', 'minutes': -3},
        'junk',
      ],
      'default': 'countdown:10',
    });
    expect([for (final s in p.saved) s.id], ['pomodoro:50']);
    expect(p.defaultId, isNull); // points at a plan that is not saved
  });

  test('the heart saves a plan as the default, a second tap forgets it', () async {
    final c = launch();
    c.listen(focusPlansProvider, (_, _) {});
    await c.read(focusPlansProvider.future);
    final n = c.read(focusPlansProvider.notifier);
    const a = FocusPlan(FocusMode.pomodoro, 50);
    const b = FocusPlan(FocusMode.countdown, 10);

    expect(await n.toggleDefault(a), isTrue);
    expect(await n.toggleDefault(b), isTrue);
    var s = c.read(focusPlansProvider).value!;
    expect(s.saved.length, 2);
    expect(s.defaultPlan!.id, b.id);

    await n.setDefault(a);
    expect(c.read(focusPlansProvider).value!.defaultPlan!.id, a.id);
    await n.setDefault(a); // the same one again clears the mark but keeps the plan
    s = c.read(focusPlansProvider).value!;
    expect(s.defaultId, isNull);
    expect(s.saved.length, 2);

    await n.setDefault(a);
    expect(await n.toggleDefault(a), isFalse); // heart on the default: removed
    expect(c.read(focusPlansProvider).value!.contains(a), isFalse);
    await n.remove(b);
    expect(c.read(focusPlansProvider).value!.saved, isEmpty);
  });

  test('undo puts a removed plan back in place, default mark included', () async {
    final c = launch();
    c.listen(focusPlansProvider, (_, _) {});
    await c.read(focusPlansProvider.future);
    final n = c.read(focusPlansProvider.notifier);
    const a = FocusPlan(FocusMode.pomodoro, 50);
    const b = FocusPlan(FocusMode.countdown, 10);
    await n.toggleDefault(a);
    await n.toggleDefault(b); // saved [a, b], default b

    await n.remove(b);
    var s = c.read(focusPlansProvider).value!;
    expect([for (final p in s.saved) p.id], [a.id]);
    expect(s.defaultId, isNull);

    await n.restore(b, index: 1, wasDefault: true);
    s = c.read(focusPlansProvider).value!;
    expect([for (final p in s.saved) p.id], [a.id, b.id]);
    expect(s.defaultId, b.id);

    // Restoring a plan that is already saved changes nothing, and a stale
    // index is clamped instead of throwing.
    await n.restore(b, index: 9, wasDefault: false);
    await n.remove(a);
    await n.restore(a, index: 9, wasDefault: false);
    s = c.read(focusPlansProvider).value!;
    expect([for (final p in s.saved) p.id], [b.id, a.id]);
    expect(s.defaultId, b.id); // a was not the default, the mark stays on b
  });

  test('the default plan opens by itself after a restart', () async {
    var c = launch();
    c.listen(focusPlansProvider, (_, _) {});
    await c.read(focusPlansProvider.future);
    await c
        .read(focusPlansProvider.notifier)
        .toggleDefault(const FocusPlan(FocusMode.countdown, 45));
    c.dispose();

    c = launch();
    c.listen(focusDraftProvider, (_, _) {});
    c.read(focusDraftProvider);
    await c.read(focusPlansProvider.future);
    await Future<void>.delayed(Duration.zero);
    final d = c.read(focusDraftProvider);
    expect(d.mode, FocusMode.countdown);
    expect(d.countdownMinutes, 45);
  });

  test('a pomodoro default sets the focus length', () async {
    var c = launch();
    c.listen(focusPlansProvider, (_, _) {});
    await c.read(focusPlansProvider.future);
    await c
        .read(focusPlansProvider.notifier)
        .toggleDefault(const FocusPlan(FocusMode.pomodoro, 50));
    c.dispose();

    c = launch();
    c.listen(focusDraftProvider, (_, _) {});
    c.read(focusDraftProvider);
    await c.read(focusPlansProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(c.read(focusDraftProvider).mode, FocusMode.pomodoro);
    expect(c.read(settingsProvider).workMinutes, 50);
  });

  test('plus and minus change a running timer and its end alert', () async {
    final c = launch();
    c.listen(focusControllerProvider, (_, _) {});
    final ctrl = c.read(focusControllerProvider.notifier);
    await ctrl.restored;
    await ctrl.start(mode: FocusMode.countdown, countdownMinutes: 10);
    final start = env.clock.nowUtc();

    await ctrl.adjustPlanned(5);
    expect(c.read(focusControllerProvider).active!.plannedSeconds, 15 * 60);
    expect(
      notifications.scheduled[NotificationIds.focus]!.at,
      start.add(const Duration(minutes: 15)),
    );

    env.clock.advance(const Duration(minutes: 12));
    await ctrl.adjustPlanned(-5); // would end in the past: stops one minute after "now"
    expect(c.read(focusControllerProvider).active!.plannedSeconds, 13 * 60);
    expect(
      notifications.scheduled[NotificationIds.focus]!.at,
      env.clock.nowUtc().add(const Duration(minutes: 1)),
    );
  });

  test('a timer without a target ignores plus and minus', () async {
    final c = launch();
    c.listen(focusControllerProvider, (_, _) {});
    final ctrl = c.read(focusControllerProvider.notifier);
    await ctrl.restored;
    await ctrl.start(mode: FocusMode.countUp);
    await ctrl.adjustPlanned(5);
    expect(c.read(focusControllerProvider).active!.plannedSeconds, isNull);
  });
}
