import '../../../app/routing/routes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../settings/data/settings_repository.dart';
import 'notification_ids.dart';

enum NotificationChannelKind { reminders, focus }

/// How a planned notification repeats once delivered.
enum NotificationRepeat { none, daily, weekly }

/// One notification the app wants the OS to hold.
class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.channel,
    required this.title,
    required this.body,
    required this.at,
    this.repeat = NotificationRepeat.none,
    this.payload,
    this.tone,
  });

  final int id;
  final NotificationChannelKind channel;
  final String title;
  final String body;

  /// First delivery moment. For repeating notifications only the local
  /// time of day (and weekday for weekly) matters after the first one.
  final DateTime at;
  final NotificationRepeat repeat;

  /// In-app route opened when the notification is tapped.
  final String? payload;

  /// Raw sound resource for focus alerts (null = the phone's sound).
  final String? tone;

  /// Changes whenever anything visible or the timing changes, so the sync
  /// only reschedules what actually differs.
  String get signature {
    final local = at.toLocal();
    final when = switch (repeat) {
      NotificationRepeat.none => '${at.toUtc().millisecondsSinceEpoch}',
      NotificationRepeat.daily => 'd${local.hour * 60 + local.minute}',
      NotificationRepeat.weekly => 'w${local.weekday}:${local.hour * 60 + local.minute}',
    };
    return [when, channel.name, title, body, payload ?? '', tone ?? ''].join('\u0001');
  }

  @override
  String toString() => 'PlannedNotification($id, ${repeat.name}, $at)';
}

class TaskReminderInput {
  const TaskReminderInput({required this.id, required this.title, required this.reminderAt});
  final String id;
  final String title;
  final DateTime reminderAt;
}

class EventReminderInput {
  const EventReminderInput({
    required this.eventId,
    required this.title,
    required this.start,
    required this.reminderMinutes,
    this.allDay = false,
  });
  final String eventId;
  final String title;
  final DateTime start;
  final int reminderMinutes;
  final bool allDay;
}

class HabitReminderInput {
  const HabitReminderInput({
    required this.id,
    required this.name,
    required this.reminderMinute,
    required this.weekdays,
    this.paused = false,
  });
  final String id;
  final String name;

  /// Minutes after local midnight.
  final int reminderMinute;

  /// Bit 0 = Monday … bit 6 = Sunday.
  final int weekdays;
  final bool paused;
}

/// One prayer time; [name] is already in the notification language.
class PrayerReminderInput {
  const PrayerReminderInput({required this.index, required this.name, required this.at});
  final int index;
  final String name;
  final DateTime at;
}

/// The morning summary's numbers and the first prayer after it ([prayerName] is
/// already in the notification language).
class MorningBriefInput {
  const MorningBriefInput({
    required this.tasks,
    required this.cards,
    this.prayerName,
    this.prayerAt,
  });
  final int tasks;
  final int cards;
  final String? prayerName;
  final DateTime? prayerAt;
}

class ReminderInputs {
  const ReminderInputs({
    this.tasks = const [],
    this.events = const [],
    this.habits = const [],
    this.earliestReviewDue,
    this.prayers = const [],
    this.dailyRoundReady = false,
    this.morningBrief,
  });

  /// What the morning summary says (computed for [NotificationPlanner.morningBriefAt]).
  final MorningBriefInput? morningBrief;
  final List<PrayerReminderInput> prayers;

  /// At least four playable cards exist (the daily round can be played).
  final bool dailyRoundReady;
  final List<TaskReminderInput> tasks;
  final List<EventReminderInput> events;
  final List<HabitReminderInput> habits;

  /// Due moment of the earliest non-new flashcard, or null if none exist.
  final DateTime? earliestReviewDue;
}

/// Pure planning of all reminder notifications. No I/O.
abstract final class NotificationPlanner {
  /// Event occurrences are considered within this window.
  static const horizon = Duration(days: 14);

  /// Android caps pending alarms per app at 500; keep well below.
  static const maxScheduled = 400;

  static List<PlannedNotification> plan({
    required ReminderInputs inputs,
    required AppSettings settings,
    required DateTime now,
    required AppLocalizations l10n,
    required String Function(DateTime local) formatTime,
  }) {
    if (!settings.notificationsEnabled) return const [];
    final localNow = now.toLocal();
    final horizonEnd = localNow.add(horizon);
    final repeating = <PlannedNotification>[];
    final once = <PlannedNotification>[];

    // Tasks: user-set reminder moments are honoured exactly (no quiet hours).
    for (final t in inputs.tasks) {
      final at = t.reminderAt.toLocal();
      if (!at.isAfter(localNow)) continue;
      once.add(
        PlannedNotification(
          id: NotificationIds.task(t.id),
          channel: NotificationChannelKind.reminders,
          title: l10n.notifTaskTitle,
          body: t.title,
          at: at,
          payload: Routes.task(t.id),
        ),
      );
    }

    // Events: occurrence start minus the reminder offset (no quiet hours).
    for (final e in inputs.events) {
      final start = e.start.toLocal();
      final at = start.subtract(Duration(minutes: e.reminderMinutes));
      if (!at.isAfter(localNow) || at.isAfter(horizonEnd)) continue;
      once.add(
        PlannedNotification(
          id: NotificationIds.event(e.eventId, start),
          channel: NotificationChannelKind.reminders,
          title: l10n.notifEventTitle,
          body: e.allDay ? e.title : l10n.notifEventBody(e.title, formatTime(start)),
          at: at,
          payload: Routes.event(e.eventId),
        ),
      );
    }

    // Habits: repeating at the chosen minute, skipped inside quiet hours.
    for (final h in inputs.habits) {
      if (h.paused || h.weekdays & 0x7F == 0) continue;
      final minute = h.reminderMinute.clamp(0, 24 * 60 - 1);
      if (settings.inQuietHours(_atMinute(localNow, minute))) continue;
      if (h.weekdays & 0x7F == 0x7F) {
        repeating.add(
          PlannedNotification(
            id: NotificationIds.habit(h.id, 0),
            channel: NotificationChannelKind.reminders,
            title: l10n.notifHabitTitle,
            body: h.name,
            at: _nextAt(localNow, minute),
            repeat: NotificationRepeat.daily,
            payload: Routes.habit(h.id),
          ),
        );
        continue;
      }
      for (var wd = DateTime.monday; wd <= DateTime.sunday; wd++) {
        if (h.weekdays & (1 << (wd - 1)) == 0) continue;
        repeating.add(
          PlannedNotification(
            id: NotificationIds.habit(h.id, wd),
            channel: NotificationChannelKind.reminders,
            title: l10n.notifHabitTitle,
            body: h.name,
            at: _nextAt(localNow, minute, weekday: wd),
            repeat: NotificationRepeat.weekly,
            payload: Routes.habit(h.id),
          ),
        );
      }
    }

    // Flashcards: one reminder at the review minute on the first day on
    // which cards are actually due by then. Skipped inside quiet hours.
    final due = inputs.earliestReviewDue;
    if (due != null && settings.reviewReminderOn) {
      final minute = settings.reviewReminderMinute.clamp(0, 24 * 60 - 1);
      var at = _nextAt(localNow, minute);
      while (!at.isAfter(horizonEnd) && at.isBefore(due.toLocal())) {
        at = _atMinute(DateTime(at.year, at.month, at.day + 1), minute);
      }
      if (!at.isAfter(horizonEnd) && !settings.inQuietHours(at)) {
        once.add(
          PlannedNotification(
            id: NotificationIds.review,
            channel: NotificationChannelKind.reminders,
            title: l10n.notifReviewTitle,
            body: l10n.notifReviewBody,
            at: at,
            payload: Routes.flashcards,
          ),
        );
      }
    }

    // Daily game round: the next occurrence only, and only while it can be
    // played (four playable cards). Half an hour after the review time.
    if (inputs.dailyRoundReady && settings.dailyRoundReminderOn) {
      final minute = (settings.reviewReminderMinute + 30) % (24 * 60);
      final at = _nextAt(localNow, minute);
      if (!at.isAfter(horizonEnd) && !settings.inQuietHours(at)) {
        once.add(
          PlannedNotification(
            id: NotificationIds.dailyRound,
            channel: NotificationChannelKind.reminders,
            title: l10n.notifDailyRoundTitle,
            body: l10n.notifDailyRoundBody,
            at: at,
            payload: Routes.dailyRound,
          ),
        );
      }
    }

    // Morning summary at the chosen minute (the user picked it, so no quiet hours).
    final brief = inputs.morningBrief;
    if (brief != null && settings.morningBriefOn) {
      final prayerAt = brief.prayerAt;
      once.add(
        PlannedNotification(
          id: NotificationIds.morningBrief,
          channel: NotificationChannelKind.reminders,
          title: l10n.notifBriefTitle,
          body: [
            l10n.notifBriefTasks(brief.tasks),
            l10n.notifBriefCards(brief.cards),
            if (brief.prayerName != null && prayerAt != null)
              l10n.notifBriefPrayer(brief.prayerName!, formatTime(prayerAt.toLocal())),
          ].join(' · '),
          at: morningBriefAt(localNow, settings),
          payload: Routes.home,
        ),
      );
    }

    // Prayer times: exact, also inside quiet hours (Fajr usually is).
    for (final p in inputs.prayers) {
      final at = p.at.toLocal();
      if (!at.isAfter(localNow) || at.isAfter(horizonEnd)) continue;
      once.add(
        PlannedNotification(
          id: NotificationIds.prayer(at.year * 10000 + at.month * 100 + at.day, p.index),
          channel: NotificationChannelKind.reminders,
          title: l10n.prayerNotifTitle(p.name),
          body: l10n.prayerNotifBody(formatTime(at)),
          at: at,
          payload: Routes.home,
        ),
      );
    }

    once.sort((a, b) => a.at.compareTo(b.at));
    final out = [...repeating, ...once];
    // Ids are unique by construction except for accidental hash collisions;
    // keep the earliest entry for any repeated id.
    final seen = <int>{};
    out.retainWhere((n) => seen.add(n.id));
    return out.length > maxScheduled ? out.sublist(0, maxScheduled) : out;
  }

  /// The next morning summary moment.
  static DateTime morningBriefAt(DateTime now, AppSettings settings) =>
      _nextAt(now.toLocal(), settings.morningBriefMinute.clamp(0, 24 * 60 - 1));

  static DateTime _atMinute(DateTime day, int minute) =>
      DateTime(day.year, day.month, day.day, minute ~/ 60, minute % 60);

  /// Next local moment at [minute] (strictly after [now]), optionally on a
  /// specific [weekday]. Built from calendar fields, so DST-safe.
  static DateTime _nextAt(DateTime now, int minute, {int? weekday}) {
    for (var i = 0; i <= 7; i++) {
      final c = _atMinute(DateTime(now.year, now.month, now.day + i), minute);
      if (!c.isAfter(now)) continue;
      if (weekday != null && c.weekday != weekday) continue;
      return c;
    }
    return _atMinute(DateTime(now.year, now.month, now.day + 1), minute);
  }
}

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
