// Clean daily-return system (Omran, 2026-12-21): daily goal, kind streak,
// due reviews, a suggested lesson and drill, and one opt-in "come back
// tomorrow" reminder. Pure Dart, no Flutter, so CI can test it directly.
//
// Ethics by construction: no randomness, no chance rewards, no countdown,
// no penalty, no ads. The streak counts only study days; declared rest
// pauses it without growing it, one unplanned miss per seven days is
// forgiven (the StudyStreak shield rule), and a broken run never deletes
// progress. Built on what exists: DailyPath plans the lesson, FSRS decides
// what is due, ComebackPacing caps the dose after an absence. This file
// only decides how today is presented and remembered.
//
// Dates are civil local dates (ordinal days), recorded as the learner saw
// them and never reinterpreted. That is the whole timezone strategy: travel
// changes which civil date "now" is, but yesterday keeps the date it was
// earned on. Behaviour mirrors ../python/daily_return.py, tested 38/38
// there; test/unit/languages/daily_return_test.dart carries the same cases for CI.
//

import 'dart:convert';

import '../../flashcards/domain/comeback_pacing.dart';

/// Ordinal day (Python date.toordinal space) of a local civil date.
int civilOrdinal(DateTime local) =>
    DateTime.utc(local.year, local.month, local.day)
            .millisecondsSinceEpoch ~/
        86400000 +
    719163;

DateTime ordinalDate(int o) =>
    DateTime.utc(1970).add(Duration(days: o - 719163));

class DayRecord {
  DayRecord([this.items = 0, this.minutes = 0, this.reviews = 0]);
  int items, minutes, reviews;
}

class StreakInfo {
  const StreakInfo(this.current, this.total, this.best, this.studiedToday,
      this.restToday);
  final int current, total, best;
  final bool studiedToday, restToday;
}

class GoalInfo {
  const GoalInfo(this.status, this.minutes, this.target, this.ratio);
  final String status; // off | not_started | partial | done
  final int minutes, target;
  final double ratio;
}

class TodayStep {
  const TodayStep(this.kind,
      {this.count = 0,
      this.deferred = 0,
      this.seconds = 0,
      this.section,
      this.sections = const [],
      this.optional = false,
      this.comeback = false});
  final String kind; // reviews | lesson | drill
  final int count, deferred, seconds;
  final String? section;
  final List<String> sections;
  final bool optional, comeback;
}

class ReminderDecision {
  const ReminderDecision(this.date, this.minute, this.kind, this.due);
  final int date, minute, due; // civil ordinal; minute of day
  final String kind; // reviews | lesson
}

class ReturnState {
  ReturnState({
    this.goalMinutes = 15,
    this.reminderMinute,
    this.restWeekday,
    this.bestStreak = 0,
    this.lastSeen,
  });

  static const shieldEvery = 7;
  static const clockClampDays = 2;
  static const maxEventMinutes = 240;
  static const eventIdKeepDays = 400;

  /// Fixed rotation by civil date, over ContentSection ids the router
  /// actually opens ('exercises' and 'stories'; the model said 'writing'
  /// and 'story', which no route knows). No random anywhere: the same day always
  /// suggests the same drill, on every device and after every restart.
  static const drillRotation = [
    'grammar', 'listening', 'verbs', 'exercises', 'grammar', 'stories',
    'sentences'
  ];

  final days = <int, DayRecord>{};
  final rest = <int>{};
  final events = <String, int>{};
  int? lastSeen;
  int goalMinutes; // 0 = goal off
  int? reminderMinute; // null = reminders off (the default)
  int? restWeekday; // 0=Mon..6=Sun, optional
  int bestStreak;

  /// Effective today. Backwards by <=2 days (flight, clock tweak): stay on
  /// the last seen date, so a day can't be earned twice or un-earned. More
  /// than that means the clock was badly wrong and is now fixed, so accept
  /// the new date; future records stay but are ignored until they arrive.
  int observe(int civilToday) {
    final last = lastSeen;
    if (last != null && civilToday < last) {
      if (last - civilToday <= clockClampDays) return last;
      return lastSeen = civilToday;
    }
    lastSeen = last == null || civilToday > last ? civilToday : last;
    return civilToday;
  }

  /// One completed unit of work. The same [eventId] twice counts once:
  /// callers mint it when a session starts, so a crash between "finished"
  /// and "saved", or a double tap, cannot double-count.
  bool record(String eventId, int civilToday,
      {int items = 0, int minutes = 0, int reviews = 0}) {
    if (events.containsKey(eventId)) return false;
    final today = observe(civilToday);
    items = items < 0 ? 0 : items;
    reviews = reviews < 0 ? 0 : reviews;
    minutes = minutes.clamp(0, maxEventMinutes);
    if (items == 0 && minutes == 0 && reviews == 0) return false;
    final r = days.putIfAbsent(today, DayRecord.new);
    r.items += items;
    r.minutes += minutes;
    r.reviews += reviews;
    rest.remove(today); // studying on a rest day: study wins
    events[eventId] = today;
    events.removeWhere((_, d) => today - d > eventIdKeepDays);
    final cur = streak(today).current;
    if (cur > bestStreak) bestStreak = cur;
    return true;
  }

  bool declareRest(int civilToday) {
    final today = observe(civilToday);
    if (days.containsKey(today)) return false;
    rest.add(today);
    return true;
  }

  bool _isRest(int o) =>
      rest.contains(o) ||
      (restWeekday != null && ordinalDate(o).weekday - 1 == restWeekday);

  StreakInfo streak(int today) {
    final studied = days.keys.where((o) => o <= today).toSet();
    final earliest =
        studied.isEmpty ? null : studied.reduce((a, b) => a < b ? a : b);
    var d = today;
    if (!studied.contains(d) && !_isRest(d)) d--; // today isn't over yet
    var n = 0;
    int? lastShield;
    while (true) {
      if (studied.contains(d)) {
        n++;
      } else if (_isRest(d) && earliest != null && earliest < d) {
        // Declared rest: pause, don't grow.
      } else if ((studied.contains(d - 1) || _isRest(d - 1)) &&
          (lastShield == null || lastShield - d >= shieldEvery) &&
          earliest != null &&
          earliest < d) {
        lastShield = d; // one forgiven miss per seven days
      } else {
        break;
      }
      if (today - --d > 3660) break; // corrupt-state guard
    }
    return StreakInfo(n, studied.length, bestStreak > n ? bestStreak : n,
        studied.contains(today),
        !studied.contains(today) && _isRest(today));
  }

  int daysAway(int today) {
    final past = days.keys.where((o) => o < today);
    return past.isEmpty ? 0 : today - past.reduce((a, b) => a > b ? a : b);
  }

  GoalInfo goal(int today) {
    final r = days[today] ?? DayRecord();
    if (goalMinutes <= 0) return GoalInfo('off', r.minutes, 0, 0);
    final ratio = (r.minutes / goalMinutes).clamp(0.0, 1.0);
    final status = r.minutes >= goalMinutes
        ? 'done'
        : r.minutes > 0
            ? 'partial'
            : 'not_started';
    return GoalInfo(status, r.minutes, goalMinutes, ratio);
  }

  /// Today's steps from DailyPath + FSRS outputs: due reviews first
  /// (ComebackPacing caps them after an absence, the rest wait), then the
  /// lesson, then one optional drill. An empty queue drops its step;
  /// nothing is invented to fill it.
  List<TodayStep> plan(int today,
      {required int dueReviews,
      required int newItems,
      required int lessonSeconds,
      List<String> lessonSections = const []}) {
    final away = daysAway(today);
    final cap = ComebackPacing.dueCap(away);
    final steps = <TodayStep>[];
    final due = dueReviews < 0 ? 0 : dueReviews;
    if (due > 0) {
      final shown = cap == null || due < cap ? due : cap;
      steps.add(TodayStep('reviews',
          count: shown,
          deferred: due - shown,
          comeback: away > ComebackPacing.freeDays));
    }
    if (newItems > 0) {
      steps.add(TodayStep('lesson',
          count: newItems,
          seconds: lessonSeconds < 0 ? 0 : lessonSeconds,
          sections: lessonSections));
    }
    steps.add(TodayStep('drill',
        section: drillRotation[today % drillRotation.length],
        optional: true));
    return steps;
  }

  /// The single next reminder, re-planned on every app open like
  /// NotificationPlanner, so studying always cancels today's nudge. At
  /// most one a day, only at the time the learner chose, never on a rest
  /// day, and a passed moment gets no catch-up nag.
  ReminderDecision? reminder(int today, int nowMinute, int dueReviews,
      {bool lessonAvailable = true}) {
    final chosen = reminderMinute;
    if (chosen == null) return null;
    final minute = chosen.clamp(0, 24 * 60 - 1);
    for (var offset = 0; offset < 8; offset++) {
      final d = today + offset;
      if (days.containsKey(d) || _isRest(d)) continue;
      if (offset == 0 && minute <= nowMinute) continue;
      if (offset == 0 && dueReviews <= 0 && !lessonAvailable) continue;
      final reviews = offset == 0 && dueReviews > 0;
      return ReminderDecision(
          d, minute, reviews ? 'reviews' : 'lesson', reviews ? dueReviews : 0);
    }
    return null;
  }

  String toJson() => jsonEncode({
        'v': 1,
        'days': {
          for (final e in days.entries)
            '${e.key}': [e.value.items, e.value.minutes, e.value.reviews]
        },
        'rest': rest.toList()..sort(),
        'events': events,
        'last_seen': lastSeen,
        'goal': goalMinutes,
        'reminder': reminderMinute,
        'rest_weekday': restWeekday,
        'best': bestStreak,
      });

  static ReturnState fromJson(String raw) {
    final m = jsonDecode(raw) as Map<String, Object?>;
    final s = ReturnState(
      goalMinutes: (m['goal'] as num?)?.toInt() ?? 15,
      reminderMinute: (m['reminder'] as num?)?.toInt(),
      restWeekday: (m['rest_weekday'] as num?)?.toInt(),
      bestStreak: (m['best'] as num?)?.toInt() ?? 0,
      lastSeen: (m['last_seen'] as num?)?.toInt(),
    );
    ((m['days'] as Map<String, Object?>?) ?? const {}).forEach((k, v) {
      final l = (v! as List<Object?>).map((x) => (x! as num).toInt()).toList();
      s.days[int.parse(k)] = DayRecord(l[0], l[1], l[2]);
    });
    s.rest.addAll(((m['rest'] as List<Object?>?) ?? const []).map((x) => (x! as num).toInt()));
    ((m['events'] as Map<String, Object?>?) ?? const {}).forEach(
        (k, v) => s.events[k] = (v! as num).toInt());
    return s;
  }
}

// Two-slot persistence: the writer alternates slots and bumps the sequence,
// so a kill mid-write can only destroy the slot being written, and the
// reader takes the newest slot whose checksum verifies.
String encodeSlot(ReturnState state, int seq) {
  final payload = state.toJson();
  return jsonEncode({'seq': seq, 'crc': crc32(payload), 'payload': payload});
}

(ReturnState?, int) decodeSlots(String? a, String? b) {
  (ReturnState?, int) best = (null, 0);
  for (final raw in [a, b]) {
    if (raw == null || raw.isEmpty) continue;
    try {
      final m = jsonDecode(raw) as Map<String, Object?>;
      final payload = m['payload'] as String;
      final seq = (m['seq'] as num).toInt();
      if (crc32(payload) != (m['crc'] as num).toInt()) continue;
      if (seq > best.$2) best = (ReturnState.fromJson(payload), seq);
    } on Object {
      continue; // truncated or corrupt slot loses to the intact one
    }
  }
  return best;
}

final _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = c & 1 != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int crc32(String s) {
  var c = 0xFFFFFFFF;
  for (final byte in utf8.encode(s)) {
    c = _crcTable[(c ^ byte) & 0xFF] ^ (c >> 8);
  }
  return (c ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}
