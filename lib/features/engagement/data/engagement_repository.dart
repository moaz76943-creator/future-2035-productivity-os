import 'package:drift/drift.dart' show countAll;

import '../../../core/database/app_database.dart';
import '../domain/engagement_policy.dart';

/// Keeps the rate/share card state in the key/value table (on the phone).
class EngagementRepository {
  EngagementRepository(this._db);
  final AppDatabase _db;
  static const key = 'engagement.prompt';

  Future<EngagementState> load() async => EngagementState.decode(await _db.readValue(key));

  Future<void> _save(EngagementState s) => _db.writeValue(key, s.encode());

  /// Remembers the first time the app was opened (only the first call writes).
  Future<void> touchFirstOpen(DateTime now) async {
    final s = await load();
    if (s.firstOpenAt == null) await _save(s.copyWith(firstOpenAt: now));
  }

  /// True when the card may be shown now. Counts the work that proves real use.
  Future<bool> shouldShow(DateTime now) async {
    final s = await load();
    if (s.completed || s.shownCount >= EngagementPolicy.maxShows) return false;
    return EngagementPolicy.eligible(
      state: s,
      now: now,
      focusSessions: await _completedSessions(),
      cardReviews: await _reviews(),
    );
  }

  /// The card was put in front of the person: starts the cooldown.
  Future<void> markShown(DateTime now) async {
    final s = await load();
    await _save(s.copyWith(shownCount: s.shownCount + 1, lastShownAt: now));
  }

  /// Rated, shared or "don't ask again": never show the card again.
  Future<void> markCompleted() async => _save((await load()).copyWith(completed: true));

  Future<int> _completedSessions() async {
    final total = countAll();
    final q = _db.selectOnly(_db.focusSessions)
      ..addColumns([total])
      ..where(_db.focusSessions.outcome.equals('completed'));
    return (await q.getSingle()).read(total) ?? 0;
  }

  Future<int> _reviews() async {
    final total = countAll();
    final q = _db.selectOnly(_db.cardReviews)..addColumns([total]);
    return (await q.getSingle()).read(total) ?? 0;
  }
}
