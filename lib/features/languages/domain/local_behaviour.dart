/// Behaviour counted on the phone, for the phone, and sent nowhere.
///
/// Until a real learner exists, every claim about return and completion
/// is UNKNOWN, and this file does not change that. What it changes is
/// that when a learner does exist, the evidence is already being kept —
/// locally, in aggregate, with no identifier, no timestamp finer than a
/// civil day, no library, and no network call anywhere near it. The
/// counters answer the questions the return system was built on: do
/// sessions that start also finish, does a learner come back after an
/// absence, and does the sentence-to-verb journey get walked or only
/// opened. Nothing here can name a person, a sentence or a verb; a
/// counter that could would be a diary, and this app keeps none.
///
/// The shape mirrors daily_return.dart on purpose: pure Dart, civil
/// ordinal days, one event counted once under the identity its session
/// minted, and the same two-slot CRC persistence, so a torn write loses
/// at most the newest count and never the history.
library;

import 'dart:convert';

import 'daily_return.dart' show crc32;

/// What one finished or abandoned unit of work was. The journey kinds are
/// separate because "opened the verb page" and "answered its question"
/// are different facts, and merging them would flatter the funnel.
enum BehaviourKind {
  lessonStarted,
  lessonCompleted,
  reviewStarted,
  reviewCompleted,
  verbJourneyOpened,
  verbJourneyAnswered,
  verbJourneyReturned,
}

/// Aggregate counters, by civil day where the day matters.
///
/// Sessions and journeys are totals; returns need days, because a return
/// is a gap: studying again after at least one full day away. The last
/// study day and the longest gap are kept, never the list of days —
/// ReturnState already holds the days for the streak, and duplicating
/// them here would keep the same diary twice.
class LocalBehaviour {
  LocalBehaviour();

  static const eventIdKeepDays = 400;

  final _totals = <BehaviourKind, int>{};
  final _events = <String, int>{};
  int? lastStudyDay;
  int returnsAfterAbsence = 0;
  int longestGapDays = 0;

  int of(BehaviourKind kind) => _totals[kind] ?? 0;

  /// Started sessions that also finished, as a ratio in [0, 1], or null
  /// where nothing has started: a completion rate over zero sessions is
  /// not 0% and not 100%, it is unknown, and it says so.
  double? get lessonCompletionRate {
    final started = of(BehaviourKind.lessonStarted);
    if (started == 0) return null;
    return (of(BehaviourKind.lessonCompleted) / started).clamp(0.0, 1.0);
  }

  double? get reviewCompletionRate {
    final started = of(BehaviourKind.reviewStarted);
    if (started == 0) return null;
    return (of(BehaviourKind.reviewCompleted) / started).clamp(0.0, 1.0);
  }

  /// Opened verb journeys that reached an answer, same honesty rule.
  double? get verbJourneyAnswerRate {
    final opened = of(BehaviourKind.verbJourneyOpened);
    if (opened == 0) return null;
    return (of(BehaviourKind.verbJourneyAnswered) / opened).clamp(0.0, 1.0);
  }

  /// One event, counted once. [eventId] is the identity the session
  /// minted at its start, so a crash between finishing and saving, or a
  /// dispose that records beside an earlier call, cannot double-count.
  /// Returns whether this call counted.
  bool record(String eventId, BehaviourKind kind, int civilToday) {
    if (_events.containsKey(eventId)) return false;
    _events[eventId] = civilToday;
    _events.removeWhere((_, d) => civilToday - d > eventIdKeepDays);
    _totals[kind] = of(kind) + 1;
    if (kind == BehaviourKind.lessonCompleted ||
        kind == BehaviourKind.reviewCompleted) {
      _noteStudyDay(civilToday);
    }
    return true;
  }

  void _noteStudyDay(int today) {
    final last = lastStudyDay;
    if (last == null || today > last) {
      if (last != null) {
        final gap = today - last;
        // A return is coming back after at least one whole day away.
        // Yesterday-to-today is a streak, not a return, and counting it
        // as one would make every faithful learner look like a rescue.
        if (gap >= 2) returnsAfterAbsence++;
        if (gap > longestGapDays) longestGapDays = gap;
      }
      lastStudyDay = today;
    }
  }

  String toJson() => jsonEncode({
    'v': 1,
    'totals': {for (final e in _totals.entries) e.key.name: e.value},
    'events': _events,
    'last_study_day': lastStudyDay,
    'returns': returnsAfterAbsence,
    'longest_gap': longestGapDays,
  });

  static LocalBehaviour fromJson(String raw) {
    final m = jsonDecode(raw) as Map<String, Object?>;
    final b = LocalBehaviour()
      ..lastStudyDay = (m['last_study_day'] as num?)?.toInt()
      ..returnsAfterAbsence = (m['returns'] as num?)?.toInt() ?? 0
      ..longestGapDays = (m['longest_gap'] as num?)?.toInt() ?? 0;
    ((m['totals'] as Map<String, Object?>?) ?? const {}).forEach((k, v) {
      final kind = BehaviourKind.values.where((e) => e.name == k).firstOrNull;
      if (kind != null) b._totals[kind] = (v! as num).toInt();
    });
    ((m['events'] as Map<String, Object?>?) ?? const {}).forEach(
      (k, v) => b._events[k] = (v! as num).toInt(),
    );
    return b;
  }
}

// The same two-slot rule as the return state: alternate slots, raise the
// sequence, take the newest slot whose checksum verifies.
String encodeBehaviourSlot(LocalBehaviour state, int seq) {
  final payload = state.toJson();
  return jsonEncode({'seq': seq, 'crc': crc32(payload), 'payload': payload});
}

(LocalBehaviour?, int) decodeBehaviourSlots(String? a, String? b) {
  (LocalBehaviour?, int) best = (null, 0);
  for (final raw in [a, b]) {
    if (raw == null || raw.isEmpty) continue;
    try {
      final m = jsonDecode(raw) as Map<String, Object?>;
      final payload = m['payload'] as String;
      final seq = (m['seq'] as num).toInt();
      if (crc32(payload) != (m['crc'] as num).toInt()) continue;
      if (seq > best.$2) best = (LocalBehaviour.fromJson(payload), seq);
    } on Object {
      continue; // a torn slot loses to the intact one
    }
  }
  return best;
}
