part of '../settings_screen.dart';

/// Calm study habit: a daily card goal and a rest day that keeps the streak.
class _StudySection extends StatelessWidget {
  const _StudySection({required this.settings, required this.set});
  final AppSettings settings;
  final void Function(AppSettings Function(AppSettings)) set;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _Section(
      title: l10n.studyGoalTitle,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: Space.page, vertical: Space.xs),
          child: DailyGoalChips(),
        ),
        SwitchListTile(
          key: const Key('settings-rest-day'),
          secondary: const Icon(Icons.spa_outlined),
          title: Text(l10n.studyRestDay),
          value: settings.studyRestDay,
          onChanged: (v) => set((c) => c.copyWith(studyRestDay: v)),
        ),
      ],
    );
  }
}
