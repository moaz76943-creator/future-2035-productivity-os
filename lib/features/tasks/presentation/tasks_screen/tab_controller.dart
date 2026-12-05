part of '../tasks_screen.dart';

class _TabController extends Notifier<TasksTab> {
  @override
  TasksTab build() => TasksTab.today;
  void set(TasksTab t) => state = t;
}
