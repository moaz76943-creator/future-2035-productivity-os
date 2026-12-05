import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/backup/application/backup_status.dart';
import 'package:future_os/features/flashcards/presentation/decks_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../settings/settings_test_utils.dart' show containerOf;
import '../widget_helpers.dart';

void main() {
  testWidgets('the cards screen has a backup shield: amber until a backup file is saved', (
    tester,
  ) async {
    final env = TestEnv();
    await pumpScreen(tester, const DecksScreen(), env: env);
    await settle(tester);

    expect(find.byKey(const Key('backupShield')), findsOneWidget);
    expect(find.byIcon(Icons.shield_outlined), findsOneWidget);
    expect(find.byIcon(Icons.verified_user_rounded), findsNothing);

    await tester.runAsync(() => markBackupDone(env.db, env.clock.now()));
    await settle(tester);
    expect(find.byIcon(Icons.verified_user_rounded), findsOneWidget);
    expect(containerOf(tester, DecksScreen).read(lastBackupProvider).value, isNotNull);

    // A backup that is two weeks old no longer counts: the shield asks again.
    await tester.runAsync(
      () => markBackupDone(
        env.db,
        env.clock.now().subtract(const Duration(days: backupStaleDays + 1)),
      ),
    );
    await settle(tester);
    expect(find.byIcon(Icons.shield_outlined), findsOneWidget);
    await closeEnv(tester, env);
  });
}
