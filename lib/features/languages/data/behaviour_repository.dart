import '../../../core/database/app_database.dart';
import '../../../core/time/clock.dart';
import '../domain/daily_return.dart' show civilOrdinal;
import '../domain/local_behaviour.dart';

/// The local behaviour counters on disk: two key-value slots, no table,
/// no network, no library. See local_behaviour.dart for what is counted
/// and, more importantly, what is not: no identifier, no sentence, no
/// verb, no time finer than a civil day, and no code path that sends any
/// of it anywhere. Writes queue like the return repository's, for the
/// same reason: a lesson finishing while a verb journey returns would
/// otherwise read one starting state and one count would quietly win.
class BehaviourRepository {
  BehaviourRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  static const slotA = 'behaviour.state.a';
  static const slotB = 'behaviour.state.b';

  Future<void> _queue = Future.value();

  Future<LocalBehaviour> load() async {
    final (state, _) = decodeBehaviourSlots(
      await _db.readValue(slotA),
      await _db.readValue(slotB),
    );
    return state ?? LocalBehaviour();
  }

  /// One event under its session identity; counted once however often
  /// the caller repeats it. Failures are the caller's to ignore: a
  /// counter must never cost the learner the lesson it was counting.
  Future<void> record(String eventId, BehaviourKind kind) {
    final run = _queue.then((_) async {
      final (loaded, seq) = decodeBehaviourSlots(
        await _db.readValue(slotA),
        await _db.readValue(slotB),
      );
      final state = loaded ?? LocalBehaviour();
      if (!state.record(eventId, kind, civilOrdinal(_clock.now().toLocal()))) {
        return;
      }
      final next = seq + 1;
      await _db.writeValue(
        next.isEven ? slotA : slotB,
        encodeBehaviourSlot(state, next),
      );
    });
    _queue = run.then((_) {}, onError: (Object _) {});
    return run;
  }
}
