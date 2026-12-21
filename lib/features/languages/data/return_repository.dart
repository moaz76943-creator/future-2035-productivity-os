import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/clock.dart';
import '../domain/daily_return.dart';

/// The daily-return state on disk: two key-value slots, no new table.
///
/// The writer alternates `return.state.a` and `return.state.b` and raises
/// the sequence each time, so a kill in the middle of a write can only
/// destroy the slot being written; the reader takes the newest slot whose
/// CRC32 verifies (daily_return.dart holds that rule and its tests). Writes
/// queue behind each other in this process, because a lesson finishing and
/// a rest day being declared in the same breath would otherwise read the
/// same starting state and one of them would quietly win.
///
/// The last language pair lives beside the state rather than inside it. It
/// is navigation memory, not study history, and losing it to a torn write
/// should cost a tap, not a streak. When nothing is stored yet the pair is
/// derived from the most recently touched learning progress, which is how
/// a learner who studied before this system existed still gets a card.
class ReturnRepository {
  ReturnRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  static const slotA = 'return.state.a';
  static const slotB = 'return.state.b';
  static const pairKey = 'return.last_pair';

  Future<void> _queue = Future.value();
  static var _minted = 0;

  /// An event id for one session, minted when the session starts.
  ///
  /// Clock plus a process counter, not randomness: this system has no
  /// chance in it anywhere, and an id does not need to be the exception.
  /// Two sessions cannot share a counter value in one process, and a later
  /// process starts from a later clock.
  String mintEventId(String kind) =>
      '$kind-${_clock.now().microsecondsSinceEpoch}-${_minted++}';

  /// Session minutes, rounded honestly. Twenty seconds earns the day
  /// through its items, not through a minute that never happened.
  static int minutesOf(Duration elapsed) => (elapsed.inSeconds + 30) ~/ 60;

  Future<ReturnState> load() async {
    final (state, _) = decodeSlots(await _db.readValue(slotA), await _db.readValue(slotB));
    return state ?? ReturnState();
  }

  /// Applies [change] to the stored state and writes the next slot.
  /// Returns the state as stored, so callers show what was saved.
  Future<ReturnState> mutate(void Function(ReturnState state) change) {
    final run = _queue.then((_) async {
      final (loaded, seq) = decodeSlots(
        await _db.readValue(slotA),
        await _db.readValue(slotB),
      );
      final state = loaded ?? ReturnState();
      change(state);
      final next = seq + 1;
      await _db.writeValue(next.isEven ? slotA : slotB, encodeSlot(state, next));
      return state;
    });
    _queue = run.then((_) {}, onError: (Object _) {});
    return run;
  }

  /// One finished session. The same [eventId] twice counts once, which is
  /// what makes recording from `dispose` safe beside any earlier call.
  Future<ReturnState> recordSession(
    String eventId, {
    int items = 0,
    int minutes = 0,
    int reviews = 0,
  }) => mutate(
    (s) => s.record(
      eventId,
      civilOrdinal(_clock.now().toLocal()),
      items: items,
      minutes: minutes,
      reviews: reviews,
    ),
  );

  Future<ReturnState> declareRest() =>
      mutate((s) => s.declareRest(civilOrdinal(_clock.now().toLocal())));

  /// `code|backTag`, or just the code when the pair was derived and the
  /// meaning language is the interface's to decide.
  Future<({String code, String? back})?> lastPair() async {
    final stored = await _db.readValue(pairKey);
    if (stored != null && stored.isNotEmpty) {
      final parts = stored.split('|');
      if (parts.first.isNotEmpty) {
        return (code: parts.first, back: parts.length > 1 && parts[1].isNotEmpty ? parts[1] : null);
      }
    }
    final row =
        await (_db.select(_db.learningProgress)
              ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : (code: row.language, back: null);
  }

  Future<void> rememberPair(String code, String backTag) =>
      _db.writeValue(pairKey, '$code|$backTag');
}
