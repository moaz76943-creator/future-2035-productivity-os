import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/backup/backup_service.dart';
import 'package:future_os/features/backup/application/backup_status.dart';
import 'package:future_os/features/backup/application/backup_ui.dart';
import 'package:future_os/features/flashcards/presentation/decks_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../settings/settings_test_utils.dart' show FakeBackupFiles, containerOf, pumpFrames;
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

  testWidgets('the shield opens the backup center with every backup action in one place', (
    tester,
  ) async {
    final env = TestEnv();
    await pumpScreen(tester, const DecksScreen(), env: env);
    await settle(tester);

    await tester.tap(find.byKey(const Key('backupShield')));
    await settle(tester);

    expect(find.byKey(const Key('backupCenterNow')), findsOneWidget);
    expect(find.byKey(const Key('backupCenterRestore')), findsOneWidget);
    expect(find.byKey(const Key('backupCenterAuto')), findsOneWidget);
    await closeEnv(tester, env);
  });

  testWidgets('"back up now" in the backup center really creates an encrypted file', (
    tester,
  ) async {
    // Regression: the sheet closed first and then ran the flow with its own
    // (already dead) context and ref, so the orange card did nothing at all.
    final files = FakeBackupFiles();
    final env = TestEnv();
    await pumpScreen(
      tester,
      const DecksScreen(),
      env: env,
      overrides: [
        backupFilesProvider.overrideWithValue(files),
        backupServiceProvider.overrideWithValue(
          BackupService(
            env.db,
            kdf: Argon2id(memory: 256, iterations: 1, parallelism: 1, hashLength: 32),
          ),
        ),
      ],
    );
    await settle(tester);

    await tester.tap(find.byKey(const Key('backupShield')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('backupCenterNow')));
    await pumpFrames(tester);

    // The password dialog is shown on top of the page.
    expect(find.byKey(const ValueKey('backup-password')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('backup-password')), 'long enough pw');
    await tester.enterText(find.byKey(const ValueKey('backup-password-confirm')), 'long enough pw');
    await tester.tap(find.text('Create'));
    await pumpFrames(tester, 10);
    await tester.tap(find.byKey(const Key('backupSave')));
    await pumpFrames(tester, 4);

    expect(files.savedName, endsWith('.$backupExtension'));
    expect(files.savedBytes!.sublist(0, 4), BackupService.magic);
    expect(find.byIcon(Icons.verified_user_rounded), findsOneWidget);
    await closeEnv(tester, env);
  });

  testWidgets('"restore" in the backup center opens the file picker flow', (tester) async {
    final files = FakeBackupFiles(picked: Uint8List.fromList(List.filled(64, 3)));
    final env = TestEnv();
    await pumpScreen(
      tester,
      const DecksScreen(),
      env: env,
      overrides: [backupFilesProvider.overrideWithValue(files)],
    );
    await settle(tester);

    await tester.tap(find.byKey(const Key('backupShield')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('backupCenterRestore')));
    await pumpFrames(tester);

    expect(find.text('Continue'), findsOneWidget);
    await closeEnv(tester, env);
  });

  testWidgets('a backup needs no password and can be shared to any app', (tester) async {
    final files = FakeBackupFiles();
    final env = TestEnv();
    await pumpScreen(
      tester,
      const DecksScreen(),
      env: env,
      overrides: [
        backupFilesProvider.overrideWithValue(files),
        backupServiceProvider.overrideWithValue(
          BackupService(
            env.db,
            kdf: Argon2id(memory: 256, iterations: 1, parallelism: 1, hashLength: 32),
          ),
        ),
      ],
    );
    await settle(tester);

    await tester.tap(find.byKey(const Key('backupShield')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('backupCenterNow')));
    await pumpFrames(tester);
    // Both password fields stay empty: no password.
    await tester.tap(find.text('Create'));
    await pumpFrames(tester, 10);
    await tester.tap(find.byKey(const Key('backupShare')));
    await pumpFrames(tester, 4);

    expect(files.savedName, isNull);
    expect(files.sharedName, endsWith('.$backupExtension'));
    expect(BackupService.needsPassword(files.sharedBytes!), isFalse);
    expect(find.byIcon(Icons.verified_user_rounded), findsOneWidget);
    await closeEnv(tester, env);
  });
}
