import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/study.dart';
import 'package:future_os/features/flashcards/presentation/review_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

void main() {
  testWidgets('multiple choice in a one-card deck falls back to the normal flip', (tester) async {
    final env = TestEnv();
    late String deck;
    await tester.runAsync(() async {
      final repo = FlashcardsRepository(env.db, env.clock);
      deck = await repo.createDeck('Tiny', color: 0xFF6C4CFF);
      await repo.addCard(deck, 'hola', 'hello');
    });
    await pumpScreen(
      tester,
      ReviewScreen(deckId: deck, mode: StudyMode.choice),
      env: env,
    );
    await settle(tester);
    expect(find.byKey(const Key('choice_0')), findsNothing);
    expect(find.byKey(const Key('showAnswerButton')), findsOneWidget);
    await tester.tap(find.byKey(const Key('showAnswerButton')));
    await settle(tester);
    expect(find.byKey(const Key('rating_good')), findsOneWidget);
    await closeEnv(tester, env);
  });
}
