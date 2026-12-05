import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/tasks/application/tasks_providers.dart';
import 'package:future_os/features/tasks/data/tasks_repository.dart';
import 'package:future_os/features/tasks/presentation/tasks_screen.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../settings/settings_test_utils.dart' show containerOf;
import '../widget_helpers.dart';

AppLocalizations _l10n(WidgetTester t) => AppLocalizations.of(t.element(find.byType(TasksScreen)));

void main() {
  for (final tag in ['en', 'ar', 'de']) {
    testWidgets('empty list shows the invitation and the add button on a small phone ($tag)', (
      tester,
    ) async {
      final env = TestEnv();
      await pumpScreen(
        tester,
        const TasksScreen(),
        localeTag: tag,
        env: env,
        size: const Size(320, 640),
      );
      await settle(tester);
      final l10n = _l10n(tester);

      expect(find.text(l10n.tasksEmptyMessage), findsOneWidget);
      expect(find.byKey(const Key('tasksEmptyAdd')), findsOneWidget);
      expect(find.text(l10n.tasksAddNewButton), findsOneWidget);
      // No text is clipped or overflowing (an overflow would be reported as an exception).
      expect(tester.takeException(), isNull);
      await env.dispose();
    });
  }

  testWidgets('the completed tab has no add button (the floating + takes over)', (tester) async {
    final env = TestEnv();
    await pumpScreen(tester, const TasksScreen(), env: env);
    await settle(tester);
    containerOf(tester, TasksScreen).read(tasksTabProvider.notifier).set(TasksTab.completed);
    await settle(tester);
    expect(find.byKey(const Key('tasksEmptyAdd')), findsNothing);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    await env.dispose();
  });

  testWidgets('sort menu changes the sort order of the task filter', (tester) async {
    final env = TestEnv();
    await pumpScreen(tester, const TasksScreen(), env: env);
    await settle(tester);
    final l10n = _l10n(tester);
    expect(containerOf(tester, TasksScreen).read(taskFilterProvider).sort, TaskSort.smart);

    await tester.tap(find.byKey(const Key('tasksSortMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckedPopupMenuItem<Object>, l10n.sortPriority));
    await settle(tester);
    expect(containerOf(tester, TasksScreen).read(taskFilterProvider).sort, TaskSort.priority);
    await env.dispose();
  });

  testWidgets('the big add button opens the editor with today as due date (Today tab)', (
    tester,
  ) async {
    final env = TestEnv();
    await pumpScreen(tester, const TasksScreen(), env: env, withRouter: true);
    await settle(tester);
    await tester.tap(find.byKey(const Key('tasksEmptyAdd')));
    await settle(tester);
    // Without a due date the new task would land in the Inbox and never show on Today.
    expect(find.textContaining('route:/task/new?due='), findsOneWidget);
    await env.dispose();
  });

  testWidgets('tapping the bar (not the text) and the + button adds a visible task', (
    tester,
  ) async {
    final env = TestEnv();
    await pumpScreen(tester, const TasksScreen(), env: env);
    await settle(tester);
    // The pencil sits outside the text field: the whole bar must still focus it.
    await tester.tap(find.byIcon(Icons.edit_note_rounded));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.enterText(find.byType(TextField).first, 'Plan the week');
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await settle(tester);
    expect(find.text('Plan the week'), findsOneWidget);
    await env.dispose();
  });
}
