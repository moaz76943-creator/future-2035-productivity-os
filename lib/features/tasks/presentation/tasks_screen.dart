import 'dart:async';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/routing/routes.dart';
import '../../../app/shell/app_shell.dart';
import '../../../core/database/app_database.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/surfaces.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/theme/deep_focus_visuals.dart';
import '../../../core/widgets/deep_focus_glass.dart';
import '../../../core/widgets/glass_kit/glass_art.dart';
import '../../../core/widgets/glass_kit/glass_title_header.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/time/clock.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/share_text.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../engagement/presentation/engagement_share.dart';
import '../../projects/application/projects_providers.dart';
import '../application/tasks_providers.dart';
import '../data/tasks_repository.dart';
import 'tasks_transfer_sheet.dart';
import 'widgets/task_tile.dart';
import 'widgets/task_visuals.dart';
import '../../../core/design_system/components/app_sheet.dart';
import '../../../core/design_system/components/luminous_glass_card.dart';

part 'tasks_screen/filter_sheet.dart';
part 'tasks_screen/glass_paint.dart';
part 'tasks_screen/quick_add.dart';
part 'tasks_screen/tab_controller.dart';
part 'tasks_screen/task_list.dart';
part 'tasks_screen/tasks_empty.dart';
part 'tasks_screen/tasks_header.dart';
part 'tasks_screen/tasks_scene.dart';
part 'tasks_screen/tasks_tabs.dart';

/// Presentation-level views. The first five map to [TaskView]; the grouped
/// views show all open tasks grouped by an attribute.
enum TasksTab {
  today,
  inbox,
  upcoming,
  all,
  overdue,
  completed,
  byProject,
  byPriority,
  byCategory,
  archived,
}

final tasksTabProvider = NotifierProvider<_TabController, TasksTab>(_TabController.new);

TaskView _viewFor(TasksTab t) => switch (t) {
  TasksTab.today => TaskView.today,
  TasksTab.upcoming => TaskView.upcoming,
  TasksTab.overdue => TaskView.overdue,
  TasksTab.completed => TaskView.completed,
  TasksTab.inbox => TaskView.inbox,
  TasksTab.archived => TaskView.archived,
  _ => TaskView.all,
};

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tab = ref.watch(tasksTabProvider);
    final base = ref.watch(taskFilterProvider);
    final filter = base.copyWith(view: _viewFor(tab));
    final tasks = ref.watch(tasksProvider(filter));
    final projects = ref.watch(projectsProvider(false)).value ?? const [];
    final byId = {for (final p in projects) p.id: p};
    final active =
        base.projectId != null ||
        base.minPriority != null ||
        base.category != null ||
        base.labelId != null ||
        base.sort != TaskSort.smart;

    // The + only returns as a floating button on the tabs without the quick-add bar.
    final fab = tab == TasksTab.completed || tab == TasksTab.archived;
    return DeepFocusTealScope(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: fab
            ? NavClearFab(
                child: DecoratedBox(
                  // Turquoise glow instead of the default (dark) elevation shadow.
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(color: Color(0x6614B8A6), blurRadius: 16, offset: Offset(0, 5)),
                    ],
                  ),
                  child: FloatingActionButton(
                    heroTag: 'tasks-fab',
                    tooltip: l10n.taskNew,
                    elevation: 0,
                    focusElevation: 0,
                    hoverElevation: 0,
                    highlightElevation: 0,
                    onPressed: () =>
                        context.push(_newTaskRoute(tab, ref.read(clockProvider).now())),
                    child: const Icon(Icons.add_rounded),
                  ),
                ),
              )
            : null,
        body: _TasksScene(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _TasksHeader(filterActive: active)),
              SliverToBoxAdapter(child: _TabsRow(tab: tab)),
              SliverToBoxAdapter(
                child: _QuickAdd(tab: tab, projectId: base.projectId),
              ),
              SliverAsyncValueView(
                value: tasks,
                onRetry: () => ref.invalidate(tasksProvider(filter)),
                data: (list) => _TaskList(tab: tab, tasks: list, projects: byId),
              ),
              SliverToBoxAdapter(
                child: SizedBox(height: _endSpace(context, fab: fab)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Space after the content, so the last row scrolls clear of the floating button,
/// the app's bottom bar and the system bar.
double _endSpace(BuildContext context, {required bool fab}) {
  final system = MediaQuery.viewPaddingOf(context).bottom;
  final shell = ShellScope.of(context) ? ShellScope.navHeightOf(context) + Space.md : 0.0;
  final button = fab ? 56.0 + 16 + Space.md : Space.lg;
  return math.max(120.0, shell + button) + system;
}

const _keep = Object();
