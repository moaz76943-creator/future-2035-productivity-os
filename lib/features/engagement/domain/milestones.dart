import 'dart:convert';

enum MilestoneKind { streak, focusHours, cards }

/// A real achievement worth a quiet moment of pride (pure, no I/O).
class Milestone {
  const Milestone(this.kind, this.value);
  final MilestoneKind kind;

  /// Streak days, focus hours or reviewed cards.
  final int value;

  String get id => '${kind.name}$value';
}

abstract final class Milestones {
  static const streakSteps = [3, 7, 14, 30];
  static const focusHoursStep = 5;
  static const cardsStep = 100;

  /// Everything reached so far, the most valuable last.
  static List<Milestone> reached({
    required int streak,
    required int focusMinutes,
    required int reviews,
  }) => [
    if (focusMinutes >= focusHoursStep * 60) const Milestone(MilestoneKind.focusHours, focusHoursStep),
    if (reviews >= cardsStep) const Milestone(MilestoneKind.cards, cardsStep),
    for (final d in streakSteps)
      if (streak >= d) Milestone(MilestoneKind.streak, d),
  ];

  /// The one to show now, or null. Reaching a longer streak also retires the
  /// shorter ones, so the person never sees 3, 7 and 14 one after another.
  static Milestone? pending(List<Milestone> reached, Set<String> seen) {
    for (final m in reached.reversed) {
      if (!seen.contains(m.id)) return m;
    }
    return null;
  }

  /// The ids to remember once [m] was shown.
  static Set<String> retire(Milestone m, List<Milestone> reached) => {
    m.id,
    if (m.kind == MilestoneKind.streak)
      for (final r in reached)
        if (r.kind == MilestoneKind.streak && r.value <= m.value) r.id,
  };

  static String encode(Set<String> seen) => jsonEncode(seen.toList()..sort());

  static Set<String> decode(String? raw) {
    if (raw == null) return {};
    try {
      return {for (final v in jsonDecode(raw) as List<Object?>) v.toString()};
    } on Object {
      return {};
    }
  }
}
