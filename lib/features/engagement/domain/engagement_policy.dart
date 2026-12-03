import 'dart:convert';

/// What the app remembers about the gentle "rate / share" card (stored on the
/// phone only). The card is shown at most twice in the app's lifetime, and
/// never again once the person rated, shared or chose "don't ask again".
class EngagementState {
  const EngagementState({
    this.firstOpenAt,
    this.completed = false,
    this.shownCount = 0,
    this.lastShownAt,
  });

  /// First time the app was opened (starts the 48 hour wait).
  final DateTime? firstOpenAt;

  /// `engagement_prompt_completed`: rated, shared or "don't ask again".
  final bool completed;

  /// Times the card was put in front of the person (ignored or closed).
  final int shownCount;
  final DateTime? lastShownAt;

  EngagementState copyWith({
    DateTime? firstOpenAt,
    bool? completed,
    int? shownCount,
    DateTime? lastShownAt,
  }) => EngagementState(
    firstOpenAt: firstOpenAt ?? this.firstOpenAt,
    completed: completed ?? this.completed,
    shownCount: shownCount ?? this.shownCount,
    lastShownAt: lastShownAt ?? this.lastShownAt,
  );

  String encode() => jsonEncode({
    'firstOpenAt': firstOpenAt?.toIso8601String(),
    'engagement_prompt_completed': completed,
    'shownCount': shownCount,
    'lastShownAt': lastShownAt?.toIso8601String(),
  });

  static EngagementState decode(String? raw) {
    if (raw == null) return const EngagementState();
    try {
      final m = jsonDecode(raw) as Map<String, Object?>;
      DateTime? date(Object? v) => v is String ? DateTime.tryParse(v) : null;
      return EngagementState(
        firstOpenAt: date(m['firstOpenAt']),
        completed: m['engagement_prompt_completed'] == true,
        shownCount: (m['shownCount'] as num?)?.toInt() ?? 0,
        lastShownAt: date(m['lastShownAt']),
      );
    } on Object {
      return const EngagementState();
    }
  }
}

/// When the card may appear. Every rule must hold at once.
abstract final class EngagementPolicy {
  static const minFocusSessions = 3;
  static const minCardReviews = 15;
  static const minAppAge = Duration(hours: 48);
  static const cooldown = Duration(days: 21);
  static const maxShows = 2;

  static bool eligible({
    required EngagementState state,
    required DateTime now,
    required int focusSessions,
    required int cardReviews,
  }) {
    if (state.completed || state.shownCount >= maxShows) return false;
    final opened = state.firstOpenAt;
    if (opened == null || now.difference(opened) < minAppAge) return false;
    final last = state.lastShownAt;
    if (last != null && now.difference(last) < cooldown) return false;
    return focusSessions >= minFocusSessions || cardReviews >= minCardReviews;
  }
}
