part of '../calendar_screen.dart';

class _CalendarPageState extends ConsumerState<_CalendarPage> {
  bool get _hijri => ref.watch(settingsProvider).showHijri(context.language.tag);

  /// Gregorian is the default; the Hijri month grid is a separate view the
  /// user switches to by tapping the Hijri month under the title.
  bool _hijriMode = false;
  bool get _showHijri => _hijri && _hijriMode;

  void _toggleHijri() => setState(() {
    _hijriMode = !_hijriMode;
    _anchor = _selected;
  });

  /// The day's long date in the calendar being shown.
  String _dayTitle(DateTime d) =>
      (_showHijri ? HijriDay.of(d)?.long(context.l10n) : null) ?? context.fmt.dayLong(d);

  CalendarView _view = CalendarView.month;
  late DateTime _anchor;
  late DateTime _selected;
  late DateTime _now;
  Timer? _ticker;
  int _scrollRequest = 0;

  @override
  void initState() {
    super.initState();
    _now = ref.read(clockProvider).now();
    _anchor = _selected = CalendarMath.day(_now);
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = ref.read(clockProvider).now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _setView(CalendarView v) {
    setState(() {
      _view = v;
      _anchor = _selected;
    });
    if (v != CalendarView.month) _scheduleScroll();
  }

  /// `setState` for the extension in `calendar_body.dart`.
  void _update(VoidCallback fn) => setState(fn);

  void _scheduleScroll() => setState(() => _scrollRequest++);

  void _step(int direction) {
    if (_showHijri && _view == CalendarView.month) {
      setState(() {
        _anchor = HijriMonth.step(_anchor, direction);
        _selected = HijriMonth.pick(_anchor, _now);
        _anchor = _selected;
      });
      return;
    }
    setState(() {
      _anchor = CalendarMath.step(_view, _anchor, direction);
      _selected = _view == CalendarView.month
          ? DateTime(_anchor.year, _anchor.month)
          : CalendarMath.day(_anchor);
      if (_view == CalendarView.month && _anchor.year == _now.year && _anchor.month == _now.month) {
        _selected = CalendarMath.day(_now);
      }
    });
  }

  void _today() {
    setState(() {
      _now = ref.read(clockProvider).now();
      _anchor = _selected = CalendarMath.day(_now);
    });
    if (_view != CalendarView.month) _scheduleScroll();
  }

  DateTime _defaultStart() {
    if (CalendarMath.sameDay(_selected, _now)) {
      return CalendarMath.atMinute(_selected, (_now.hour + 1).clamp(0, 23) * 60);
    }
    return CalendarMath.atMinute(_selected, 9 * 60);
  }

  void _newEvent(DateTime start, {String? taskId}) {
    context.push(
      Uri(
        path: Routes.eventNew,
        queryParameters: {'start': start.toIso8601String(), 'task': ?taskId},
      ).toString(),
    );
  }

  void _openEvent(EventOccurrence o) => context.push(Routes.event(o.event.id));

  void _openTask(TaskRow t) => context.push(Routes.task(t.id));

  void _scheduleTask(TaskRow t) => _newEvent(_defaultStart(), taskId: t.id);

  Future<void> _move(EventOccurrence o, DateTime newStart) async {
    final l10n = context.l10n;
    final repo = ref.read(eventsRepositoryProvider);
    // Apply the wall-clock change to the stored (series) start so that the
    // event keeps its local time even if the series crosses a DST change.
    final day = CalendarMath.day(newStart);
    final wallDelta =
        CalendarMath.wallMinute(newStart, day) - CalendarMath.wallMinute(o.start, day);
    final base = o.event.startAt.toLocal();
    final newBase = DateTime(base.year, base.month, base.day, base.hour, base.minute + wallDelta);
    final delta = newBase.difference(base);
    if (delta == Duration.zero) return;
    try {
      await repo.shift(o.event.id, delta);
    } on Exception {
      if (mounted) showMessage(context, l10n.errorSaveFailed);
      return;
    }
    if (!mounted) return;
    showUndoSnack(
      context,
      EventStyle.isRecurring(o.event) ? l10n.calendarSeriesMoved : l10n.calendarRescheduled,
      onUndo: () => repo.shift(o.event.id, -delta),
    );
  }

  String _title(BuildContext context) {
    final fmt = context.fmt;
    return switch (_view) {
      CalendarView.month =>
        _showHijri ? HijriMonth.title(context.l10n, _anchor) : fmt.monthYear(_anchor),
      CalendarView.week => () {
        final days = CalendarMath.weekDays(_anchor);
        return context.l10n.calendarWeekRange(fmt.dayShort(days.first), fmt.dayShort(days.last));
      }(),
      CalendarView.day => fmt.dayLong(_anchor),
      CalendarView.agenda => context.l10n.calendarWeekRange(
        fmt.dayShort(_anchor),
        fmt.dayShort(CalendarMath.addDays(_anchor, kAgendaDays - 1)),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final range = _showHijri && _view == CalendarView.month
        ? HijriMonth.range(_anchor)
        : CalendarMath.rangeFor(_view, _anchor);
    final occ = ref.watch(occurrencesProvider(range));
    final tasks = ref.watch(tasksDueProvider(range));
    final milestones = ref.watch(milestonesDueProvider(range)).value ?? const [];
    final atToday =
        CalendarMath.sameDay(_selected, _now) &&
        CalendarMath.sameDay(_anchor, CalendarMath.day(_now));

    return DeepFocusTealScope(
      child: Scaffold(
        backgroundColor: CalendarColors.backdropTop,
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: CalendarColors.backdrop),
          // The header stays put (title, + / Today, view tabs) while the body scrolls,
          // so the controls remain reachable after the day / week grid scrolls to now.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CalendarHeader(
                title: context.l10n.calendarTitle,
                view: _view,
                onView: _setView,
                onNew: () => _newEvent(_defaultStart()),
                // Dimmed while today is already shown, so a tap is never silently ignored.
                onToday: atToday ? null : _today,
                onBack: Navigator.of(context).canPop() ? () => Navigator.of(context).pop() : null,
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: AsyncValueView<List<EventOccurrence>>(
                        value: occ,
                        onRetry: () => ref.invalidate(occurrencesProvider(range)),
                        data: (events) => AsyncValueView<List<TaskRow>>(
                          value: tasks,
                          onRetry: () => ref.invalidate(tasksDueProvider(range)),
                          data: (dueTasks) => _body(context, events, dueTasks, milestones),
                        ),
                      ),
                    ),
                    // Clearance for the floating navigation bar.
                    SliverToBoxAdapter(
                      child: SizedBox(height: 176 + MediaQuery.viewPaddingOf(context).bottom),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// `<` Title `>` row shared by every view; the Hijri switch applies to the month.
  Widget _nav(BuildContext context) => CalendarNavRow(
    title: _title(context),
    onStep: _step,
    switchLabel: _hijri && _view == CalendarView.month
        ? (_showHijri
              ? context.fmt.monthYear(_anchor)
              : HijriMonth.title(context.l10n, DateTime(_anchor.year, _anchor.month, 15)))
        : null,
    onSwitch: _toggleHijri,
  );
}
