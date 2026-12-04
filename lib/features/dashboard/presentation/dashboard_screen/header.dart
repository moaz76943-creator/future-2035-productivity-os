part of '../dashboard_screen.dart';

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = ref.watch(clockProvider).now();
    final greeting = now.hour < 12
        ? l10n.greetingMorning
        : now.hour < 18
        ? l10n.greetingAfternoon
        : l10n.greetingEvening;
    final hijri = ref.watch(settingsProvider).showHijri(context.language.tag)
        ? HijriDay.of(now)
        : null;
    final dateStyle = context.text.labelLarge?.copyWith(color: context.lux.ink3);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(Space.page, Space.sm, Space.md, Space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Gregorian at the start edge, Hijri at the end edge: one tidy top row.
          Padding(
            padding: const EdgeInsetsDirectional.only(end: Space.xs, bottom: Space.xs),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.fmt.dayLong(now),
                    key: const Key('dashDateGregorian'),
                    style: dateStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (hijri != null) ...[
                  const SizedBox(width: Space.sm),
                  Flexible(
                    child: Text(
                      hijri.long(l10n),
                      key: const Key('dashDateHijri'),
                      style: dateStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(greeting, style: context.text.headlineMedium),
                    ),
                    const NextPrayerChip(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FocusSection extends ConsumerWidget {
  const _FocusSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final seconds = ref.watch(todayFocusSecondsProvider).value ?? 0;
    final target = ref.watch(settingsProvider.select((s) => s.dailyFocusTargetMinutes));
    final running = ref.watch(focusControllerProvider.select((s) => s.active != null));
    final ratio = target <= 0 ? 0.0 : (seconds / (target * 60)).clamp(0.0, 1.0);
    final fmt = context.fmt;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, Space.lg, Space.page, 0),
      child: LuminousGlassCard(
        accentColor: ModuleHue.focus.a,
        radius: Radii.xl,
        onTap: () => context.go(Routes.focus),
        child: Row(
          children: [
            GlowRing(
              value: ratio,
              hue: ModuleHue.focus,
              size: 84,
              semanticsLabel: l10n.dashFocusToday,
              semanticsValue: fmt.percent(ratio),
              child: Text(fmt.percent(ratio), style: context.text.titleSmall),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.dashFocusToday, style: context.text.titleMedium),
                  const SizedBox(height: Space.xxs),
                  Text(
                    l10n.dashFocusOfTarget(
                      fmt.duration(Duration(seconds: seconds)),
                      fmt.duration(Duration(minutes: target)),
                    ),
                    style: context.text.bodyMedium?.copyWith(color: context.lux.ink2),
                  ),
                  const SizedBox(height: Space.sm),
                  if (running)
                    LuxPill(
                      label: l10n.dashFocusRunning,
                      icon: Icons.play_arrow_rounded,
                      color: ModuleHue.focus.a,
                    )
                  else
                    Text(
                      l10n.dashStartFocus,
                      style: context.text.labelLarge?.copyWith(color: DeepFocusVisuals.tealPrimary),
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

class _TodaySection extends ConsumerWidget {
  const _TodaySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tasks = ref.watch(tasksProvider(const TaskFilter(view: TaskView.today))).value;
    if (tasks == null) return const SizedBox.shrink();
    // Nothing for today: the section simply stays away.
    if (tasks.isEmpty) return const SizedBox.shrink();
    return _Section(
      title: l10n.dashTodayTasks,
      onSeeAll: () => context.go(Routes.tasks),
      child: Column(
        children: [
          for (final t in tasks.take(5))
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xxs),
              child: TaskTile(task: t),
            ),
        ],
      ),
    );
  }
}

class _AgendaSection extends ConsumerWidget {
  const _AgendaSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final items = ref.watch(todayAgendaProvider).value;
    if (items == null || items.isEmpty) return const SizedBox.shrink();
    return _Section(
      title: l10n.dashAgenda,
      onSeeAll: () => context.go(Routes.calendar),
      child: Column(
        children: [
          for (final o in items.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xs),
              child: LuminousGlassCard(
                accentColor: ModuleHue.focus.a,
                padding: const EdgeInsets.all(Space.sm),
                accent: o.event.color == null ? null : Color(o.event.color!),
                onTap: () => context.push(Routes.event(o.event.id)),
                child: Row(
                  children: [
                    SizedBox(
                      width: 64,
                      child: Text(
                        o.event.allDay ? l10n.calendarAllDay : context.fmt.time(o.start),
                        style: context.text.labelLarge?.copyWith(color: ModuleHue.calendar.a),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        o.event.title.isEmpty ? l10n.untitled : o.event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HabitsSection extends ConsumerWidget {
  const _HabitsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final habits = ref.watch(todayHabitsProvider).value;
    final today = Days.startOfDay(ref.watch(clockProvider).now());
    if (habits == null || habits.isEmpty) return const SizedBox.shrink();
    return _Section(
      title: l10n.dashHabits,
      onSeeAll: () => context.push(Routes.habits),
      child: Wrap(
        spacing: Space.sm,
        runSpacing: Space.sm,
        children: [
          for (final h in habits)
            Semantics(
              button: true,
              label: l10n.habitToggleSemantics(h.habit.name),
              value: l10n.habitCountToday(h.stats.todayCount, h.stats.target),
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(Radii.pill),
                onTap: h.stats.doneToday
                    ? null
                    : () => ref.read(habitsRepositoryProvider).increment(h.habit.id, today),
                child: Container(
                  constraints: const BoxConstraints(minHeight: kMinTouchTarget),
                  padding: const EdgeInsets.symmetric(horizontal: Space.md),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Radii.pill),
                    color: h.stats.doneToday
                        ? Color(h.habit.color).withValues(alpha: 0.16)
                        : context.lux.surface,
                    border: Border.all(color: Color(h.habit.color).withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        h.stats.doneToday
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 20,
                        color: Color(h.habit.color),
                      ),
                      const SizedBox(width: Space.xs),
                      Text(h.habit.name),
                      if (h.stats.target > 1) ...[
                        const SizedBox(width: Space.xs),
                        Text(
                          '${context.fmt.number(h.stats.todayCount)}/${context.fmt.number(h.stats.target)}',
                          style: context.text.labelSmall?.copyWith(color: context.lux.ink3),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GoalsSection extends ConsumerWidget {
  const _GoalsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final goals = ref.watch(goalsListProvider(GoalStatus.active)).value;
    if (goals == null || goals.isEmpty) return const SizedBox.shrink();
    return _Section(
      title: l10n.dashGoals,
      onSeeAll: () => context.push(Routes.goals),
      child: Column(children: [for (final g in goals.take(3)) _GoalLine(goal: g)]),
    );
  }
}
