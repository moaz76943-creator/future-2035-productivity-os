import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/card_extras.dart';
import 'package:future_os/features/flashcards/domain/card_game.dart';
import 'package:future_os/features/flashcards/domain/sentence_rules.dart';

import '../../helpers.dart';

void main() {
  group('SentenceRules.mask', () {
    test('hides the whole word, ignoring case', () {
      expect(SentenceRules.mask('water', 'I drink Water every day.'), 'I drink ___ every day.');
    });

    test('does not hide a word inside another word', () {
      expect(SentenceRules.mask('art', 'The party starts at nine.'), isNull);
      expect(SentenceRules.mask('cat', 'The cat sleeps.'), 'The ___ sleeps.');
    });

    test('works with Arabic and keeps the sentence order', () {
      expect(SentenceRules.mask('ماء', 'أشرب ماء كل يوم.'), 'أشرب ___ كل يوم.');
    });

    test('a sentence without the word is not used', () {
      expect(SentenceRules.mask('bread', 'I like milk.'), isNull);
      expect(SentenceRules.mask('', 'text'), isNull);
      expect(SentenceRules.mask('word', '  '), isNull);
    });

    test('Chinese and Japanese take the exact text only', () {
      expect(SentenceRules.mask('水', '我喝水。'), '我喝___。');
      expect(SentenceRules.mask('水', '我喝茶。'), isNull);
    });

    test('regex characters in a word are taken literally', () {
      expect(SentenceRules.mask('a.b', 'say a.b now'), 'say ___ now');
      expect(SentenceRules.mask('a.b', 'say axb now'), isNull);
    });
  });

  group('sentence game cards', () {
    late TestEnv env;
    late FlashcardsRepository repo;
    setUp(() {
      env = TestEnv();
      repo = FlashcardsRepository(env.db, env.clock);
    });
    tearDown(() => env.dispose());

    test('only cards whose example holds the word are playable', () async {
      final deck = await repo.createDeck('Words', color: 0xFF6C4CFF);
      CardExtras ex(String s) => const CardExtras().copyWith(CardField.example, s);
      await repo.addCard(deck, 'water', 'ماء', extras: ex('I drink water.'));
      await repo.addCard(deck, 'bread', 'خبز', extras: ex('I like milk.'));
      await repo.addCard(deck, 'milk', 'حليب');
      final cards = await repo.practiceCards(deck);
      final ok = GameRules.forGame(GameKind.sentence, cards);
      expect(ok.map((c) => c.front), ['water']);
      expect(SentenceRules.items(ok).single.masked, 'I drink ___.');
      // The other games are not affected by the sentence rules.
      expect(GameRules.forGame(GameKind.drill, cards), hasLength(3));
    });
  });
}
