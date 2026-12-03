/// The numbers of a quiet weekly recap, derived only from the week's stored
/// focus data. Pure Dart: the card and the share text read it, nothing else.
class WeeklyRecap {
  const WeeklyRecap({required this.focusMinutes, required this.activeDays, this.topProject});

  /// Whole minutes of measured focus in the week (at least 1).
  final int focusMinutes;

  /// Days of the week with any focus (a calm "streak" of the week).
  final int activeDays;

  /// The project with the most focus time, or null when none is named.
  final String? topProject;

  /// Null when the week holds under a minute of focus: no empty recap card.
  static WeeklyRecap? from({
    required int focusSeconds,
    required Iterable<double> dailyMinutes,
    required Iterable<({String name, int seconds})> projects,
  }) {
    if (focusSeconds < 60) return null;
    ({String name, int seconds})? top;
    for (final p in projects) {
      if (p.name.trim().isEmpty || p.seconds <= 0) continue;
      if (top == null || p.seconds > top.seconds) top = p;
    }
    return WeeklyRecap(
      focusMinutes: focusSeconds ~/ 60,
      activeDays: dailyMinutes.where((m) => m > 0).length,
      topProject: top?.name.trim(),
    );
  }
}
