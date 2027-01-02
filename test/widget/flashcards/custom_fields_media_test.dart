import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/platform/media_picker.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/card_layout.dart';
import 'package:future_os/features/flashcards/presentation/deck_screen.dart';
import 'package:future_os/features/flashcards/presentation/review_screen.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

class _Picker implements MediaPicker {
  @override
  Future<PickedMedia?> pick({required bool image}) async =>
      image ? const PickedMedia([1, 2, 3], 'dog.png') : const PickedMedia([9, 9], 'dog.m4a');
}

void main() {
  testWidgets('card form: custom fields of the deck and an image are saved', (tester) async {
    final env = TestEnv();
    final repo = FlashcardsRepository(env.db, env.clock);
    late String deck;
    await tester.runAsync(() async {
      deck = await repo.createDeck('German', color: 0xFF6C4CFF);
      await repo.saveLayout(
        deck,
        const CardLayout(
          customFields: [CustomField(id: 'c1', name: 'Plural')],
        ),
      );
    });
    await pumpScreen(
      tester,
      DeckScreen(deckId: deck),
      env: env,
      overrides: [mediaPickerProvider.overrideWithValue(_Picker())],
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('addCardFab')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('cardFrontField')), 'der Hund');
    await tester.enterText(find.byKey(const Key('cardBackField')), 'dog');
    await tester.enterText(find.byKey(const Key('customField_c1')), 'die Hunde');
    await tester.tap(find.byKey(const Key('media_front_image')));
    await settle(tester);
    expect(find.text('dog.png'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cardSaveButton')));
    await settle(tester);
    final card = (await tester.runAsync(() => env.db.select(env.db.flashcards).getSingle()))!;
    expect(card.custom, '{"c1":"die Hunde"}');
    final media = (await tester.runAsync(() => repo.mediaFor(card.id)))!;
    expect(media.single.side, 'front');
    expect(media.single.bytes, [1, 2, 3]);
    await closeEnv(tester, env);
  });

  testWidgets('review shows the front image, front fields with the question, back fields after', (
    tester,
  ) async {
    final env = TestEnv();
    final repo = FlashcardsRepository(env.db, env.clock);
    late String deck;
    await tester.runAsync(() async {
      deck = await repo.createDeck('German', color: 0xFF6C4CFF);
      await repo.saveLayout(
        deck,
        const CardLayout(
          customFields: [
            CustomField(id: 'c1', name: 'Plural'),
            CustomField(id: 'c2', name: 'Hint', side: CardSide.front),
          ],
        ),
      );
      final c = await repo.addCard(
        deck,
        'der Hund',
        'dog',
        custom: {'c1': 'die Hunde', 'c2': 'animal'},
      );
      await repo.addMedia(c, side: 'front', kind: 'image', bytes: [1, 2, 3]);
    });
    await pumpScreen(tester, ReviewScreen(deckId: deck), env: env);
    await settle(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(ReviewScreen)));
    expect(find.byKey(const Key('questionImage')), findsOneWidget);
    expect(find.text('animal'), findsOneWidget);
    expect(find.text('die Hunde'), findsNothing);
    await tester.tap(find.byKey(const Key('showAnswerButton')));
    await settle(tester);
    expect(find.text('die Hunde'), findsOneWidget);
    expect(find.text('Plural'), findsOneWidget);
    expect(find.text(l10n.flashcardsPlayAudio), findsNothing);
    await closeEnv(tester, env);
  });

  testWidgets('layout sheet: deleting a custom field offers undo in place', (tester) async {
    final env = TestEnv();
    final repo = FlashcardsRepository(env.db, env.clock);
    late String deck;
    await tester.runAsync(() async {
      deck = await repo.createDeck('German', color: 0xFF6C4CFF);
      await repo.saveLayout(
        deck,
        const CardLayout(
          customFields: [
            CustomField(id: 'c1', name: 'Plural'),
            CustomField(id: 'c2', name: 'Article'),
          ],
        ),
      );
    });
    await pumpScreen(tester, DeckScreen(deckId: deck), env: env);
    await settle(tester);
    await tester.tap(find.byKey(const Key('deckMenu')));
    await settle(tester);
    // The side panel scrolls; the layout entry starts below the fold.
    await tester.ensureVisible(find.byKey(const Key('deckMenu_layout')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('deckMenu_layout')));
    await settle(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(DeckScreen)));
    await tester.ensureVisible(find.byKey(const Key('customDelete_c1')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('customDelete_c1')));
    await settle(tester);
    expect(find.byKey(const Key('customName_c1')), findsNothing);
    expect(find.text(l10n.actionUndo), findsOneWidget);
    await tester.tap(find.text(l10n.actionUndo));
    await settle(tester);
    expect(find.byKey(const Key('customName_c1')), findsOneWidget);
    final layout = (await tester.runAsync(() => repo.layout(deck)))!;
    expect(layout.customFields.map((f) => f.id), ['c1', 'c2']);
    expect(layout.customFields.first.name, 'Plural');
    await closeEnv(tester, env);
  });

  testWidgets('card form: removing existing media offers undo in place', (tester) async {
    final env = TestEnv();
    final repo = FlashcardsRepository(env.db, env.clock);
    late String deck;
    late String card;
    await tester.runAsync(() async {
      deck = await repo.createDeck('German', color: 0xFF6C4CFF);
      card = await repo.addCard(deck, 'der Hund', 'dog');
      await repo.addMedia(card, side: 'front', kind: 'image', bytes: [1, 2, 3], name: 'old.png');
    });
    await pumpScreen(
      tester,
      DeckScreen(deckId: deck),
      env: env,
      overrides: [mediaPickerProvider.overrideWithValue(_Picker())],
    );
    await settle(tester);
    await tester.tap(find.text('der Hund'));
    await settle(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(DeckScreen)));
    expect(find.text('old.png'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('media_front_image')));
    await settle(tester);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('media_front_image')),
        matching: find.byTooltip(l10n.actionDelete),
      ),
    );
    await settle(tester);
    // The undo snack itself carries the file name, so scope to the chip.
    expect(
      find.descendant(
        of: find.byKey(const Key('media_front_image')),
        matching: find.text('old.png'),
      ),
      findsNothing,
    );
    expect(find.text(l10n.actionUndo), findsOneWidget);
    await tester.tap(find.text(l10n.actionUndo));
    await settle(tester);
    expect(find.text('old.png'), findsOneWidget);
    // Delete again, then pick a replacement: the stale undo must vanish so
    // it cannot silently discard the newly picked file.
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('media_front_image')),
        matching: find.byTooltip(l10n.actionDelete),
      ),
    );
    await settle(tester);
    expect(find.text(l10n.actionUndo), findsOneWidget);
    await tester.tap(find.byKey(const Key('media_front_image')));
    await settle(tester);
    expect(find.text('dog.png'), findsOneWidget);
    expect(find.text(l10n.actionUndo), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('cardSaveButton')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('cardSaveButton')));
    await settle(tester);
    final media = (await tester.runAsync(() => repo.mediaFor(card)))!;
    expect(media.single.name, 'dog.png');
    expect(media.single.bytes, [1, 2, 3]);
    await closeEnv(tester, env);
  });
}
