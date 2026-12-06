part of '../tasks_screen.dart';

class _TabController extends Notifier<TasksTab> {
  @override
  TasksTab build() => TasksTab.today;
  void set(TasksTab t) => state = t;
}

/// The due date a task created on [tab] starts with: today on Today/Overdue,
/// tomorrow on Upcoming, none elsewhere. Without it the new task would land
/// in the Inbox and not show in the list the user is looking at.
DateTime? _dueForTab(TasksTab tab, DateTime now) => switch (tab) {
  TasksTab.today || TasksTab.overdue => Days.startOfDay(now),
  TasksTab.upcoming => Days.addDays(Days.startOfDay(now), 1),
  _ => null,
};

/// Route of the full task editor, pre-filled like [_dueForTab].
String _newTaskRoute(TasksTab tab, DateTime now, {String? projectId}) {
  final due = _dueForTab(tab, now);
  final query = [
    if (due != null) 'due=${Uri.encodeQueryComponent(due.toIso8601String())}',
    if (projectId != null) 'project=$projectId',
  ];
  return query.isEmpty ? Routes.taskNew : '${Routes.taskNew}?${query.join('&')}';
}
