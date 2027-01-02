import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/presentation/decks_screen.dart';
import 'package:future_os/features/spaces/presentation/spaces_screen.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

/// Position on its own, at the plan's three reference sizes.
///
/// The failure was specific: the entrance was early with no decks and under
/// every deck with many, so the organizer who studies most had the longest
/// scroll to it. These tests measure taps and geometry, not preference. No
/// learners were involved, so they cannot say the new places are better
/// liked, only that languages no longer cost a scroll that grows with the
/// library and that no deck moved down the page to pay for it.
void main() {
  Future<TestEnv> decks(WidgetTester tester, int count) async {
    final env = TestEnv();
    await tester.runAsync(() async {
      final repo = FlashcardsRepository(env.db, env.clock);
      for (var i = 0; i < count; i++) {
        await repo.createDeck('Deck $i', color: 0xFF2EC4B6);
      }
    });
    await pumpScreen(tester, const DecksScreen(), env: env, withRouter: true);
    await settle(tester);
    return env;
  }

  for (final count in [1, 20]) {
    testWidgets('languages open from the cards menu without scrolling ($count decks)', (
      tester,
    ) async {
      final env = await decks(tester, count);
      // The decks keep the page: the first deck is on screen before any tap,
      // so the entrance did not buy its place with the organizer's scroll.
      expect(find.text('Deck 0'), findsOneWidget);
      await tester.tap(find.byKey(const Key('decksMenu')));
      await settle(tester);
      expect(find.byKey(const Key('learnMenuItem')), findsOneWidget);
      await tester.tap(find.byKey(const Key('learnMenuItem')));
      await settle(tester);
      expect(find.text('route:/learn'), findsOneWidget);
      await closeEnv(tester, env);
    });
  }

  testWidgets('the browsing tile still waits under the decks, unchanged', (tester) async {
    final env = await decks(tester, 1);
    await scrollPageTo(tester, find.byKey(const Key('wordPacksCard')));
    expect(find.byKey(const Key('wordPacksCard')), findsOneWidget);
    expect(find.byKey(const Key('starterDecksCard')), findsOneWidget);
    await closeEnv(tester, env);
  });

  for (final tag in ['en', 'ar']) {
    testWidgets('spaces holds languages beside the other modules ($tag)', (tester) async {
      final env = await pumpScreen(
        tester,
        const SpacesScreen(),
        localeTag: tag,
        withRouter: true,
      );
      await settle(tester);
      final l10n = AppLocalizations.of(tester.element(find.byType(SpacesScreen)));
      final learn = find.byKey(const Key('space_/learn'));
      expect(learn, findsOneWidget);
      expect(find.text(l10n.wordPacksTitle), findsOneWidget);
      // First in the grid, so it sits above reading rather than after the
      // settings and the trash. Everything that was here still is.
      expect(
        tester.getTopLeft(learn).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('space_/reading'))).dy),
      );
      for (final route in [
        '/projects',
        '/flashcards',
        '/sounds',
        '/reading',
        '/notes',
        '/goals',
        '/habits',
        '/insights',
        '/search',
        '/assistant',
        '/settings',
        '/trash',
        '/help',
      ]) {
        expect(find.byKey(Key('space_$route')), findsOneWidget, reason: route);
      }
      await tester.ensureVisible(learn);
      await settle(tester);
      await tester.tap(learn);
      await settle(tester);
      expect(find.text('route:/learn'), findsOneWidget);
      await closeEnv(tester, env);
    });
  }
}
