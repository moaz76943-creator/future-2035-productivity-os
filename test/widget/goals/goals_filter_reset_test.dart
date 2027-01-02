import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/goals/data/goals_repository.dart';
import 'package:future_os/features/goals/presentation/goals_screen.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

void main() {
  testWidgets('a filter with no matches offers reset in place', (tester) async {
    final env = TestEnv();
    final repo = GoalsRepository(env.db, env.clock);
    await tester.runAsync(
      () => repo.create(title: 'Read daily', period: GoalPeriod.daily),
    );
    await pumpScreen(tester, const GoalsScreen(), env: env);
    await settle(tester);
    expect(find.text('Read daily'), findsOneWidget);

    await tester.tap(find.text('Weekly'));
    await settle(tester);
    expect(find.text('No goals match this filter'), findsOneWidget);
    expect(find.text('Read daily'), findsNothing);

    await tester.tap(find.text('Reset filters'));
    await settle(tester);
    expect(find.text('Read daily'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await closeEnv(tester, env);
  });
}
