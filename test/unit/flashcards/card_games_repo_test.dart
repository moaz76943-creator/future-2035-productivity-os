import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/study.dart';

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
      expect(await repo.gameMissedIds(deck), {ids[0]});
      expect((await repo.gameDays()), hasLength(1));

      // A worse round keeps the best; answering the card right clears it from the missed list.
      expect(await repo.recordGame(deck, 'drill', played: ids, missed: [ids[1], ids[2]]), 75);
      expect(await repo.recordGame(deck, 'drill', played: ids, missed: const []), 100);
      expect(await repo.gameMissedIds(deck), isEmpty);
      expect(await repo.gameBest(deck, 'match'), 0);
      expect(await env.db.select(env.db.cardReviews).get(), isEmpty);
    },
  );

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
}
