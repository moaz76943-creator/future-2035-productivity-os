import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/return_repository.dart';
import '../domain/daily_return.dart';

final returnRepositoryProvider = Provider<ReturnRepository>(
  (ref) => ReturnRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

/// The return state the card, the settings and the reminder all read.
///
/// One notifier rather than a stream over the two slots: the slots alternate
/// by design, so watching either key alone would miss every second save.
/// Every write goes through here and republishes what was stored, which is
/// also what lets ReminderSync cancel today's reminder the moment a
/// session lands.
class ReturnController extends AsyncNotifier<ReturnState> {
  @override
  Future<ReturnState> build() => ref.watch(returnRepositoryProvider).load();

  ReturnRepository get _repo => ref.read(returnRepositoryProvider);

  Future<void> _publish(Future<ReturnState> saved) async {
    final state = await saved;
    if (ref.mounted) this.state = AsyncData(state);
  }

  /// A finished review or lesson session, by the id minted at its start.
  /// [pair] is remembered for the today card when the session knew one.
  Future<void> recordSession(
    String eventId, {
    int items = 0,
    int minutes = 0,
    int reviews = 0,
    ({String code, String back})? pair,
  }) async {
    if (pair != null) await _repo.rememberPair(pair.code, pair.back);
    await _publish(_repo.recordSession(eventId, items: items, minutes: minutes, reviews: reviews));
    if (pair != null) ref.invalidate(returnPairProvider);
  }

  Future<void> markRestToday() => _publish(_repo.declareRest());

  /// The learner's own settings for the system. The reminder stays null —
  /// off — until somebody turns it on here, and a goal of zero is off
  /// rather than a goal nobody can meet.
  Future<void> configure({int? goalMinutes, int? reminderMinute, int? restWeekday, bool reminderOff = false, bool restWeekdayOff = false}) =>
      _publish(
        _repo.mutate((s) {
          if (goalMinutes != null) s.goalMinutes = goalMinutes;
          if (reminderOff) s.reminderMinute = null;
          if (reminderMinute != null) s.reminderMinute = reminderMinute;
          if (restWeekdayOff) s.restWeekday = null;
          if (restWeekday != null) s.restWeekday = restWeekday;
        }),
      );
}

final returnProvider = AsyncNotifierProvider<ReturnController, ReturnState>(ReturnController.new);

/// The language the today card speaks for, stored or derived.
final returnPairProvider = FutureProvider<({String code, String? back})?>(
  (ref) => ref.watch(returnRepositoryProvider).lastPair(),
);
