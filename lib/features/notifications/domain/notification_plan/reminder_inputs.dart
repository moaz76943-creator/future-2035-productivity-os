part of '../notification_plan.dart';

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
