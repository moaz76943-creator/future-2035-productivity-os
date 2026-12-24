import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/presentation/decks_screen.dart';
import 'package:future_os/features/languages/presentation/section_order.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../widget_helpers.dart';

/// The entrance a beginner meets first, in both reading directions.
///
/// Wording only: this test says nothing about where the card sits, because
/// that is the other half of the change and it has its own tests.
void main() {
  for (final tag in ['en', 'ar']) {
    testWidgets('an empty cards tab offers languages by their sections ($tag)', (tester) async {
      final env = await pumpScreen(tester, const DecksScreen(), localeTag: tag);
      await settle(tester);
      final l10n = AppLocalizations.of(tester.element(find.byType(DecksScreen)));
      expect(find.byKey(const Key('wordPacksEmpty')), findsOneWidget);
      expect(find.text(l10n.wordPacksTitle), findsOneWidget);
      expect(find.text(learnEntranceSubtitle(l10n)), findsOneWidget);
      // The word-list line belongs to the word-packs sheet, not to /learn.
      expect(find.text(l10n.wordPacksHint), findsNothing);
      // Nothing here drags a non-learner into setting a language up: the
      // card is an offer beside the starter decks, and the decks screen
      // keeps its own new-deck button (T06).
      expect(find.byKey(const Key('starterDecksEmpty')), findsOneWidget);
      expect(find.byKey(const Key('newDeckFab')), findsOneWidget);
      await closeEnv(tester, env);
    });
  }
}
