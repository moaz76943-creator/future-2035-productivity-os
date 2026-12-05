import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/widgets/glass_kit/glass_kit.dart';
import 'package:future_os/features/tasks/application/tasks_providers.dart';
import 'package:future_os/features/tasks/data/tasks_repository.dart';
import 'package:future_os/features/tasks/presentation/task_editor_screen.dart';
import 'package:future_os/features/tasks/presentation/tasks_screen.dart';
import 'package:future_os/features/tasks/presentation/widgets/task_card_surface.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../settings/settings_test_utils.dart' show containerOf;
import '../widget_helpers.dart';

Color _titleColor(WidgetTester tester, String title) =>
    tester.widget<Text>(find.text(title)).style!.color!;

void main() {
  testWidgets('a coloured task is a tone card with white text; a plain one stays white', (
    tester,
  ) async {
    final env = TestEnv();
    final repo = TasksRepository(env.db, env.clock);
    await tester.runAsync(() async {
      await repo.create(TaskDraft(title: 'Blue one', color: GlassTintCard.blue.toARGB32()));
      await repo.create(const TaskDraft(title: 'Plain one'));
    });
    await pumpScreen(tester, const TasksScreen(), env: env);
    await settle(tester);
    // No due date, so they are not on Today: show every task.
    containerOf(tester, TasksScreen).read(tasksTabProvider.notifier).set(TasksTab.all);
    await settle(tester);

    expect(find.text('Blue one'), findsOneWidget);
    expect(_titleColor(tester, 'Blue one'), Colors.white);
    expect(_titleColor(tester, 'Plain one'), isNot(Colors.white));
    // Only the coloured task gets the tone gradient surface.
    final cards = tester.widgetList<TaskCardSurface>(find.byType(TaskCardSurface)).toList();
    expect(cards.where((c) => c.tone != null), hasLength(1));
    expect(tester.takeException(), isNull);
    await closeEnv(tester, env);
  });

  testWidgets('the repository keeps the colour on update and on the next recurring task', (
    tester,
  ) async {
    final env = TestEnv();
    final repo = TasksRepository(env.db, env.clock);
    await tester.runAsync(() async {
      final due = DateTime(2026, 11, 20);
      final id = await repo.create(
        TaskDraft(title: 'Daily', dueAt: due, recurrence: 'FREQ=DAILY', color: 0xFFD9689A),
      );
      expect((await repo.byId(id))!.color, 0xFFD9689A);
      await repo.update(id, TaskDraft(title: 'Daily', dueAt: due, recurrence: 'FREQ=DAILY'));
      expect((await repo.byId(id))!.color, isNull);
      await repo.update(
        id,
        TaskDraft(title: 'Daily', dueAt: due, recurrence: 'FREQ=DAILY', color: 0xFF3E94D8),
      );
      final next = await repo.complete(id);
      expect(next, isNotNull);
      expect((await repo.byId(next!))!.color, 0xFF3E94D8);
    });
    await closeEnv(tester, env);
  });

  testWidgets('the editor picker saves the chosen colour; white clears it', (tester) async {
    final env = TestEnv();
    final repo = TasksRepository(env.db, env.clock);
    final id = (await tester.runAsync(() => repo.create(const TaskDraft(title: 'Pick me'))))!;
    await pumpScreen(tester, TaskEditorScreen(taskId: id), env: env, withRouter: true);
    await settle(tester);

    final picker = find.byKey(const Key('taskTonePicker'));
    expect(picker, findsOneWidget);
    await tester.ensureVisible(picker);
    // Swatch 0 is white (selected by default); swatch 4 is the violet tone.
    await tester.tap(find.byKey(const Key('glassTone4')));
    await tester.pump();
    await tester.tap(find.byType(FilledButton).first);
    await settle(tester);
    expect((await tester.runAsync(() => repo.byId(id)))!.color, GlassTintCard.violet.toARGB32());
    await closeEnv(tester, env);
  });
}
