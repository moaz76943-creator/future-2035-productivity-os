import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/tasks/presentation/tasks_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import 'widget_helpers.dart';

void main() {
  testWidgets('the Tasks menu offers a share entry next to import and export', (tester) async {
    final env = TestEnv();
    await pumpScreen(tester, const TasksScreen(), localeTag: 'ar', env: env);
    await tester.tap(find.byKey(const Key('tasksSortMenu')));
    await tester.pumpAndSettle(); // the menu's open animation
    expect(find.byKey(const Key('tasksShare')), findsOneWidget);
    expect(find.byKey(const Key('tasksTransfer')), findsOneWidget);
    await closeEnv(tester, env);
  });
}
