part of '../focus_screen.dart';

const _heartRose = Color(0xFFD9689A);
const _nudgeMinutes = 5;

/// Under the timer: minus and plus (change the length, also while it runs), the
/// heart (keep this setup and open it by itself next time) and, once something
/// is saved, the list of saved setups.
class _FocusTools extends ConsumerWidget {
  const _FocusTools({required this.state, required this.mode, required this.countdownMinutes});

  final FocusControllerState state;
  final FocusMode mode;
  final int countdownMinutes;

  /// What the timer is set to right now, as a plan.
  FocusPlan _plan(WidgetRef ref) {
    final a = state.active;
    final m = a?.mode ?? mode;
    final minutes = switch (m) {
      FocusMode.pomodoro => ref.read(settingsProvider).workMinutes,
      FocusMode.countdown =>
        a?.plannedSeconds != null ? (a!.plannedSeconds! / 60).round() : countdownMinutes,
      _ => 0,
    };
    return FocusPlan(m, minutes);
  }

  bool get _canNudge {
    if (!state.ready) return false;
    final a = state.active;
    if (a != null) return a.plannedSeconds != null;
    return mode == FocusMode.pomodoro || mode == FocusMode.countdown;
  }

  Future<void> _nudge(WidgetRef ref, int direction) async {
    final delta = direction * _nudgeMinutes;
    if (state.active != null) {
      await ref.read(focusControllerProvider.notifier).adjustPlanned(delta);
    } else if (mode == FocusMode.pomodoro) {
      await ref
          .read(settingsProvider.notifier)
          .update((s) => s.copyWith(workMinutes: (s.workMinutes + delta).clamp(1, 180)));
    } else {
      ref.read(focusDraftProvider.notifier).setMinutes((countdownMinutes + delta).clamp(1, 180));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    ref.watch(settingsProvider.select((s) => s.workMinutes));
    final plans = ref.watch(focusPlansProvider).value ?? const FocusPlans();
    final plan = _plan(ref);
    final loved = plans.isDefault(plan);
    final step = fmt.number(_nudgeMinutes);
    // Minus on the left and plus on the right in every language (like a number line).
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GlassCircleButton(
            key: const Key('focusMinus'),
            semanticLabel: '− ${l10n.focusMinutesShort(step)}',
            icon: const Icon(Icons.remove_rounded),
            onPressed: _canNudge ? () => unawaited(_nudge(ref, -1)) : null,
          ),
          const SizedBox(width: Space.xs),
          GlassCircleButton(
            key: const Key('focusHeart'),
            semanticLabel: loved ? l10n.noteUnfavorite : l10n.noteFavorite,
            icon: Icon(
              loved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: _heartRose,
            ),
            onPressed: state.ready
                ? () async {
                    final nowDefault = await ref
                        .read(focusPlansProvider.notifier)
                        .toggleDefault(plan);
                    if (nowDefault && context.mounted) showMessage(context, l10n.focusPlanSaved);
                  }
                : null,
          ),
          if (plans.saved.isNotEmpty) ...[
            const SizedBox(width: Space.xs),
            GlassCircleButton(
              key: const Key('focusSavedPlans'),
              semanticLabel: l10n.notesViewFavorites,
              icon: const Icon(Icons.bookmarks_outlined),
              onPressed: () => showAppSheet<void>(
                context: context,
                showDragHandle: true,
                isScrollControlled: true,
                builder: (_) => const _FocusPlansSheet(),
              ),
            ),
          ],
          const SizedBox(width: Space.xs),
          GlassCircleButton(
            key: const Key('focusPlus'),
            semanticLabel: '+ ${l10n.focusMinutesShort(step)}',
            icon: const Icon(Icons.add_rounded),
            onPressed: _canNudge ? () => unawaited(_nudge(ref, 1)) : null,
          ),
        ],
      ),
    );
  }
}

/// The saved setups: tap one to use it, the heart marks the one that opens at
/// start, the bin forgets it.
class _FocusPlansSheet extends ConsumerWidget {
  const _FocusPlansSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final plans = ref.watch(focusPlansProvider).value ?? const FocusPlans();
    final notifier = ref.read(focusPlansProvider.notifier);
    String name(FocusMode m) => switch (m) {
      FocusMode.pomodoro => l10n.focusModePomodoro,
      FocusMode.countdown => l10n.focusModeCountdown,
      FocusMode.countUp => l10n.focusModeCountUp,
      FocusMode.open => l10n.focusModeOpen,
    };
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.notesViewFavorites, style: context.text.titleLarge),
            const SizedBox(height: Space.sm),
            for (final p in plans.saved)
              ListTile(
                key: Key('focusPlan_${p.id}'),
                contentPadding: EdgeInsetsDirectional.zero,
                leading: Icon(plans.isDefault(p) ? Icons.favorite_rounded : Icons.timer_outlined),
                title: Text(
                  p.minutes > 0
                      ? '${name(p.mode)} · ${l10n.focusMinutesShort(fmt.number(p.minutes))}'
                      : name(p.mode),
                ),
                onTap: () {
                  if (ref.read(focusControllerProvider).active == null) {
                    unawaited(ref.read(focusDraftProvider.notifier).applyPlan(p));
                  }
                  Navigator.pop(context);
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: Key('focusPlanHeart_${p.id}'),
                      tooltip: plans.isDefault(p) ? l10n.noteUnfavorite : l10n.noteFavorite,
                      icon: Icon(
                        plans.isDefault(p) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: _heartRose,
                      ),
                      onPressed: () => unawaited(notifier.setDefault(p)),
                    ),
                    IconButton(
                      key: Key('focusPlanDelete_${p.id}'),
                      tooltip: l10n.actionDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => unawaited(notifier.remove(p)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
