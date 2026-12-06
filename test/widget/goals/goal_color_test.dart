import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/widgets/glass_kit/glass_kit.dart';
import 'package:future_os/features/goals/data/goals_repository.dart';
import 'package:future_os/features/goals/presentation/goals_screen.dart';
import 'package:future_os/features/goals/presentation/widgets/goal_editor_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

void main() {
  testWidgets('a coloured goal is a tone card; a plain goal stays white', (tester) async {
    final env = TestEnv();
    final repo = GoalsRepository(env.db, env.clock);
    await tester.runAsync(() async {
      await repo.create(title: 'Read daily', period: GoalPeriod.daily, color: 0xFF3E94D8);
      await repo.create(title: 'Walk more', period: GoalPeriod.weekly);
    });
    await pumpScreen(tester, const GoalsScreen(), env: env);
    await settle(tester);

    expect(find.text('Read daily'), findsOneWidget);
    expect(find.byType(GlassToneSurface), findsOneWidget);
    expect(tester.widget<Text>(find.text('Read daily')).style?.color, Colors.white);
    expect(tester.widget<Text>(find.text('Walk more')).style?.color, isNot(Colors.white));
    expect(tester.takeException(), isNull);
    await closeEnv(tester, env);
  });

  testWidgets('the goal editor saves the chosen colour', (tester) async {
    final env = TestEnv();
    final repo = GoalsRepository(env.db, env.clock);
    final id = (await tester.runAsync(
      () => repo.create(title: 'Pick me', period: GoalPeriod.weekly),
    ))!;
    final goal = (await tester.runAsync(() => repo.watchGoal(id).first))!;
    await pumpScreen(
      tester,
      Scaffold(body: GoalEditorSheet(goal: goal)),
      env: env,
    );
    await settle(tester);

    expect(find.byType(GlassSheetHeader), findsOneWidget);
    final picker = find.byKey(const Key('goalTonePicker'));
    await tester.ensureVisible(picker);
    await tester.tap(find.byKey(const Key('glassTone5')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('goal-save')));
    await settle(tester);
    expect(
      (await tester.runAsync(() => repo.watchGoal(id).first))!.color,
      GlassTones.palette[4].toARGB32(),
    );
    await closeEnv(tester, env);
  });
}
