import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/speech/tts_service.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/card_extras.dart';
import 'package:future_os/features/flashcards/domain/card_game.dart';
import 'package:future_os/features/flashcards/presentation/card_game_screen.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

const _pairs = {'hola': 'hello', 'adiós': 'bye', 'gracias': 'thanks', 'agua': 'water'};

Future<String> _deck(WidgetTester tester, TestEnv env, Map<String, String> pairs) async {
  late String deck;
  await tester.runAsync(() async {
    final repo = FlashcardsRepository(env.db, env.clock);
    deck = await repo.createDeck('Words', color: 0xFF6C4CFF);
    for (final e in pairs.entries) {
      await repo.addCard(deck, e.key, e.value);
    }
  });
  return deck;
}

void main() {
  for (final tag in ['en', 'ar']) {
    testWidgets('match game: join every pair, summary, no review is stored ($tag)', (tester) async {
      final env = TestEnv();
      final deck = await _deck(tester, env, _pairs);
      await pumpScreen(
        tester,
        CardGameScreen(deckId: deck, kind: GameKind.match),
        localeTag: tag,
        env: env,
      );
      await settle(tester);
      final l10n = AppLocalizations.of(tester.element(find.byType(CardGameScreen)));
      expect(find.text(l10n.gameMatchHint), findsOneWidget);

      // A wrong join flashes and counts as a mistake for both cards.
      await tester.tap(find.text('hola'));
      await tester.pump();
      await tester.tap(find.text('bye'));
      await tester.pump(const Duration(seconds: 1));

      for (final e in _pairs.entries) {
        await tester.tap(find.text(e.key));
        await tester.pump();
        await tester.tap(find.text(e.value));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);

      expect(find.byKey(const Key('gamePlayAgain')), findsOneWidget);
      expect(find.text(l10n.studyMistakes(2)), findsOneWidget);
      final rows = await tester.runAsync(() => env.db.select(env.db.cardReviews).get());
      expect(rows, isEmpty, reason: 'games never touch the FSRS schedule');
      await closeEnv(tester, env);
    });

    testWidgets('quick drill: pick the meaning, text only without a voice ($tag)', (tester) async {
      final env = TestEnv();
      final deck = await _deck(tester, env, _pairs);
      await pumpScreen(
        tester,
        CardGameScreen(deckId: deck, kind: GameKind.drill),
        localeTag: tag,
        env: env,
      );
      await settle(tester);
      final l10n = AppLocalizations.of(tester.element(find.byType(CardGameScreen)));
      // No voice on the test phone: no speaker button, one calm notice, the game still works.
      expect(find.byKey(const Key('drillSpeak')), findsNothing);
      expect(find.text(l10n.flashcardsTtsLanguageUnavailable), findsOneWidget);

      for (var i = 0; i < _pairs.length; i++) {
        final word = tester.widget<Text>(find.byKey(const Key('drillWord'))).data!;
        await tester.tap(find.text(_pairs[word]!));
        await tester.pump(const Duration(seconds: 2));
      }
      await settle(tester);
      expect(find.byKey(const Key('gameRight')), findsOneWidget);
      expect(find.byKey(const Key('gameDoneButton')), findsOneWidget);
      final rows = await tester.runAsync(() => env.db.select(env.db.cardReviews).get());
      expect(rows, isEmpty);
      await closeEnv(tester, env);
    });
  }

  for (final tag in ['en', 'ar']) {
    testWidgets('typing game: right, close and wrong answers, best score kept ($tag)', (
      tester,
    ) async {
      final env = TestEnv();
      final deck = await _deck(tester, env, _pairs);
      await pumpScreen(
        tester,
        CardGameScreen(deckId: deck, kind: GameKind.type),
        localeTag: tag,
        env: env,
      );
      await settle(tester);
      final l10n = AppLocalizations.of(tester.element(find.byType(CardGameScreen)));
      for (var i = 0; i < _pairs.length; i++) {
        final word = tester.widget<Text>(find.byKey(const Key('typeQuestion'))).data!;
        // The first card is answered wrong on purpose, the rest right.
        await tester.enterText(
          find.byKey(const Key('typeField')),
          i == 0 ? 'zzzzzz' : _pairs[word]!,
        );
        await tester.pump();
        await tester.ensureVisible(find.byKey(const Key('typeCheck')));
        await tester.tap(find.byKey(const Key('typeCheck')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byKey(const Key('typeNext')), findsOneWidget, reason: 'check at card $i');
        await tester.ensureVisible(find.byKey(const Key('typeNext')));
        await tester.tap(find.byKey(const Key('typeNext')));
        await tester.pump();
      }
      await settle(tester);
      expect(find.text(l10n.studyMistakes(1)), findsOneWidget);
      expect(find.text(l10n.gameBest(75)), findsOneWidget);
      final rows = await tester.runAsync(() => env.db.select(env.db.cardReviews).get());
      expect(rows, isEmpty);
      await closeEnv(tester, env);
    });
  }

  testWidgets('typing game: kanji answers are not offered for typing', (tester) async {
    final env = TestEnv();
    final deck = await _deck(tester, env, {'水': '水道', '火': '火事', '木': '木材', '金': '金貨'});
    await pumpScreen(
      tester,
      CardGameScreen(deckId: deck, kind: GameKind.type),
      env: env,
    );
    await settle(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(CardGameScreen)));
    expect(find.text(l10n.gameTypeUnsupported), findsOneWidget);
    await closeEnv(tester, env);
  });

  gamesV2();

  testWidgets('too few cards: a clear message instead of a broken game', (tester) async {
    final env = TestEnv();
    final deck = await _deck(tester, env, {'hola': 'hello', 'adiós': 'bye'});
    await pumpScreen(
      tester,
      CardGameScreen(deckId: deck, kind: GameKind.match),
      env: env,
    );
    await settle(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(CardGameScreen)));
    expect(find.text(l10n.gameNeedCards), findsOneWidget);
    await closeEnv(tester, env);
  });
}

class _VoiceTts implements TtsService {
  _VoiceTts([this.result = TtsResult.ok]);
  final TtsResult result;
  final spoken = <String>[];
  @override
  Future<TtsResult> speak(
    String text, {
    String? languageTag,
    double rate = 1,
    double pitch = 1,
    int repeat = 1,
    String? voice,
    int pauseMs = 700,
    bool awaitDone = false,
  }) async {
    spoken.add(text);
    return result;
  }

  @override
  Future<List<String>> languages() async => const ['en-US'];
  @override
  Future<bool> openSettings() async => true;
  @override
  Future<void> stop() async {}
  @override
  Future<List<TtsVoice>> voices() async => const [];
}

void gamesV2() {
  testWidgets('listening game: the word stays hidden until answered, spoken with a voice', (
    tester,
  ) async {
    final env = TestEnv();
    final deck = await _deck(tester, env, _pairs);
    final tts = _VoiceTts();
    await pumpScreen(
      tester,
      CardGameScreen(deckId: deck, kind: GameKind.listen),
      env: env,
      overrides: [ttsServiceProvider.overrideWithValue(tts)],
    );
    await settle(tester);
    for (var i = 0; i < _pairs.length; i++) {
      expect(find.byKey(const Key('drillWord')), findsNothing);
      final word = tts.spoken.last;
      await tester.tap(find.text(_pairs[word]!));
      await tester.pump();
      expect(find.byKey(const Key('drillWord')), findsOneWidget); // shown once answered
      await tester.pump(const Duration(seconds: 2));
    }
    await settle(tester);
    expect(find.byKey(const Key('gameLevel')), findsOneWidget); // 100% = gold
    await closeEnv(tester, env);
  });

  testWidgets('listening game never grades a cut-short utterance', (tester) async {
    final env = TestEnv();
    final deck = await _deck(tester, env, _pairs);
    final tts = _VoiceTts(TtsResult.stopped);
    await pumpScreen(
      tester,
      CardGameScreen(deckId: deck, kind: GameKind.listen),
      env: env,
      overrides: [ttsServiceProvider.overrideWithValue(tts)],
    );
    await settle(tester);
    expect(find.byKey(const Key('drillWord')), findsNothing);
    final word = tts.spoken.last;
    await tester.tap(find.text(_pairs[word]!));
    await tester.pump();
    // Still hidden and unanswered: nothing was heard whole, so nothing
    // may be graded, however right the guess would have been.
    expect(find.byKey(const Key('drillWord')), findsNothing);
    expect(find.byKey(const Key('gameLevel')), findsNothing);
    await closeEnv(tester, env);
  });

  testWidgets('listening game playback failure offers retry and ungraded skip', (tester) async {
    final env = TestEnv();
    final deck = await _deck(tester, env, _pairs);
    final tts = _VoiceTts(TtsResult.unavailable);
    await pumpScreen(
      tester,
      CardGameScreen(deckId: deck, kind: GameKind.listen),
      env: env,
      overrides: [ttsServiceProvider.overrideWithValue(tts)],
    );
    await settle(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(CardGameScreen)));
    expect(find.text(l10n.flashcardsTtsUnavailable), findsOneWidget);
    expect(find.byKey(const Key('drillRetry')), findsOneWidget);
    expect(find.byKey(const Key('drillWord')), findsNothing);
    // Skip every card: the round completes with nothing graded.
    for (var i = 0; i < _pairs.length; i++) {
      await tester.tap(find.byKey(const Key('drillSkip')));
      await tester.pump();
      await settle(tester);
    }
    expect(find.byKey(const Key('gameLevel')), findsNothing);
    expect(find.byKey(const Key('gamePlayAgain')), findsOneWidget);
    await closeEnv(tester, env);
  });

  testWidgets('listening game without a voice explains it instead of breaking', (tester) async {
    final env = TestEnv();
    final deck = await _deck(tester, env, _pairs);
    await pumpScreen(
      tester,
      CardGameScreen(deckId: deck, kind: GameKind.listen),
      env: env,
    );
    await settle(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(CardGameScreen)));
    expect(find.text(l10n.flashcardsTtsLanguageUnavailable), findsOneWidget);
    await closeEnv(tester, env);
  });

  testWidgets('timed challenge ends when the time is up, counting only answered cards', (
    tester,
  ) async {
    final env = TestEnv();
    final deck = await _deck(tester, env, _pairs);
    await pumpScreen(
      tester,
      CardGameScreen(deckId: deck, kind: GameKind.blitz),
      env: env,
    );
    await settle(tester);
    final word = tester.widget<Text>(find.byKey(const Key('drillWord'))).data!;
    await tester.tap(find.text(_pairs[word]!));
    await tester.pump(const Duration(seconds: 61));
    await settle(tester);
    expect(find.byKey(const Key('gameRight')), findsOneWidget);
    expect(find.byKey(const Key('gamePlayAgain')), findsOneWidget);
    await closeEnv(tester, env);
  });

  testWidgets('daily round mixes decks and is stored under its own best', (tester) async {
    final env = TestEnv();
    final a = await _deck(tester, env, {'hola': 'hello', 'adiós': 'bye'});
    await _deck(tester, env, {'gracias': 'thanks', 'agua': 'water'});
    await pumpScreen(tester, const CardGameScreen(kind: GameKind.drill), env: env);
    await settle(tester);
    for (var i = 0; i < 4; i++) {
      final word = tester.widget<Text>(find.byKey(const Key('drillWord'))).data!;
      await tester.tap(find.text(_pairs[word]!));
      await tester.pump(const Duration(seconds: 2));
    }
    await settle(tester);
    expect(find.byKey(const Key('gameBest')), findsOneWidget);
    final repo = FlashcardsRepository(env.db, env.clock);
    final best = await tester.runAsync(() async {
      return (await repo.gameBest('daily', 'drill'), await repo.gameBest(a, 'drill'));
    });
    expect(best, (100, 0));
    await closeEnv(tester, env);
  });
  for (final (tag, words) in [
    (
      'en',
      {
        'water': 'I drink water daily.',
        'bread': 'We bake bread at home.',
        'milk': 'She likes cold milk.',
        'tea': 'He makes hot tea.',
      },
    ),
    (
      'ar',
      {
        'ماء': 'أشرب ماء كل يوم.',
        'خبز': 'نصنع خبز في البيت.',
        'حليب': 'هي تحب حليب بارد.',
        'شاي': 'هو يصنع شاي ساخن.',
      },
    ),
  ]) {
    testWidgets('sentence game: complete the missing word, no review stored ($tag)', (tester) async {
      final env = TestEnv();
      late String deck;
      await tester.runAsync(() async {
        final repo = FlashcardsRepository(env.db, env.clock);
        deck = await repo.createDeck('Sentences', color: 0xFF6C4CFF);
        var n = 0;
        for (final e in words.entries) {
          await repo.addCard(
            deck,
            e.key,
            'meaning${n++}',
            extras: const CardExtras().copyWith(CardField.example, e.value),
          );
        }
      });
      await pumpScreen(
        tester,
        CardGameScreen(deckId: deck, kind: GameKind.sentence),
        localeTag: tag,
        env: env,
      );
      await settle(tester);
      for (var i = 0; i < words.length; i++) {
        final shown = tester.widget<Text>(find.byKey(const Key('sentenceText'))).data!;
        expect(shown, contains('___'));
        final word = words.entries.firstWhere((e) => shown == e.value.replaceFirst(e.key, '___')).key;
        await tester.tap(find.text(word));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(seconds: 3));
      }
      await settle(tester);
      expect(find.byKey(const Key('gameRight')), findsOneWidget);
      expect(find.byKey(const Key('gameDoneButton')), findsOneWidget);
      final rows = await tester.runAsync(() => env.db.select(env.db.cardReviews).get());
      expect(rows, isEmpty);
      await closeEnv(tester, env);
    });
  }

  testWidgets('sentence game: cards without a matching example give a clear message', (
    tester,
  ) async {
    final env = TestEnv();
    final deck = await _deck(tester, env, _pairs);
    await pumpScreen(
      tester,
      CardGameScreen(deckId: deck, kind: GameKind.sentence),
      env: env,
    );
    await settle(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(CardGameScreen)));
    expect(find.text(l10n.gameNeedSentences), findsOneWidget);
    expect(find.byKey(const Key('sentenceText')), findsNothing);
    await closeEnv(tester, env);
  });
}
