part of '../calendar_screen.dart';

/// The view bodies (month, week / day, agenda) under the luminous header.
extension _CalendarBodies on _CalendarPageState {
  List<(MilestoneRow, ProjectRow)> _milestonesOn(
    List<(MilestoneRow, ProjectRow)> all,
    DateTime day,
  ) => [
    for (final e in all)
      if (e.$1.dueAt != null && CalendarMath.sameDay(e.$1.dueAt!.toLocal(), day)) e,
  ];

  void _openProject(String id) => context.push(Routes.project(id));

  List<TaskRow> _tasksOn(List<TaskRow> tasks, DateTime day) => [
    for (final t in tasks)
      if (t.dueAt != null && CalendarMath.sameDay(t.dueAt!.toLocal(), day)) t,
  ];

  /// One day's items, or null when the day is free (the card shows the illustration).
  Widget? _dayAgenda(
    List<EventOccurrence> events,
    List<TaskRow> tasks,
    List<(MilestoneRow, ProjectRow)> milestones,
    Set<EventOccurrence> conflicts,
    DateTime day,
  ) {
    final dayEvents = itemsOnDay(events, day, start: (o) => o.start, end: (o) => o.end);
    final dayTasks = _tasksOn(tasks, day);
    final dayMilestones = _milestonesOn(milestones, day);
    if (dayEvents.isEmpty && dayTasks.isEmpty && dayMilestones.isEmpty) return null;
    return DayAgenda(
      events: dayEvents,
      tasks: dayTasks,
      milestones: dayMilestones,
      onOpenProject: _openProject,
      conflicts: conflicts,
      onOpenEvent: _openEvent,
      onOpenTask: _openTask,
      onScheduleTask: _scheduleTask,
      onNewEvent: () => _newEvent(CalendarMath.atMinute(day, 9 * 60)),
      padding: EdgeInsets.zero,
    );
  }

  Widget _body(
    BuildContext context,
    List<EventOccurrence> events,
    List<TaskRow> tasks,
    List<(MilestoneRow, ProjectRow)> milestones,
  ) {
    final conflicts = conflictingOccurrences(events);
    return switch (_view) {
      CalendarView.month => _month(context, events, tasks, milestones, conflicts),
      CalendarView.agenda => _agenda(context, events, tasks, conflicts, milestones),
      CalendarView.week || CalendarView.day => _timeGrid(context, events, tasks, conflicts),
    };
  }

  Widget _month(
    BuildContext context,
    List<EventOccurrence> events,
    List<TaskRow> tasks,
    List<(MilestoneRow, ProjectRow)> milestones,
    Set<EventOccurrence> conflicts,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LuminousGlassCard(
            key: const Key('calendarMonthCard'),
            accentColor: CalendarColors.tealLight,
            padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.xs, Space.xs, Space.sm),
            child: Column(
              children: [
                _nav(context),
                MonthGrid(
                  month: _anchor,
                  selected: _selected,
                  today: _now,
                  occurrences: events,
                  tasks: tasks,
                  onSelect: (d) => _update(() => _selected = d),
                  hijri: _showHijri,
                  days: _showHijri ? HijriMonth.gridDays(_anchor) : null,
                  inMonth: _showHijri ? (d) => HijriMonth.inMonth(_anchor, d) : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          SelectedDayCard(
            dateLabel: _dayTitle(_selected),
            onNewEvent: () => _newEvent(_defaultStart()),
            agenda: _dayAgenda(events, tasks, milestones, conflicts, _selected),
          ),
        ],
      ),
    );
  }

  Widget _timeGrid(
    BuildContext context,
    List<EventOccurrence> events,
    List<TaskRow> tasks,
    Set<EventOccurrence> conflicts,
  ) {
    final week = _view == CalendarView.week;
    final days = week ? CalendarMath.weekDays(_anchor) : [CalendarMath.day(_anchor)];
    final dayConflict =
        !week && events.any((o) => conflicts.contains(o) && CalendarMath.sameDay(o.start, _anchor));
    final hasRecurring = events.any((o) => EventStyle.isRecurring(o.event));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          child: LuminousGlassCard(
            accentColor: CalendarColors.tealLight,
            padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.xs, Space.xs, Space.xs),
            child: _nav(context),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.page, Space.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.calendarDragHint,
                style: context.text.bodySmall?.copyWith(
                  color: CalendarColors.ink.withValues(alpha: 0.7),
                ),
              ),
              if (hasRecurring)
                Text(
                  context.l10n.calendarDragHintSeries,
                  style: context.text.bodySmall?.copyWith(
                    color: CalendarColors.ink.withValues(alpha: 0.7),
                  ),
                ),
            ],
          ),
        ),
        if (dayConflict) const ConflictBanner(),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: Space.xs),
          child: TimeGrid(
            days: days,
            occurrences: events,
            tasks: tasks,
            conflicts: conflicts,
            now: _now,
            scrollRequest: _scrollRequest,
            onOpenEvent: _openEvent,
            onOpenTask: _openTask,
            onCreateAt: _newEvent,
            onMove: _move,
            onDayTap: (d) {
              _update(() {
                _selected = d;
                _anchor = d;
                _view = CalendarView.day;
              });
              _scheduleScroll();
            },
          ),
        ),
      ],
    );
  }

  /// Upcoming events and due tasks for the next [kAgendaDays] days, one glass
  /// card per day. Days with nothing scheduled are skipped; when every day is
  /// free the card shows the same illustration as an empty month day.
  Widget _agenda(
    BuildContext context,
    List<EventOccurrence> events,
    List<TaskRow> tasks,
    Set<EventOccurrence> conflicts,
    List<(MilestoneRow, ProjectRow)> milestones,
  ) {
    final cards = <Widget>[];
    for (var i = 0; i < kAgendaDays; i++) {
      final d = CalendarMath.addDays(_anchor, i);
      final agenda = _dayAgenda(events, tasks, milestones, conflicts, d);
      if (agenda == null) continue;
      cards.add(
        Padding(
          padding: const EdgeInsets.only(top: Space.md),
          child: SelectedDayCard(
            dateLabel: _dayTitle(d),
            onNewEvent: () => _newEvent(CalendarMath.atMinute(d, 9 * 60)),
            agenda: agenda,
          ),
        ),
      );
    }
    if (cards.isEmpty) {
      cards.add(
        Padding(
          padding: const EdgeInsets.only(top: Space.md),
          child: SelectedDayCard(
            dateLabel: _dayTitle(_anchor),
            onNewEvent: () => _newEvent(_defaultStart()),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LuminousGlassCard(
            accentColor: CalendarColors.tealLight,
            padding: const EdgeInsets.all(Space.xs),
            child: _nav(context),
          ),
          ...cards,
        ],
      ),
    );
  }
}
