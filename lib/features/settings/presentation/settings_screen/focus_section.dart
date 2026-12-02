part of '../settings_screen.dart';

/// Focus timer settings.
class _FocusSection extends StatelessWidget {
  const _FocusSection({required this.settings, required this.set});
  final AppSettings settings;
  final void Function(AppSettings Function(AppSettings)) set;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final s = settings;
    return _Section(
      title: l10n.settingsFocus,
      children: [
        _StepperRow(
          label: l10n.settingsWorkLength,
          value: l10n.settingsMinutesValue(s.workMinutes),
          canDecrease: s.workMinutes > 5,
          canIncrease: s.workMinutes < 120,
          onChange: (d) =>
              set((c) => c.copyWith(workMinutes: (c.workMinutes + d * 5).clamp(5, 120))),
        ),
        _StepperRow(
          label: l10n.settingsShortBreak,
          value: l10n.settingsMinutesValue(s.shortBreakMinutes),
          canDecrease: s.shortBreakMinutes > 1,
          canIncrease: s.shortBreakMinutes < 30,
          onChange: (d) =>
              set((c) => c.copyWith(shortBreakMinutes: (c.shortBreakMinutes + d).clamp(1, 30))),
        ),
        _StepperRow(
          label: l10n.settingsLongBreak,
          value: l10n.settingsMinutesValue(s.longBreakMinutes),
          canDecrease: s.longBreakMinutes > 5,
          canIncrease: s.longBreakMinutes < 60,
          onChange: (d) =>
              set((c) => c.copyWith(longBreakMinutes: (c.longBreakMinutes + d * 5).clamp(5, 60))),
        ),
        _StepperRow(
          label: l10n.settingsLongBreakEvery,
          value: l10n.settingsCycles(s.longBreakEvery),
          canDecrease: s.longBreakEvery > 2,
          canIncrease: s.longBreakEvery < 12,
          onChange: (d) =>
              set((c) => c.copyWith(longBreakEvery: (c.longBreakEvery + d).clamp(2, 12))),
        ),
        SwitchListTile(
          title: Text(l10n.settingsAutoBreaks),
          value: s.autoStartBreaks,
          onChanged: (v) => set((c) => c.copyWith(autoStartBreaks: v)),
        ),
        SwitchListTile(
          title: Text(l10n.settingsSound),
          value: s.focusSound,
          onChanged: (v) => set((c) => c.copyWith(focusSound: v)),
        ),
        EndToneTile(enabled: s.focusSound),
        const DndTile(),
        _StepperRow(
          label: l10n.settingsDailyFocusTarget,
          value: fmt.minutes(s.dailyFocusTargetMinutes),
          canDecrease: s.dailyFocusTargetMinutes > 15,
          canIncrease: s.dailyFocusTargetMinutes < 16 * 60,
          onChange: (d) => set(
            (c) => c.copyWith(
              dailyFocusTargetMinutes: (c.dailyFocusTargetMinutes + d * 15).clamp(15, 16 * 60),
            ),
          ),
        ),
        _StepperRow(
          label: l10n.settingsWeeklyFocusTarget,
          value: fmt.minutes(s.weeklyFocusTargetMinutes),
          canDecrease: s.weeklyFocusTargetMinutes > 60,
          canIncrease: s.weeklyFocusTargetMinutes < 80 * 60,
          onChange: (d) => set(
            (c) => c.copyWith(
              weeklyFocusTargetMinutes: (c.weeklyFocusTargetMinutes + d * 60).clamp(60, 80 * 60),
            ),
          ),
        ),
      ],
    );
  }
}
