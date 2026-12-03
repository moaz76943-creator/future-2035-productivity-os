import 'package:drift/drift.dart' hide Milestones;

import '../../../core/database/app_database.dart' hide Milestones;
import '../domain/milestones.dart';

/// Remembers which milestones were already shown (own key; the rate/share
/// card state is untouched) and counts the real work behind them.
class PrideRepository {
  PrideRepository(this._db);
  final AppDatabase _db;
  static const key = 'engagement.pride';

  Future<Milestone?> pending({required int streak}) async {
    final reached = Milestones.reached(
      streak: streak,
      focusMinutes: await _focusMinutes(),
      reviews: await _reviews(),
    );
    if (reached.isEmpty) return null;
    return Milestones.pending(reached, Milestones.decode(await _db.readValue(key)));
  }

  /// The card was shown and answered (shared or closed): do not show it again.
  Future<void> markSeen(Milestone m, {required int streak}) async {
    final seen = Milestones.decode(await _db.readValue(key));
    final reached = Milestones.reached(
      streak: streak,
      focusMinutes: m.kind == MilestoneKind.focusHours ? m.value * 60 : 0,
      reviews: m.kind == MilestoneKind.cards ? m.value : 0,
    );
    seen.addAll(Milestones.retire(m, [...reached, m]));
    await _db.writeValue(key, Milestones.encode(seen));
  }

  Future<int> _focusMinutes() async {
    final sum = _db.focusSessions.activeSeconds.sum();
    final q = _db.selectOnly(_db.focusSessions)
      ..addColumns([sum])
      ..where(_db.focusSessions.phase.equals('work'));
    return ((await q.getSingle()).read(sum) ?? 0) ~/ 60;
  }

  Future<int> _reviews() async {
    final total = countAll();
    final q = _db.selectOnly(_db.cardReviews)..addColumns([total]);
    return (await q.getSingle()).read(total) ?? 0;
  }
}
