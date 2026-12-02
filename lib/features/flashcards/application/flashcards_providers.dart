import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/providers/core_providers.dart';
import '../../settings/application/settings_providers.dart';
import '../data/flashcards_repository.dart';
import '../domain/card_layout.dart';

final flashcardsRepositoryProvider = Provider<FlashcardsRepository>(
  (ref) => FlashcardsRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final decksProvider = StreamProvider.autoDispose<List<DeckRow>>(
  (ref) => ref.watch(flashcardsRepositoryProvider).watchDecks(),
);

final deckProvider = StreamProvider.autoDispose.family<DeckRow?, String>(
  (ref, id) => ref.watch(flashcardsRepositoryProvider).watchDeck(id),
);

final deckStatsProvider = StreamProvider.autoDispose.family<DeckStats, String>(
  (ref, id) => ref.watch(flashcardsRepositoryProvider).watchDeckStats(id),
);

final deckCardsProvider = StreamProvider.autoDispose.family<List<CardRow>, String>(
  (ref, id) => ref.watch(flashcardsRepositoryProvider).watchCards(id),
);

final totalDueProvider = StreamProvider.autoDispose<int>(
  (ref) => ref.watch(flashcardsRepositoryProvider).watchTotalDue(),
);

/// Size of today's study queue (due cards plus new cards within the daily
/// limit). Recomputed whenever the deck's card statistics change.
final studyQueueSizeProvider = FutureProvider.autoDispose.family<int, String>((ref, id) async {
  await ref.watch(deckStatsProvider(id).future);
  final queue = await ref.read(flashcardsRepositoryProvider).reviewQueue(id);
  return queue.length;
});

final cardLayoutProvider = StreamProvider.autoDispose.family<CardLayout, String>(
  (ref, deckId) => ref.watch(flashcardsRepositoryProvider).watchLayout(deckId),
);

final cardMediaProvider = StreamProvider.autoDispose.family<List<CardMediaRow>, String>(
  (ref, cardId) => ref.watch(flashcardsRepositoryProvider).watchMedia(cardId),
);

/// Today's study activity; refreshed whenever cards change (answers update them).
final todayActivityProvider = FutureProvider.autoDispose<TodayActivity>((ref) async {
  await ref.watch(totalDueProvider.future);
  final restDay = ref.watch(settingsProvider.select((s) => s.studyRestDay));
  return ref.read(flashcardsRepositoryProvider).todayActivity(restDay: restDay);
});

/// The deck last studied, only while it still has cards to review (else null),
/// for the one-tap "Resume" button. Refreshed whenever cards change.
final resumeDeckProvider = FutureProvider.autoDispose<DeckRow?>((ref) async {
  await ref.watch(totalDueProvider.future);
  final repo = ref.read(flashcardsRepositoryProvider);
  final deck = await repo.lastStudiedDeck();
  if (deck == null) return null;
  return (await repo.reviewQueue(deck.id)).isEmpty ? null : deck;
});
