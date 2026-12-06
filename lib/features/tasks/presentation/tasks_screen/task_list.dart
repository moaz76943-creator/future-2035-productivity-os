part of '../tasks_screen.dart';

class _TaskList extends ConsumerWidget {
  const _TaskList({required this.tab, required this.tasks, required this.projects});
  final TasksTab tab;
  final List<TaskRow> tasks;
  final Map<String, ProjectRow> projects;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (tasks.isEmpty) {
      return SliverToBoxAdapter(
        child: _TasksEmpty(
          tab: tab,
          title: tab == TasksTab.completed ? l10n.tasksViewCompleted : l10n.tasksEmptyTitle,
          message: switch (tab) {
            TasksTab.completed => l10n.tasksEmptyCompleted,
            TasksTab.archived => l10n.tasksEmptyArchived,
            TasksTab.inbox => l10n.tasksEmptyInbox,
            _ => l10n.tasksEmptyMessage,
          },
        ),
      );
    }
    final now = ref.watch(clockProvider).now();
    final groups = <(String, List<TaskRow>)>[];
    // What dropping a task on each group changes (only in grouped views).
    final drops = <Future<void> Function(TaskRow)?>[];
    final repo = ref.read(tasksRepositoryProvider);
    switch (tab) {
      case TasksTab.today:
        final start = Days.startOfDay(now);
        final overdue = tasks.where((t) => t.dueAt!.toLocal().isBefore(start)).toList();
        final today = tasks.where((t) => !t.dueAt!.toLocal().isBefore(start)).toList();
        if (overdue.isNotEmpty) groups.add((l10n.tasksSectionOverdue, overdue));
        if (today.isNotEmpty) groups.add((l10n.tasksSectionToday, today));
      case TasksTab.upcoming:
        final byDay = groupBy(tasks, (t) => Days.key(t.dueAt!.toLocal()));
        for (final e in byDay.entries) {
          groups.add((context.fmt.relativeDay(Days.fromKey(e.key), now), e.value));
        }
      case TasksTab.byProject:
        final g = groupBy(tasks, (t) => t.projectId);
        final keys = g.keys.toList()
          ..sort(
            (a, b) => a == null
                ? 1
                : b == null
                ? -1
                : (projects[a]?.name ?? '').compareTo(projects[b]?.name ?? ''),
          );
        for (final k in keys) {
          groups.add((k == null ? l10n.noProject : projects[k]?.name ?? l10n.noProject, g[k]!));
          drops.add((t) => repo.moveTask(t.id, projectId: Value(k)));
        }
      case TasksTab.byPriority:
        final g = groupBy(tasks, (t) => t.priority);
        for (final p in [4, 3, 2, 1, 0]) {
          if (g[p] case final list?) {
            groups.add((PriorityStyle.label(l10n, p), list));
            drops.add((t) => repo.moveTask(t.id, priority: Value(p)));
          }
        }
      case TasksTab.byCategory:
        final g = groupBy(tasks, (t) => t.category);
        final keys = g.keys.toList()
          ..sort((a, b) => a.isEmpty ? 1 : (b.isEmpty ? -1 : a.compareTo(b)));
        for (final k in keys) {
          groups.add((k.isEmpty ? l10n.tasksGroupNoCategory : k, g[k]!));
          drops.add((t) => repo.moveTask(t.id, category: Value(k)));
        }
      default:
        groups.add(('', tasks));
    }

    final children = <Widget>[];
    for (final (gi, (title, list)) in groups.indexed) {
      final drop = gi < drops.length ? drops[gi] : null;
      final groupChildren = <Widget>[];
      if (title.isNotEmpty) {
        groupChildren.add(
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              Space.page,
              Space.md,
              Space.page,
              Space.xs,
            ),
            child: Semantics(
              header: true,
              child: Text(
                '$title · ${context.fmt.number(list.length)}',
                style: context.text.labelLarge?.copyWith(color: context.lux.ink2),
              ),
            ),
          ),
        );
      }
      for (final t in list) {
        final tile = TaskTile(
          task: t,
          project: t.projectId == null ? null : projects[t.projectId],
          showProject: tab != TasksTab.byProject,
        );
        groupChildren.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page, vertical: Space.xxs),
            // In grouped views a long press lifts the task; drop it on another group.
            child: drop == null
                ? tile
                : LongPressDraggable<TaskRow>(
                    data: t,
                    feedback: Material(
                      elevation: 8,
                      borderRadius: BorderRadius.circular(Radii.lg),
                      child: SizedBox(
                        width: MediaQuery.sizeOf(context).width - 2 * Space.page,
                        child: tile,
                      ),
                    ),
                    childWhenDragging: Opacity(opacity: 0.35, child: tile),
                    child: tile,
                  ),
          ),
        );
      }
      if (drop == null) {
        children.addAll(groupChildren);
      } else {
        children.add(
          DragTarget<TaskRow>(
            onWillAcceptWithDetails: (d) => !list.contains(d.data),
            onAcceptWithDetails: (d) => unawaited(drop(d.data)),
            builder: (context, candidates, _) => AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              decoration: BoxDecoration(
                color: candidates.isEmpty
                    ? Colors.transparent
                    : ModuleHue.tasks.a.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(Radii.lg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: groupChildren,
              ),
            ),
          ),
        );
      }
    }
    return SliverList.list(children: children);
  }
}
