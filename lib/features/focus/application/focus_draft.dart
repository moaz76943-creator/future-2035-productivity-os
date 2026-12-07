import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/focus_timer_state.dart';
import 'focus_controller.dart';
import '../../settings/application/settings_providers.dart';
import 'focus_plans.dart';

/// The session the user has set up but not started yet: kind and timer length.
/// Shared by the Focus screen and the full-screen timer, so every way of starting
/// uses the same choice.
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
