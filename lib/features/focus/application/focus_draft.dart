import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/focus_tools.dart';
import '../domain/focus_timer_state.dart';
import 'focus_controller.dart';
import '../../settings/application/settings_providers.dart';
import 'focus_plans.dart';
import 'focus_prefs.dart';

/// The session the user has set up but not started yet: kind and timer length.
/// Shared by the Focus screen, the immersive screen and flip to focus, so every
/// way of starting uses the same choice.
class FocusDraft {
  const FocusDraft({this.mode = FocusMode.pomodoro, this.countdownMinutes = 25});
  final FocusMode mode;
  final int countdownMinutes;
}

class FocusDraftNotifier extends Notifier<FocusDraft> {
  bool _touched = false;

  @override
  FocusDraft build() {
    unawaited(_openDefaultPlan());
    return const FocusDraft();
  }

  /// The plan marked with the heart opens by itself when the app starts, unless
  /// the user already picked something else in the meantime.
  Future<void> _openDefaultPlan() async {
    try {
      final plans = await ref.read(focusPlansProvider.future);
      final plan = plans.defaultPlan;
      if (!ref.mounted || _touched || plan == null) return;
      await applyPlan(plan);
    } on Object {
      // No stored plans (or no store yet): keep the plain default.
    }
  }

  /// Sets the kind and length of a saved plan (a pomodoro's length is the
  /// focus length of the settings).
  Future<void> applyPlan(FocusPlan p) async {
    state = FocusDraft(
      mode: p.mode,
      countdownMinutes: p.mode == FocusMode.countdown && p.minutes > 0
          ? p.minutes
          : state.countdownMinutes,
    );
    if (p.mode == FocusMode.pomodoro && p.minutes > 0) {
      await ref
          .read(settingsProvider.notifier)
          .update((s) => s.workMinutes == p.minutes ? s : s.copyWith(workMinutes: p.minutes));
    }
  }

  void setMode(FocusMode m) {
    _touched = true;
    state = FocusDraft(mode: m, countdownMinutes: state.countdownMinutes);
  }

  void setMinutes(int m) {
    _touched = true;
    state = FocusDraft(mode: state.mode, countdownMinutes: m);
  }
}

final focusDraftProvider = NotifierProvider<FocusDraftNotifier, FocusDraft>(FocusDraftNotifier.new);

/// Starts a session from the current draft (no-op while one is active).
Future<void> startFocusFromDraft(WidgetRef ref) {
  final d = ref.read(focusDraftProvider);
  return ref
      .read(focusControllerProvider.notifier)
      .start(mode: d.mode, countdownMinutes: d.countdownMinutes);
}

/// Turns face-down events into start / resume / pause. Only real changes count:
/// the first reading after listening ("face up") never pauses a running session.
class FlipToFocus {
  FlipToFocus(this.ref);
  final WidgetRef ref;
  StreamSubscription<bool>? _sub;
  bool? _last;

  bool get listening => _sub != null;

  void listen() {
    if (_sub != null) return;
    _last = null;
    _sub = ref.read(focusToolsProvider).faceDown.listen((down) => unawaited(_on(down)));
  }

  Future<void> cancel() async {
    final s = _sub;
    _sub = null;
    await s?.cancel();
  }

  Future<void> _on(bool down) async {
    final was = _last;
    _last = down;
    final prefs = ref.read(focusPrefsProvider).value ?? const FocusPrefs();
    if (!prefs.flipToFocus) return;
    final ctrl = ref.read(focusControllerProvider.notifier);
    final a = ref.read(focusControllerProvider).active;
    if (down) {
      if (a == null) {
        await startFocusFromDraft(ref);
      } else if (!a.isRunning) {
        await ctrl.resume();
      }
    } else if (was == true && a != null && a.isRunning) {
      await ctrl.pause();
    }
  }
}
