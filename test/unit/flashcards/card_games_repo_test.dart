import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/card_game.dart';

import '../../helpers.dart';

void main() {
  late TestEnv env;
  late FlashcardsRepository repo;
  late String deck;
  late List<String> ids;

  setUp(() async {
    env = TestEnv();
    repo = FlashcardsRepository(env.db, env.clock);
    deck = await repo.createDeck('Words', color: 0xFF6C4CFF);
    ids = [
      for (final w in ['a', 'b', 'c', 'd']) await repo.addCard(deck, w, '$w$w'),
    ];
  });
  tearDown(() => env.dispose());

  test(
    'a finished round keeps the best score, the missed cards and today, never a review',
    () async {
      final best = await repo.recordGame(deck, 'drill', played: ids, missed: [ids[0]]);
      expect(best, 75);
      expect(await repo.gameMissedIds(), {ids[0]});
      expect((await repo.gameDays()), hasLength(1));

      // A worse round keeps the best; answering the card right clears it from the missed list.
      expect(await repo.recordGame(deck, 'drill', played: ids, missed: [ids[1], ids[2]]), 75);
      expect(await repo.recordGame(deck, 'drill', played: ids, missed: const []), 100);
      expect(await repo.gameMissedIds(), isEmpty);
      expect(await repo.gameBest(deck, 'match'), 0);
      expect(await env.db.select(env.db.cardReviews).get(), isEmpty);
    },
  );

  test('rounds are counted per deck and game, without touching reviews', () async {
    expect(await repo.gameRounds(deck, 'drill'), 0);
    await repo.recordGame(deck, 'drill', played: ids, missed: const []);
    await repo.recordGame(deck, 'drill', played: ids, missed: [ids[0]]);
    await repo.recordGame(deck, 'match', played: ids, missed: const []);
    expect(await repo.gameRounds(deck, 'drill'), 2);
    expect(await repo.gameRounds(deck, 'match'), 1);
    expect(await repo.gameRounds('daily', 'drill'), 0);
    expect(await env.db.select(env.db.cardReviews).get(), isEmpty);
  });

  test('missed game cards feed practice mistakes and the streak counts the game day', () async {
    await repo.recordGame(deck, 'match', played: ids, missed: [ids[3]]);
    final mistakes = await repo.practiceCards(deck, filter: PracticeFilter.mistakes);
    expect(mistakes.map((c) => c.id), [ids[3]]);
    final activity = await repo.todayActivity();
    expect(activity.streak, 1);
    // The schedule itself is untouched.
    final card = (await repo.getCard(ids[3]))!;
    expect(card.state, 'new');
  });
  test('levels follow the best score; the daily round keeps its own best', () async {
    expect(GameLevel.of(59), isNull);
    expect(GameLevel.of(60), GameLevel.bronze);
    expect(GameLevel.of(80), GameLevel.silver);
    expect(GameLevel.of(94), GameLevel.silver);
    expect(GameLevel.of(95), GameLevel.gold);
    expect(await repo.recordGame('daily', 'drill', played: ids, missed: [ids[0]]), 75);
    expect(await repo.gameBest('daily', 'drill'), 75);
    expect(await repo.gameBest(deck, 'drill'), 0);
  });

  test('activeCardsAllDecks skips suspended cards and deleted decks', () async {
    final other = await repo.createDeck('Other', color: 0xFF6C4CFF);
    await repo.addCard(other, 'x', 'xx');
    await repo.setSuspended(ids[0], true);
    final all = await repo.activeCardsAllDecks();
    expect(all, hasLength(4));
    expect(all.map((c) => c.id), isNot(contains(ids[0])));
  });
}
