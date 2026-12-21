/// Study streaks from the days on which the user studied (pure, no I/O).
///
/// This is the one rule both study surfaces count by. The flashcards
/// activity derives its days from card reviews, focus sessions and
/// games, while the languages return system records its own sessions
/// and declared rest days; those are different facts about different
/// work, and merging the sources would be a product decision, not a
/// refactor. What must not differ is the arithmetic on top of them,
/// and it did: each surface carried its own walk backwards from today,
/// with the shield spacing and the "today isn't over yet" grace written
/// twice and already drifting around rest days. [currentOrdinals] is
/// that walk, once, and rest days are a parameter rather than a second
/// implementation.
abstract final class StudyStreak {
  /// Consecutive study days ending today, or ending yesterday when today has
  /// no study yet (the streak is still alive until the day is over).
  ///
  /// With [shield] one missed day per 7 is forgiven (streak shield), as long
  /// as the day before it was a study day: a busy day doesn't wipe out weeks.
  static int current(Set<DateTime> days, DateTime today, {bool shield = false}) =>
      currentOrdinals(
        {for (final d in days) _ordinal(d)},
        _ordinal(_day(today)),
        shield: shield,
      );

  /// The same walk over civil day ordinals, for callers that already keep
  /// their days that way and for the return system, whose rest days pause
  /// a run without growing it.
  ///
  /// A rest day only pauses a run that already exists: rest before the
  /// first study day earns nothing, and a shielded miss needs study or
  /// rest before it for the same reason. Without [isRest] this is exactly
  /// the flashcards rule, which the tests on both sides hold it to.
  static int currentOrdinals(
    Set<int> studied,
    int today, {
    bool shield = false,
    bool Function(int day)? isRest,
  }) {
    bool rest(int d) => isRest?.call(d) ?? false;
    final days = {for (final d in studied) if (d <= today) d};
    final earliest = days.isEmpty ? null : days.reduce((a, b) => a < b ? a : b);
    var d = today;
    if (!days.contains(d) && !rest(d)) d--; // today isn't over yet
    var n = 0;
    int? shielded;
    while (true) {
      if (days.contains(d)) {
        n++;
      } else if (rest(d) && earliest != null && earliest < d) {
        // Declared rest: pause, don't grow.
      } else if (shield &&
          (days.contains(d - 1) || rest(d - 1)) &&
          (shielded == null || shielded - d >= 7) &&
          earliest != null &&
          earliest < d) {
        shielded = d; // one forgiven miss per seven days
      } else {
        break;
      }
      if (today - --d > 3660) break; // corrupt-state guard
    }
    return n;
  }

  /// Longest run of consecutive days. Plain consecutive days on purpose:
  /// the return system keeps its own stored best, because a best that
  /// counted shields could shrink when old records age out, and a number
  /// the learner earned should not move backwards.
  static int best(Set<DateTime> days) {
    var best = 0;
    for (final d in days) {
      if (days.contains(_add(d, -1))) continue; // not the start of a run
      var n = 0;
      var x = d;
      while (days.contains(x)) {
        n++;
        x = _add(x, 1);
      }
      if (n > best) best = n;
    }
    return best;
  }

  /// Local calendar day (midnight), used as the set key.
  static DateTime day(DateTime t) => _day(t.toLocal());

  static DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

  /// Civil fields to an ordinal, so a day across a clock change still
  /// counts once. The epoch does not matter; only differences are read.
  static int _ordinal(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;

  /// Calendar-field arithmetic, safe across DST changes.
  static DateTime _add(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);
}
