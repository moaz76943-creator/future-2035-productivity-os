import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/core_providers.dart';

/// When the user last saved a backup *file* (the copy that survives a lost or
/// broken phone). The automatic daily copies stay on the phone, so they do not
/// count here.
const lastBackupKey = 'backup.lastFile';
const _firstSeenKey = 'backup.firstSeen';
const _snoozeKey = 'backup.snoozeUntil';

/// A backup older than this (or none at all) makes the shield ask for one.
const backupStaleDays = 14;

/// Days to wait after install before the home page first asks.
const backupFirstAskDays = 3;

/// Days a dismissed reminder stays quiet.
const backupSnoozeDays = 7;

DateTime? _parse(String? v) => v == null ? null : DateTime.tryParse(v)?.toLocal();

bool backupIsStale(DateTime? last, DateTime now) =>
    last == null || now.difference(last).inDays >= backupStaleDays;

/// The time of the last saved backup file; null when there never was one.
final lastBackupProvider = StreamProvider<DateTime?>(
  (ref) => ref.watch(databaseProvider).watchValue(lastBackupKey).map(_parse),
);

/// Records that a backup file was just saved or shared.
Future<void> markBackupDone(AppDatabase db, DateTime now) =>
    db.writeValue(lastBackupKey, now.toUtc().toIso8601String());

/// Whether the home page should show its backup reminder now. The first call
/// on a fresh install only notes the date, so a new user is not nagged at once.
final backupNudgeProvider = FutureProvider.autoDispose<bool>((ref) async {
  final db = ref.watch(databaseProvider);
  final now = ref.watch(clockProvider).now();
  final last = await ref.watch(lastBackupProvider.future);
  if (!backupIsStale(last, now)) return false;
  final firstSeen = _parse(await db.readValue(_firstSeenKey));
  if (firstSeen == null) {
    await db.writeValue(_firstSeenKey, now.toUtc().toIso8601String());
    return false;
  }
  if (now.difference(firstSeen).inDays < backupFirstAskDays) return false;
  final snooze = _parse(await db.readValue(_snoozeKey));
  return snooze == null || now.isAfter(snooze);
});

/// "Not now": stays quiet for [backupSnoozeDays] days.
Future<void> snoozeBackupNudge(AppDatabase db, DateTime now) => db.writeValue(
  _snoozeKey,
  now.add(const Duration(days: backupSnoozeDays)).toUtc().toIso8601String(),
);
