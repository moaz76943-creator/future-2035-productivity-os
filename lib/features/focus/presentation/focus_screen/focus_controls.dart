part of '../focus_screen.dart';

/// Start / pause / resume / stop. When the timer is not running (before it
/// starts, or paused) the main button sits between Skip (to the next focus
/// when a break is current or next) and Reset (back to the start).
class _Controls extends StatelessWidget {
  const _Controls({
    required this.state,
    required this.mode,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onStop,
    required this.onSkipBreak,
    required this.onReset,
  });
  final FocusControllerState state;
  final FocusMode mode;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onStop;
  final VoidCallback onSkipBreak;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = state.active;
    if (a != null && a.isRunning) return _runningRow(context, l10n, a);

    final Widget main;
    if (!state.ready) {
      main = FilledButton.icon(
        style: focusTealButton,
        onPressed: null,
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(l10n.actionStart),
      );
    } else if (a == null) {
      final pending = mode == FocusMode.pomodoro ? state.pending : null;
      final breakNext = pending != null && pending.phase != FocusPhase.work;
      main = FilledButton.icon(
        style: focusTealButton,
        key: const ValueKey('focus-start'),
        onPressed: onStart,
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(
          breakNext
              ? l10n.focusStartBreak
              : (pending != null ? l10n.focusStartNext : l10n.actionStart),
        ),
      );
    } else {
      main = FilledButton.icon(
        style: focusTealButton,
        key: const ValueKey('focus-resume'),
        onPressed: onResume,
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(l10n.actionResume),
      );
    }
    final inBreak = a != null
        ? a.mode == FocusMode.pomodoro && a.phase != FocusPhase.work
        : mode == FocusMode.pomodoro &&
              state.pending != null &&
              state.pending!.phase != FocusPhase.work;
    final canReset = state.ready && (a != null || state.pending != null);
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: _SideButton(
            key: const ValueKey('focus-skip'),
            icon: Icons.fast_forward_rounded,
            label: l10n.actionSkip,
            onPressed: state.ready && inBreak ? onSkipBreak : null,
          ),
        ),
        const SizedBox(width: Space.sm),
        Expanded(flex: 4, child: _tall(main)),
        const SizedBox(width: Space.sm),
        Expanded(
          flex: 3,
          child: _SideButton(
            // Paused: the stop dialog (save or discard); before the start: back to cycle one.
            key: ValueKey(a == null ? 'focus-reset' : 'focus-stop'),
            icon: Icons.refresh_rounded,
            label: l10n.focusReset,
            onPressed: canReset ? onReset : null,
          ),
        ),
      ],
    );
  }

  Widget _tall(Widget b) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: kMinTouchTarget + 8),
    child: b,
  );

  Widget _runningRow(BuildContext context, AppLocalizations l10n, FocusTimerState a) {
    final buttons = <Widget>[
      FilledButton.icon(
        style: focusTealButton,
        key: const ValueKey('focus-pause'),
        onPressed: onPause,
        icon: const Icon(Icons.pause_rounded),
        label: Text(l10n.actionPause),
      ),
      OutlinedButton.icon(
        key: const ValueKey('focus-stop'),
        onPressed: onStop,
        icon: const Icon(Icons.stop_rounded),
        label: Text(l10n.actionStop),
      ),
      if (a.mode == FocusMode.pomodoro && a.phase != FocusPhase.work)
        TextButton.icon(
          key: const ValueKey('focus-skip'),
          onPressed: onSkipBreak,
          icon: const Icon(Icons.fast_forward_rounded),
          label: Text(l10n.actionSkip),
        ),
    ];
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: Space.sm,
      runSpacing: Space.sm,
      children: [
        for (final b in buttons)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kMinTouchTarget, minWidth: 120),
            child: b,
          ),
      ],
    );
  }
}

/// Soft glass button beside the main one (Skip, Reset).
class _SideButton extends StatelessWidget {
  const _SideButton({super.key, required this.icon, required this.label, this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, kMinTouchTarget + 8),
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        backgroundColor: Colors.white.withValues(alpha: 0.7),
        side: const BorderSide(color: Color(0x5934B88A)),
      ),
      icon: Icon(icon, size: 20),
      label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
    );
  }
}
