part of '../focus_controller.dart';

/// Restoring a saved session at start-up, and keeping the end-of-phase alert and the
/// completion timer in step with the state.
extension FocusRestoreSync on FocusController {
  Future<void> _restore() async {
    await Future<void>.value();
    final saved = await _repo.loadActive();
    final pending = await _repo.loadPending();
    if (saved == null) {
      _set(FocusControllerState(ready: true, pending: pending));
      return;
    }
    if (saved.isRunning && saved.isComplete(_nowUtc)) {
      _set(FocusControllerState(ready: true, active: saved, linkedTaskId: saved.taskId));
      await _completeChain(saved);
      final done = _current.notice == FocusNotice.seriesComplete;
      _set(
        _current.copyWith(
          notice: done ? FocusNotice.seriesComplete : FocusNotice.completedWhileAway,
          clearFinished: true,
        ),
      );
      return;
    }
    _set(
      FocusControllerState(
        ready: true,
        active: saved,
        linkedTaskId: saved.taskId,
        notice: FocusNotice.recovered,
      ),
    );
    await _afterChange();
  }

  /// Keeps the phase-end notification and the in-process completion timer
  /// in step with the current state.
  Future<void> _afterChange() async {
    _completionTimer?.cancel();
    _completionTimer = null;
    _notificationRetryTimer?.cancel();
    _notificationRetryTimer = null;
    final s = _current.active;
    final now = _nowUtc;
    final end = s?.expectedEndUtc(now);
    if (s == null || end == null) {
      await _notifications.cancel(NotificationIds.focus);
      return;
    }
    final settings = _settings;
    _completionTimer = Timer(
      end.difference(now) + const Duration(milliseconds: 200),
      () => unawaited(checkCompletion()),
    );
    if (!settings.notificationsEnabled) {
      await _notifications.cancel(NotificationIds.focus);
      return;
    }
    final scheduled = await _notifications.schedule(
      focusEndNotification(s, end, settings),
      silent: !settings.focusSound,
    );
    if (!scheduled && _alive) {
      // If the OS rejects the alert, retry while the same focus phase remains
      // active. The persisted timer state is still authoritative on restart.
      _notificationRetryTimer = Timer(
        const Duration(seconds: 30),
        () => unawaited(_serial(_afterChange)),
      );
    }
  }
}

/// The localized alert for the end of the current phase.
PlannedNotification focusEndNotification(FocusTimerState s, DateTime endUtc, AppSettings settings) {
  final l10n = notificationL10n(settings);
  final (title, body) = switch ((s.mode, s.phase)) {
    (FocusMode.pomodoro, FocusPhase.work) => (l10n.notifFocusDoneTitle, l10n.notifFocusDoneBody),
    (FocusMode.pomodoro, _) => (l10n.notifBreakDoneTitle, l10n.notifBreakDoneBody),
    _ => (l10n.notifFocusDoneTitle, l10n.notifTimerDoneBody),
  };
  return PlannedNotification(
    id: NotificationIds.focus,
    channel: NotificationChannelKind.focus,
    title: title,
    body: body,
    at: endUtc,
    payload: Routes.focus,
    tone: EndTone.byName(settings.focusEndTone).resource,
  );
}
