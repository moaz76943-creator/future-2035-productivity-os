import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/card_game.dart';
import 'package:future_os/features/flashcards/presentation/card_game_screen.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

Future<String> _levelDeck(WidgetTester tester, TestEnv env) async {
  late String deck;
  await tester.runAsync(() async {
    final repo = FlashcardsRepository(env.db, env.clock);
    deck = await repo.createDeck('Levels', color: 0xFF6C4CFF);
    var n = 0;
    for (final lvl in ['A1', 'A1', 'A1', 'A1', 'B1', 'B1']) {
      await repo.addCard(deck, 'word${n++}', 'meaning$n', tags: lvl);
    }
  });
  return deck;
}

void main() {
  testWidgets('level filter: a level with fewer than 4 cards gives a clear message', (tester) async {
    final env = TestEnv();
    final deck = await _levelDeck(tester, env);
    await pumpScreen(
      tester,
      CardGameScreen(deckId: deck, kind: GameKind.drill, level: 'B1'),
      localeTag: 'en',
      env: env,
    );
    await settle(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(CardGameScreen)));
    expect(find.text(l10n.gameNeedCards), findsOneWidget);
    await closeEnv(tester, env);
  });

  testWidgets('level filter: a level with 4 cards starts the game', (tester) async {
    final env = TestEnv();
    final deck = await _levelDeck(tester, env);
    await pumpScreen(
      tester,
      CardGameScreen(deckId: deck, kind: GameKind.drill, level: 'A1'),
      localeTag: 'en',
      env: env,
    );
    await settle(tester);
    expect(find.byKey(const Key('drillWord')), findsOneWidget);
    await closeEnv(tester, env);
  });
}
