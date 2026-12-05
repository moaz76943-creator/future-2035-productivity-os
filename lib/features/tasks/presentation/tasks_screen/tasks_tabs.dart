part of '../tasks_screen.dart';

/// Filter capsules: the selected view glows turquoise inside a gold rim, the
/// others are pearl glass. The four everyday views come first; the rest sit
/// behind one "more" capsule. The row scrolls sideways when labels are long.
class _TabsRow extends ConsumerWidget {
  const _TabsRow({required this.tab});

  final TasksTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    String label(TasksTab t) => switch (t) {
      TasksTab.today => l10n.tasksViewToday,
      TasksTab.inbox => l10n.tasksViewInbox,
      TasksTab.archived => l10n.tasksViewArchived,
      TasksTab.upcoming => l10n.tasksViewUpcoming,
      TasksTab.all => l10n.tasksViewAll,
      TasksTab.overdue => l10n.tasksViewOverdue,
      TasksTab.completed => l10n.tasksViewCompleted,
      TasksTab.byProject => l10n.tasksViewByProject,
      TasksTab.byPriority => l10n.tasksViewByPriority,
      TasksTab.byCategory => l10n.tasksViewByCategory,
    };
    IconData icon(TasksTab t) => switch (t) {
      TasksTab.today => Icons.edit_calendar_outlined,
      TasksTab.overdue => Icons.schedule_rounded,
      TasksTab.completed => Icons.check_circle_outline_rounded,
      _ => Icons.grid_view_rounded,
    };
    // Everyday views as capsules; inbox, upcoming and the grouped views stay one tap away under More.
    const main = [TasksTab.today, TasksTab.overdue, TasksTab.completed, TasksTab.all];
    final extra = [
      for (final t in TasksTab.values)
        if (!main.contains(t)) t,
    ];
    final inExtra = extra.contains(tab);
    return SizedBox(
      height: 58,
      child: ListView(
        key: const Key('tasksTabs'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Space.page, vertical: Space.xs),
        children: [
          for (final t in main)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: Space.xs),
              child: _FilterCapsule(
                label: label(t),
                icon: icon(t),
                selected: t == tab,
                onSelected: () => ref.read(tasksTabProvider.notifier).set(t),
              ),
            ),
          PopupMenuButton<TasksTab>(
            key: const Key('tasksMoreViews'),
            tooltip: l10n.actionMore,
            padding: EdgeInsets.zero,
            onSelected: (t) => ref.read(tasksTabProvider.notifier).set(t),
            itemBuilder: (_) => [
              for (final t in extra)
                CheckedPopupMenuItem(value: t, checked: t == tab, child: Text(label(t))),
            ],
            // Round "more" button; it names the chosen view when one of the extras is open.
            child: DecoratedBox(
              decoration: _glassDecoration(radius: 999),
              child: SizedBox(
                height: 44,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: inExtra ? Space.md : Space.sm),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.more_horiz_rounded, size: 22, color: _bodyInk),
                      if (inExtra) ...[
                        const SizedBox(width: Space.xs),
                        Text(
                          label(tab),
                          maxLines: 1,
                          softWrap: false,
                          style: context.text.labelLarge?.copyWith(
                            color: _bodyInk,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One capsule. A real [ChoiceChip] (transparent) sits on the drawn glass, so
/// taps, focus and semantics stay standard.
class _FilterCapsule extends StatelessWidget {
  const _FilterCapsule({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : _bodyInk;
    // A chip's own Material is opaque (canvas colour): make it clear so the glass shows through.
    final theme = Theme.of(context);
    final chip = Theme(
      data: theme.copyWith(canvasColor: Colors.transparent),
      child: ChoiceChip(
        avatar: Icon(icon, size: 20, color: fg),
        label: Text(label, maxLines: 1, softWrap: false),
        labelStyle: context.text.labelLarge?.copyWith(color: fg, fontWeight: FontWeight.w700),
        selected: selected,
        onSelected: (_) => onSelected(),
        showCheckmark: false,
        backgroundColor: Colors.transparent,
        selectedColor: Colors.transparent,
        color: const WidgetStatePropertyAll(Colors.transparent),
        side: BorderSide.none,
        elevation: 0,
        pressElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: Space.xs),
        labelPadding: const EdgeInsetsDirectional.only(start: Space.xxs, end: Space.xs),
      ),
    );
    final glass = selected
        ? _GoldRim(
            width: 1.6,
            glow: true,
            child: DecoratedBox(
              decoration: const BoxDecoration(gradient: _tealGradient),
              child: chip,
            ),
          )
        : DecoratedBox(decoration: _glassDecoration(radius: 999), child: chip);
    return glass;
  }
}
