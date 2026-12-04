part of '../notification_plan.dart';

/// What the app remembers about a notification it handed to the OS.
class ScheduledRecord {
  const ScheduledRecord(this.signature, {this.fireAtUtcMs});

  factory ScheduledRecord.of(PlannedNotification n) => ScheduledRecord(
    n.signature,
    fireAtUtcMs: n.repeat == NotificationRepeat.none ? n.at.toUtc().millisecondsSinceEpoch : null,
  );

  final String signature;

  /// Delivery moment of a one-shot notification; null when repeating.
  final int? fireAtUtcMs;
}

/// Difference between what is scheduled and what is wanted.
class NotificationDiff {
  const NotificationDiff({required this.cancel, required this.schedule, required this.forget});
  final List<int> cancel;
  final List<PlannedNotification> schedule;

  /// One-shot notifications that were already delivered. They are only
  /// dropped from the record; cancelling would remove them from the tray.
  final List<int> forget;
  bool get isEmpty => cancel.isEmpty && schedule.isEmpty && forget.isEmpty;
}

/// [scheduled] maps the ids this app previously scheduled to their
/// records. Unchanged notifications are left untouched.
NotificationDiff diffNotifications(
  Map<int, ScheduledRecord> scheduled,
  List<PlannedNotification> desired,
  DateTime now,
) {
  final wanted = {for (final n in desired) n.id: n};
  final nowMs = now.toUtc().millisecondsSinceEpoch;
  final cancel = <int>[];
  final forget = <int>[];
  for (final e in scheduled.entries) {
    if (wanted.containsKey(e.key)) continue;
    final fire = e.value.fireAtUtcMs;
    (fire != null && fire <= nowMs ? forget : cancel).add(e.key);
  }
  return NotificationDiff(
    cancel: cancel,
    forget: forget,
    schedule: [
      for (final n in desired)
        if (scheduled[n.id]?.signature != n.signature) n,
    ],
  );
}
