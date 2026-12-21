// The "today" surface for the return system, following the design review's
// winner (df_design_review/REPORT.md, 01_today): one prominent action, then
// review, then quiet secondary rows. Light only, no flame icons, no red
// warnings, no countdown: a rest day reads as rest, not as failure.
//
// Strings arrive already localized, so this file never hard-codes a
// language; today_section.dart feeds it the ARB keys, the due cards, the
// real DailyPath plan and the routes. It sits on the first screen under
// the header, exactly where the review puts "اليوم", so the daily path
// stops being four taps away.

import 'package:material_ui/material_ui.dart';

import '../domain/daily_return.dart';

class TodayStrings {
  const TodayStrings({
    required this.title,
    required this.reviewsDue,
    required this.reviewsDeferred,
    required this.lesson,
    required this.drillOptional,
    required this.goalProgress,
    required this.goalDone,
    required this.streakDays,
    required this.restToday,
    required this.markRest,
    required this.comebackNote,
    required this.sectionName,
  });

  final String title, goalDone, restToday, markRest, comebackNote;
  final String Function(int count) reviewsDue, reviewsDeferred, streakDays;
  final String Function(int count, int minutes) lesson, goalProgress;
  final String Function(String section) drillOptional, sectionName;
}

class TodayReturnCard extends StatelessWidget {
  const TodayReturnCard({
    super.key,
    required this.steps,
    required this.streak,
    required this.goal,
    required this.strings,
    required this.onStep,
    required this.onMarkRest,
  });

  final List<TodayStep> steps;
  final StreakInfo streak;
  final GoalInfo goal;
  final TodayStrings strings;
  final void Function(TodayStep step) onStep;
  final VoidCallback onMarkRest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                    child: Text(strings.title,
                        style: theme.textTheme.titleMedium)),
                // A plain fact, not a flame: "12 study days in a row".
                if (streak.current > 0)
                  Flexible(
                    child: Text(strings.streakDays(streak.current),
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodySmall),
                  ),
              ],
            ),
            if (goal.status != 'off') ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: goal.ratio),
              const SizedBox(height: 4),
              Text(
                goal.status == 'done'
                    ? strings.goalDone
                    : strings.goalProgress(goal.minutes, goal.target),
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            if (streak.restToday)
              Text(strings.restToday,
                  key: const Key('todayRestNote'),
                  style: theme.textTheme.bodyMedium)
            else ...[
              // First step is the one prominent action; the rest are quiet.
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _step(context, steps[i], prominent: i == 0),
              ],
              if (!streak.studiedToday)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                      onPressed: onMarkRest, child: Text(strings.markRest)),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _step(BuildContext context, TodayStep s, {required bool prominent}) {
    final label = switch (s.kind) {
      'reviews' => strings.reviewsDue(s.count),
      'lesson' => strings.lesson(s.count, (s.seconds / 60).ceil()),
      _ => strings.drillOptional(strings.sectionName(s.section ?? '')),
    };
    final notes = [
      if (s.comeback) strings.comebackNote,
      if (s.deferred > 0) strings.reviewsDeferred(s.deferred),
    ];
    final button = prominent
        ? FilledButton(onPressed: () => onStep(s), child: Text(label))
        : OutlinedButton(onPressed: () => onStep(s), child: Text(label));
    if (notes.isEmpty) return button;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      button,
      const SizedBox(height: 4),
      Text(notes.join(' '),
          key: s.comeback ? const Key('todayComebackNote') : null,
          style: Theme.of(context).textTheme.bodySmall),
    ]);
  }
}
