import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/card_import.dart';
import 'package:future_os/features/flashcards/presentation/deck_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

void main() {
  testWidgets('words sit in sections: a group shows its sections, a section shows its words', (
    tester,
  ) async {
    final env = TestEnv();
    final repo = FlashcardsRepository(env.db, env.clock);
    late String deck;
    await tester.runAsync(() async {
      deck = await repo.createDeck('Words', color: 0xFF6C4CFF);
      await repo.importParsed(deck, [
        const ImportedCard('bowl', 'Schüssel', tags: 'sec_kitchen_dishes'),
        const ImportedCard('soap', 'Seife', tags: 'sec_bathroom'),
        const ImportedCard('bed', 'Bett', tags: 'sec_bedroom_bath'), // a tag from before the split
        const ImportedCard('mine', 'meins'),
      ]);
    });
    await pumpScreen(tester, DeckScreen(deckId: deck), env: env);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await settle(tester);

    // Top level: the group and "my words" as cards; one study-all button, no add-card bar yet.
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('My words'), findsOneWidget);
    expect(find.byKey(const Key('studyAll')), findsOneWidget);
    expect(find.byKey(const Key('studySection')), findsNothing);

    await tester.tap(find.text('Home'));
    await settle(tester);
    expect(find.text('Bathroom'), findsOneWidget); // the split section, on its own again
    expect(find.text('Bedroom'), findsOneWidget); // the retired tag follows the first successor
    expect(find.text('Kitchen'), findsOneWidget);
    expect(find.byKey(const Key('studySection')), findsOneWidget);

    // Two levels: a section opens straight onto its words.
    await tester.tap(find.text('Bathroom'));
    await settle(tester);
    expect(find.text('soap'), findsOneWidget);
    expect(find.text('bowl'), findsNothing);

    await tester.tap(find.byKey(const Key('sectionBack')));
    await settle(tester);
    expect(find.text('Kitchen'), findsOneWidget);
    await closeEnv(tester, env);
  });
}
