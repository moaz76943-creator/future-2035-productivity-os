import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/providers/core_providers.dart';
import 'package:future_os/features/backup/application/backup_status.dart';

import '../../helpers.dart';

void main() {
  test(
    'the home reminder waits, asks when stale, and stays quiet after a backup or a snooze',
    () async {
      final env = TestEnv();
      addTearDown(env.dispose);
      // Each check is a fresh look at the home page, like opening the app again.
      Future<bool> nudge() async {
        final c = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(env.db),
            clockProvider.overrideWithValue(env.clock),
          ],
        );
        c.listen(backupNudgeProvider, (_, _) {});
        final r = await c.read(backupNudgeProvider.future);
        c.dispose();
        return r;
      }

      // A fresh install is not nagged; the first look only notes the date.
      expect(await nudge(), isFalse);
      env.clock.advance(const Duration(days: 2));
      expect(await nudge(), isFalse);
      env.clock.advance(const Duration(days: 2));
      expect(await nudge(), isTrue);

      // "Not now" keeps it quiet for a week, then it asks again.
      await snoozeBackupNudge(env.db, env.clock.now());
      expect(await nudge(), isFalse);
      env.clock.advance(const Duration(days: backupSnoozeDays + 1));
      expect(await nudge(), isTrue);

      // Saving a backup file silences it until the copy is two weeks old.
      await markBackupDone(env.db, env.clock.now());
      expect(await nudge(), isFalse);
      env.clock.advance(const Duration(days: backupStaleDays + 1));
      expect(await nudge(), isTrue);
      expect(backupIsStale(null, env.clock.now()), isTrue);
    },
  );
}
