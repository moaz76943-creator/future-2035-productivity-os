part of '../analytics_screen.dart';

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  AnalyticsRange _range = AnalyticsRange.week;

  Future<void> _refresh() => ref.refresh(analyticsSnapshotProvider(_range).future);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final snap = ref.watch(analyticsSnapshotProvider(_range));
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ModuleScaffold(
        title: l10n.analyticsTitle,
        hue: ModuleHue.analytics,
        actions: [
          IconButton(
            key: const Key('monthlyReport'),
            tooltip: l10n.reportTitle,
            icon: const Icon(Icons.summarize_outlined),
            onPressed: () => showMonthlyReport(context),
          ),
          IconButton(
            tooltip: l10n.analyticsRefresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(analyticsSnapshotProvider(_range)),
          ),
        ],
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(Space.page, 0, Space.page, Space.sm),
              child: Semantics(
                label: l10n.analyticsRangeLabel,
                container: true,
                child: SegmentedButton<AnalyticsRange>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: AnalyticsRange.week, label: Text(l10n.rangeWeek)),
                    ButtonSegment(value: AnalyticsRange.month, label: Text(l10n.rangeMonth)),
                    ButtonSegment(value: AnalyticsRange.quarter, label: Text(l10n.rangeQuarter)),
                  ],
                  selected: {_range},
                  onSelectionChanged: (s) => setState(() => _range = s.first),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: AsyncValueView<AnalyticsSnapshot>(
              value: snap,
              onRetry: () => ref.invalidate(analyticsSnapshotProvider(_range)),
              data: (s) => _Body(snapshot: s, range: _range),
            ),
          ),
        ],
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.snapshot, required this.range});
  final AnalyticsSnapshot snapshot;
  final AnalyticsRange range;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = snapshot;
    final l10n = context.l10n;
    final fmt = context.fmt;
    final now = ref.watch(clockProvider).now();
    final rate = s.completionRate;
    final recap = range == AnalyticsRange.week
        ? WeeklyRecap.from(
            focusSeconds: s.measuredFocusSeconds,
            dailyMinutes: s.focusByDay.map((d) => d.value),
            projects: s.focusByProject.map((p) => (name: p.name, seconds: p.seconds)),
          )
        : null;
    final tiles = <Widget>[
      StatTile(
        icon: Icons.bolt_rounded,
        hue: ModuleHue.focus,
        value: fmt.duration(Duration(seconds: s.measuredFocusSeconds)),
        label: l10n.statFocusTime,
        caption: l10n.statMeasuredNote,
      ),
      StatTile(
        icon: Icons.timer_rounded,
        hue: ModuleHue.focus,
        value: fmt.number(s.completedSessions + s.interruptedSessions),
        label: l10n.statSessions,
        caption: l10n.statSessionsDetail(s.completedSessions, s.interruptedSessions),
      ),
      StatTile(
        icon: Icons.task_alt_rounded,
        hue: ModuleHue.tasks,
        value: fmt.number(s.tasksCompleted),
        label: l10n.statTasksDone,
      ),
      StatTile(
        icon: Icons.schedule_rounded,
        hue: ModuleHue.tasks,
        value: rate == null ? l10n.analyticsNoData : fmt.percent(rate),
        label: l10n.statCompletionRate,
        caption: rate == null ? null : l10n.analyticsOnTimeDetail(s.tasksDueCompleted, s.tasksDue),
      ),
      StatTile(
        icon: Icons.autorenew_rounded,
        hue: ModuleHue.habits,
        value: s.habitConsistency == null ? l10n.analyticsNoData : fmt.percent(s.habitConsistency!),
        label: l10n.statHabitConsistency,
        caption: s.habitConsistency == null ? l10n.analyticsHabitsNone : null,
      ),
      StatTile(
        icon: Icons.psychology_rounded,
        hue: ModuleHue.flashcards,
        value: s.retention == null ? l10n.analyticsNoData : fmt.percent(s.retention!),
        label: l10n.statRetention,
        caption: s.retention == null ? null : l10n.analyticsRetentionNote,
      ),
      StatTile(
        icon: Icons.style_rounded,
        hue: ModuleHue.flashcards,
        value: fmt.number(s.reviewCount),
        label: l10n.statReviews,
      ),
      StatTile(
        icon: Icons.flag_rounded,
        hue: ModuleHue.goals,
        value: fmt.number(s.activeGoals),
        label: l10n.statActiveGoals,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (recap != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.sm),
            child: WeeklyRecapCard(recap: recap),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          child: _TwoColumn(children: tiles),
        ),
        const SizedBox(height: Space.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          child: _EstimatedCard(minutes: s.estimatedMinutesCompleted),
        ),
        _LearningCounters(snapshot: s),
        _DayChartCard(
          title: l10n.chartFocusByDay,
          days: s.focusByDay,
          hue: ModuleHue.focus,
          range: range,
          now: now,
          formatValue: (v) => fmt.minutes(v.round()),
          emptyMessage: l10n.analyticsNoFocus,
        ),
        _DayChartCard(
          title: l10n.chartTasksByDay,
          days: s.tasksCompletedByDay,
          hue: ModuleHue.tasks,
          range: range,
          now: now,
          formatValue: fmt.number,
          emptyMessage: l10n.analyticsNoData,
        ),
        SectionHeader(title: l10n.chartTimeByProject),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          child: _ProjectTimeCard(slices: s.focusByProject),
        ),
        SectionHeader(title: l10n.chartProjectProgress),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          child: _ProjectProgressCard(projects: s.projects),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.md, Space.page, Space.lg),
          child: TextButton.icon(
            key: const Key('inviteStudyFriend'),
            onPressed: () => shareChallenge(context),
            icon: const Icon(Icons.group_add_outlined),
            label: Text(l10n.engageInviteStudy),
          ),
        ),
      ],
    );
  }
}
