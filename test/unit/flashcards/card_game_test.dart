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
    expect(GameRules.canSpeak('pt-BR', ['pt-PT', 'en-US']), isTrue);
    expect(GameRules.canSpeak('ko', ['en-US']), isFalse);
    expect(GameRules.canSpeak('ar', const []), isFalse);
    expect(GameRules.canSpeak('', ['en']), isFalse);
  });
}
