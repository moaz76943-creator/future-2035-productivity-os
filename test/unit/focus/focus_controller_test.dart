import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/providers/core_providers.dart';
import 'package:future_os/features/focus/application/focus_controller.dart';
import 'package:future_os/features/focus/application/focus_providers.dart';
import 'package:future_os/features/focus/data/focus_repository.dart';
import 'package:future_os/features/focus/domain/focus_engine.dart';
import 'package:future_os/features/focus/domain/focus_timer_state.dart';
import 'package:future_os/features/notifications/application/notification_providers.dart';
import 'package:future_os/features/notifications/domain/notification_ids.dart';
import 'package:future_os/features/settings/application/settings_providers.dart';
import 'package:future_os/features/settings/data/settings_repository.dart';
import 'package:future_os/features/tasks/data/tasks_repository.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart' show Locale;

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

  /// A fresh container over the same database simulates an app restart.
  Future<ProviderContainer> launch({AppSettings settings = const AppSettings()}) async {
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(env.db),
        clockProvider.overrideWithValue(env.clock),
        notificationServiceProvider.overrideWithValue(notifications),
        initialSettingsProvider.overrideWithValue(settings),
      ],
    );
    c.read(focusControllerProvider);
    await c.read(focusControllerProvider.notifier).restored;
    return c;
  }

  Future<int> rows() async => (await env.db.select(env.db.focusSessions).get()).length;

  test('pause and resume survive a restart with exact elapsed time', () async {
    var c = await launch();
    var ctrl = c.read(focusControllerProvider.notifier);
    await ctrl.start(mode: FocusMode.pomodoro);
    expect(
      notifications.scheduled[NotificationIds.focus]!.at,
      env.clock.nowUtc().add(const Duration(minutes: 25)),
    );

    env.clock.advance(const Duration(minutes: 5));
    await ctrl.pause();
    expect(notifications.scheduled, isNot(contains(NotificationIds.focus)));
    c.dispose();

    // Closed for an hour while paused.
    env.clock.advance(const Duration(hours: 1));
    c = await launch();
    ctrl = c.read(focusControllerProvider.notifier);
    var s = c.read(focusControllerProvider);
    expect(s.notice, FocusNotice.recovered);
    expect(s.active!.status, FocusStatus.paused);
    expect(s.active!.elapsed(env.clock.nowUtc()), const Duration(minutes: 5));

    await ctrl.resume();
    expect(
      notifications.scheduled[NotificationIds.focus]!.at,
      env.clock.nowUtc().add(const Duration(minutes: 20)),
    );
    env.clock.advance(const Duration(minutes: 3));
    s = c.read(focusControllerProvider);
    expect(s.active!.elapsed(env.clock.nowUtc()), const Duration(minutes: 8));
    expect(await rows(), 0);
    c.dispose();
  });

  test('completion while away is recorded once at the completion moment', () async {
    var c = await launch();
    final t0 = env.clock.nowUtc();
    await c
        .read(focusControllerProvider.notifier)
        .start(mode: FocusMode.countdown, countdownMinutes: 25);
    c.dispose();

    env.clock.advance(const Duration(hours: 2));
    c = await launch();
    final s = c.read(focusControllerProvider);
    expect(s.notice, FocusNotice.completedWhileAway);
    expect(s.active, isNull);
    expect(s.justFinished, isNull, reason: 'no note prompt for away completions');

    final history = await c.read(focusRepositoryProvider).watchHistory().first;
    expect(history, hasLength(1));
    expect(history.single.activeSeconds, 25 * 60);
    expect(history.single.outcome, 'completed');
    expect(history.single.endedAt.toUtc(), t0.add(const Duration(minutes: 25)));

    // Repeated checks and another restart never duplicate the record.
    final ctrl = c.read(focusControllerProvider.notifier);
    await Future.wait([ctrl.checkCompletion(), ctrl.checkCompletion(), ctrl.onAppResumed()]);
    c.dispose();
    c = await launch();
    expect(await rows(), 1);
    expect(c.read(focusControllerProvider).active, isNull);
    c.dispose();
  });

  test('concurrent completion checks in the foreground record one session', () async {
    final c = await launch();
    final ctrl = c.read(focusControllerProvider.notifier);
    await ctrl.start(mode: FocusMode.countdown, countdownMinutes: 10);
    env.clock.advance(const Duration(minutes: 10, seconds: 3));
    await Future.wait([ctrl.checkCompletion(), ctrl.checkCompletion(), ctrl.pause()]);
    expect(await rows(), 1);
    final s = c.read(focusControllerProvider);
    expect(s.justFinished!.outcome, SessionOutcome.completed);
    expect(s.justFinished!.activeSeconds, 600);
    expect(notifications.scheduled, isNot(contains(NotificationIds.focus)));
    c.dispose();
  });

  test('auto-started breaks are reconstructed from the completion moment', () async {
    const settings = AppSettings(autoStartBreaks: true);
    var c = await launch(settings: settings);
    await c.read(focusControllerProvider.notifier).start(mode: FocusMode.pomodoro);
    c.dispose();

    env.clock.advance(const Duration(minutes: 27));
    c = await launch(settings: settings);
    final s = c.read(focusControllerProvider);
    expect(s.notice, FocusNotice.completedWhileAway);
    expect(s.active!.phase, FocusPhase.shortBreak);
    expect(s.active!.elapsed(env.clock.nowUtc()), const Duration(minutes: 2));
    expect(s.active!.completedWorkCycles, 1);
    expect(await rows(), 1);
    // Break end alert at 25 + 5 minutes after start.
    expect(
      notifications.scheduled[NotificationIds.focus]!.at,
      env.clock.nowUtc().add(const Duration(minutes: 3)),
    );
    c.dispose();

    // The break also ended while away: both recorded, focus is up next.
    env.clock.advance(const Duration(minutes: 10));
    c = await launch(settings: settings);
    final s2 = c.read(focusControllerProvider);
    expect(s2.active, isNull);
    expect(s2.pending!.phase, FocusPhase.work);
    expect(s2.pending!.cycles, 1);
    expect(await rows(), 2);
    c.dispose();
  });

  test('without auto-start the break waits and can be skipped', () async {
    final c = await launch();
    final ctrl = c.read(focusControllerProvider.notifier);
    await ctrl.start(mode: FocusMode.pomodoro);
    env.clock.advance(const Duration(minutes: 25));
    await ctrl.checkCompletion();
    var s = c.read(focusControllerProvider);
    expect(s.active, isNull);
    expect(s.pending!.phase, FocusPhase.shortBreak);

    await ctrl.skipBreak();
    s = c.read(focusControllerProvider);
    expect(s.active!.phase, FocusPhase.work);
    expect(s.active!.completedWorkCycles, 1);
    expect(await rows(), 1, reason: 'skipped breaks are not recorded');
    c.dispose();
  });

  test('stop saves as interrupted or discards', () async {
    final c = await launch();
    final ctrl = c.read(focusControllerProvider.notifier);
    await ctrl.start(mode: FocusMode.pomodoro);
    env.clock.advance(const Duration(minutes: 7));
    final f = await ctrl.stop(save: true);
    expect(f!.outcome, SessionOutcome.interrupted);
    expect(f.activeSeconds, 420);
    expect(await rows(), 1);

    await ctrl.start(mode: FocusMode.countUp);
    env.clock.advance(const Duration(minutes: 3));
    expect(await ctrl.stop(save: false), isNull);
    expect(await rows(), 1);
    expect(await c.read(focusRepositoryProvider).loadActive(), isNull);
    expect(notifications.scheduled, isEmpty);
    c.dispose();
  });

  test('linked task is stored with the session', () async {
    final t = env.clock.now();
    await env.db
        .into(env.db.tasks)
        .insert(TasksCompanion.insert(createdAt: t, updatedAt: t, id: 'task-1', title: 'Write'));
    final c = await launch();
    final ctrl = c.read(focusControllerProvider.notifier);
    await ctrl.linkTask('task-1');
    await ctrl.start(mode: FocusMode.open);
    expect(c.read(focusControllerProvider).active!.taskId, 'task-1');
    env.clock.advance(const Duration(minutes: 30));
    final f = await ctrl.stop(save: true);
    expect(f!.taskId, 'task-1');
    expect(f.outcome, SessionOutcome.completed);
    c.dispose();
  });

  test('failed focus alert scheduling does not stop the timer and retries', () async {
    notifications.scheduleSucceeds = false;
    final c = await launch();
    final ctrl = c.read(focusControllerProvider.notifier);
    await ctrl.start(mode: FocusMode.pomodoro);
    expect(c.read(focusControllerProvider).active!.isRunning, isTrue);
    expect(notifications.scheduled, isNot(contains(NotificationIds.focus)));

    notifications.scheduleSucceeds = true;
    await ctrl.pause();
    await ctrl.resume();
    expect(notifications.scheduled, contains(NotificationIds.focus));
    c.dispose();
  });

  test('focus alert is localized and respects the notifications setting', () async {
    var c = await launch(settings: const AppSettings(localeTag: 'ar'));
    await c.read(focusControllerProvider.notifier).start(mode: FocusMode.pomodoro);
    final ar = lookupAppLocalizations(const Locale('ar'));
    final n = notifications.scheduled[NotificationIds.focus]!;
    expect(n.title, ar.notifFocusDoneTitle);
    expect(n.body, ar.notifFocusDoneBody);
    await c.read(settingsProvider.notifier).update((s) => s.copyWith(notificationsEnabled: false));
    await c.read(focusControllerProvider.notifier).pause();
    await c.read(focusControllerProvider.notifier).resume();
    expect(notifications.scheduled, isNot(contains(NotificationIds.focus)));
    c.dispose();

    c = await launch();
    await c.read(focusControllerProvider.notifier).stop(save: false);
    await c
        .read(focusControllerProvider.notifier)
        .start(mode: FocusMode.countdown, countdownMinutes: 5);
    final en = lookupAppLocalizations(const Locale('en'));
    expect(notifications.scheduled[NotificationIds.focus]!.body, en.notifTimerDoneBody);
    c.dispose();
  });

  test('restore of a corrupt active state starts clean', () async {
    await env.db.writeValue('focus.active', '{not json');
    final c = await launch();
    final s = c.read(focusControllerProvider);
    expect(s.ready, isTrue);
    expect(s.active, isNull);
    c.dispose();
  });

  test('a fully automatic limited series runs while away and ends with a notice', () async {
    const settings = AppSettings(
      workMinutes: 10,
      shortBreakMinutes: 2,
      sessionRounds: 3,
      autoStartBreaks: true,
      autoStartFocus: true,
    );
    var c = await launch(settings: settings);
    await c.read(focusControllerProvider.notifier).start(mode: FocusMode.pomodoro);
    c.dispose();

    // 3 x 10 min focus + 2 x 2 min breaks = 34 min; the last break is skipped.
    env.clock.advance(const Duration(minutes: 40));
    c = await launch(settings: settings);
    final s = c.read(focusControllerProvider);
    expect(s.active, isNull);
    expect(s.pending, isNull);
    expect(s.notice, FocusNotice.seriesComplete);
    final sessions = await env.db.select(env.db.focusSessions).get();
    expect(sessions.where((r) => r.phase == 'work'), hasLength(3));
    expect(sessions, hasLength(5));
    expect(notifications.scheduled, isNot(contains(NotificationIds.focus)));
    c.dispose();
  });

  test('auto-start focus resumes the series after a break with the linked task', () async {
    const settings = AppSettings(autoStartFocus: true);
    final c = await launch(settings: settings);
    final ctrl = c.read(focusControllerProvider.notifier);
    final taskId = await TasksRepository(env.db, env.clock).create(const TaskDraft(title: 'Read'));
    await ctrl.linkTask(taskId);
    await ctrl.start(mode: FocusMode.pomodoro);
    env.clock.advance(const Duration(minutes: 25));
    await ctrl.checkCompletion();
    await ctrl.skipBreak();
    // Short break is skipped manually; now finish the next focus + break.
    env.clock.advance(const Duration(minutes: 25));
    await ctrl.checkCompletion();
    expect(c.read(focusControllerProvider).pending!.phase, FocusPhase.shortBreak);
    await ctrl.start(mode: FocusMode.pomodoro);
    env.clock.advance(const Duration(minutes: 5));
    await ctrl.checkCompletion();
    final s = c.read(focusControllerProvider);
    expect(s.active!.phase, FocusPhase.work);
    expect(s.active!.taskId, taskId);
    expect(s.active!.completedWorkCycles, 2);
    c.dispose();
  });

  test('reset returns the pending snapshot and undo restores it, guarded '
      'when a new phase started', () async {
    await FocusRepository(env.db).savePending(const PendingPhase(FocusPhase.shortBreak, 2));
    final c = await launch();
    final ctrl = c.read(focusControllerProvider.notifier);
    expect(c.read(focusControllerProvider).pending!.cycles, 2);

    final forgotten = await ctrl.resetCycle();
    expect(forgotten!.phase, FocusPhase.shortBreak);
    expect(forgotten.cycles, 2);
    expect(c.read(focusControllerProvider).pending, isNull);
    expect(await c.read(focusRepositoryProvider).loadPending(), isNull);
    // Resetting again forgets nothing.
    expect(await ctrl.resetCycle(), isNull);

    await ctrl.restorePending(forgotten);
    var s = c.read(focusControllerProvider);
    expect(s.pending!.phase, FocusPhase.shortBreak);
    expect(s.pending!.cycles, 2);
    final stored = await c.read(focusRepositoryProvider).loadPending();
    expect(stored!.phase, FocusPhase.shortBreak);
    expect(stored.cycles, 2);

    // A new phase started meanwhile: undo must not trample it.
    await ctrl.start(mode: FocusMode.pomodoro);
    s = c.read(focusControllerProvider);
    expect(s.active!.phase, FocusPhase.shortBreak);
    expect(s.active!.completedWorkCycles, 2);
    await ctrl.restorePending(const PendingPhase(FocusPhase.work, 0));
    s = c.read(focusControllerProvider);
    expect(s.pending, isNull);
    expect(s.active!.completedWorkCycles, 2);
    expect(await c.read(focusRepositoryProvider).loadPending(), isNull);
    c.dispose();
  });

  test('skipping the final break of a limited series ends it', () async {
    const settings = AppSettings(sessionRounds: 1, skipLastBreak: false);
    final c = await launch(settings: settings);
    final ctrl = c.read(focusControllerProvider.notifier);
    await ctrl.start(mode: FocusMode.pomodoro);
    env.clock.advance(const Duration(minutes: 25));
    await ctrl.checkCompletion();
    expect(c.read(focusControllerProvider).pending!.phase, FocusPhase.shortBreak);
    await ctrl.skipBreak();
    final s = c.read(focusControllerProvider);
    expect(s.active, isNull);
    expect(s.pending, isNull);
    expect(s.notice, FocusNotice.seriesComplete);
    c.dispose();
  });
}
