import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/card_game.dart';

import '../../helpers.dart';

void main() {
  final now = DateTime.utc(2026, 12, 2);
  late TestEnv env;
  late FlashcardsRepository repo;
  late String deck;

  setUp(() async {
    env = TestEnv();
    repo = FlashcardsRepository(env.db, env.clock);
    deck = await repo.createDeck('Words', color: 0xFF6C4CFF);
  });
  tearDown(() => env.dispose());

  /// A stored card with chosen FSRS memory fields (the id is the argument).
  Future<CardRow> card(
    String id,
    String front,
    String back, {
    double difficulty = 5,
    int lapses = 0,
    String state = 'review',
    DateTime? due,
  }) async {
    final row = (await repo.getCard(await repo.addCard(deck, front, back)))!;
    return row.copyWith(difficulty: difficulty, lapses: lapses, state: state, dueAt: Value(due));
  }

  test('playable drops empty sides and cards whose sides are the same word', () async {
    final out = GameRules.playable([
      await card('1', 'hola', 'hello'),
      (await card('2', 'x', 'y')).copyWith(back: ''),
      await card('3', 'Café', 'cafe'),
    ]);
    expect(out.map((c) => c.front), ['hola']);
  });

  test('distinct removes duplicate fronts and duplicate meanings', () async {
    final out = GameRules.distinct([
      await card('1', 'a', 'one'),
      await card('2', 'A', 'two'),
      await card('3', 'b', 'ONE'),
      await card('4', 'c', 'three'),
    ]);
    expect(out.map((c) => c.front), ['a', 'c']);
  });

  test('pick starts with the hardest and due cards (FSRS state)', () async {
    final cards = [
      await card('easy', 'a', 'alpha', difficulty: 2, due: now.add(const Duration(days: 9))),
      await card('hard', 'b', 'beta', difficulty: 9, lapses: 4, due: now),
      await card('mid', 'c', 'gamma', difficulty: 5, due: now.add(const Duration(days: 3))),
    ];
    final out = GameRules.pick(cards, limit: 2, nowUtc: now, random: math.Random(1));
    expect(out.first.front, 'b');
    expect(out.map((c) => c.front), isNot(contains('a')));
  });

  test('rounds hold five pairs and the last one never has fewer than three', () async {
    final cards = [for (var i = 0; i < 11; i++) await card('$i', 'f$i', 'b$i')];
    final rounds = GameRules.rounds(cards, math.Random(2));
    expect(rounds.map((r) => r.length), [5, 5, 3]);
    final fiveOne = GameRules.rounds(cards.take(6).toList(), math.Random(2));
    expect(fiveOne.every((r) => r.length >= 3), isTrue);
    expect(GameRules.rounds(cards.take(4).toList(), math.Random(2)), hasLength(1));
  });

  test('tileText keeps short text whole and long text to its first meaning, never cut', () async {
    expect(GameRules.tileText(' short '), 'short');
    final long = 'first meaning; ${'second meaning ' * 5}';
    expect(GameRules.tileText(long), 'first meaning');
    final noSplit = 'x' * 80;
    expect(GameRules.tileText(noSplit), noSplit);
  });

  test('direction follows the text itself', () async {
    expect(GameRules.isRtl('مرحبا'), isTrue);
    expect(GameRules.isRtl('hello'), isFalse);
    expect(GameRules.isRtl('你好'), isFalse);
  });

  test('canSpeak needs an installed voice for the language, regional tags included', () async {
    expect(GameRules.canSpeak('pt-BR', ['pt-PT', 'en-US']), isFalse);
    expect(GameRules.canSpeak('pt-BR', ['pt-BR', 'en-US']), isTrue);
    expect(GameRules.canSpeak('ko', ['en-US']), isFalse);
    expect(GameRules.canSpeak('ar', const []), isFalse);
    expect(GameRules.canSpeak('', ['en']), isFalse);
  });

  test('T24: neither an accent nor a script may stand in', () {
    // The listening game grades by ear, so a Brazilian deck read by a
    // European voice is a wrong reading, and Shahmukhi with only a
    // Gurmukhi voice is silence dressed as a question. Both hide and
    // the game explains itself instead.
    expect(GameRules.canSpeak('pa-Arab-PK', ['pa-IN', 'en-US']), isFalse);
    expect(GameRules.canSpeak('pa-Arab-PK', ['pa-Arab-PK']), isTrue);
    expect(GameRules.canSpeak('zh-Hant-TW', ['zh-CN']), isFalse);
    expect(GameRules.canSpeak('pa', ['pa-IN']), isTrue);
  });

  test('T31: the limits are the real ones, at their edges', () async {
    // Three, four and nine distinct cards, which is where every game in
    // this app actually changes its answer: four answers to choose
    // from, and a daily round that takes ten when ten exist.
    final cards = [for (var i = 0; i < 9; i++) await card('$i', 'f$i', 'b$i')];
    int eligible(int n) =>
        GameRules.pick(cards.take(n), limit: 99, nowUtc: now, random: math.Random(3)).length;
    expect(eligible(3), 3);
    expect(GameRules.blockFor(GameKind.match, eligible: 3, playable: 3), GameBlock.needCards);
    expect(GameRules.blockFor(GameKind.match, eligible: 4, playable: 4), GameBlock.none);
    expect(GameRules.blockFor(GameKind.blitz, eligible: 9, playable: 9), GameBlock.none);
    // Duplicates do not count towards the four, however many there are.
    final dupes = [for (var i = 0; i < 9; i++) await card('d$i', 'same', 'b$i')];
    expect(GameRules.pick(dupes, limit: 99, nowUtc: now, random: math.Random(3)), hasLength(1));
  });

  test('T31: a specific reason only once the general one is met', () {
    // Two cards and no sentences is a deck that needs cards. Telling it
    // to add sentences sends the learner after the wrong thing.
    for (final kind in GameKind.values) {
      expect(GameRules.blockFor(kind, eligible: 2, playable: 2), GameBlock.needCards);
    }
    expect(
      GameRules.blockFor(GameKind.sentence, eligible: 2, playable: 9),
      GameBlock.needSentences,
    );
    expect(GameRules.blockFor(GameKind.listen, eligible: 0, playable: 9), GameBlock.noVoice);
    expect(GameRules.blockFor(GameKind.type, eligible: 3, playable: 9), GameBlock.notTypable);
  });
}
