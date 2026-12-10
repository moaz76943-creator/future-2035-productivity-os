import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/widgets/glass_kit/glass_kit.dart';
import 'package:future_os/features/flashcards/application/deck_order.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/srs_scheduler.dart';
import 'package:future_os/features/flashcards/presentation/decks_screen.dart';
import 'package:future_os/features/flashcards/presentation/widgets/deck_level_icon.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

AppLocalizations _l10n(WidgetTester t) => AppLocalizations.of(t.element(find.byType(DecksScreen)));

void main() {
  for (final tag in ['en', 'ar']) {
    testWidgets('empty state then create deck with limits ($tag)', (tester) async {
      final env = TestEnv();
      await pumpScreen(tester, const DecksScreen(), localeTag: tag, env: env);
      await settle(tester);
      final l10n = _l10n(tester);
      expect(
        Directionality.of(tester.element(find.byType(DecksScreen))),
        tag == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(find.text(l10n.flashEmptyTitle), findsOneWidget);

      // The button closes the scrolling page: bring it into view like a user would.
      await tester.ensureVisible(find.byKey(const Key('newDeckFab')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('newDeckFab')));
      await settle(tester);
      // Empty name is rejected.
      await tester.tap(find.byKey(const Key('deckSaveButton')));
      await settle(tester);
      expect(find.text(l10n.validationNameRequired), findsOneWidget);

      await tester.enterText(find.byKey(const Key('deckNameField')), 'Español');
      await tester.enterText(find.byKey(const Key('deckDescriptionField')), 'Vocabulary');
      await tester.enterText(find.byKey(const Key('deckNewLimitField')), '7');
      await tester.enterText(find.byKey(const Key('deckReviewTargetField')), '40');
      await tester.tap(find.byKey(const Key('deckSaveButton')));
      await settle(tester);
      await tester.pump(const Duration(seconds: 1));

      final rows = (await tester.runAsync(() => env.db.select(env.db.decks).get()))!;
      expect(rows, hasLength(1));
      expect(rows.single.name, 'Español');
      expect(rows.single.description, 'Vocabulary');
      expect(rows.single.dailyNewLimit, 7);
      expect(rows.single.dailyReviewTarget, 40);
      expect(find.text('Español'), findsOneWidget);
      expect(find.text(l10n.deckNothingDue), findsNothing, reason: 'no discouraging banner');
      expect(find.byKey(const Key('starterDecksCard')), findsOneWidget);
      await env.dispose();
    });
  }

  testWidgets('due banner and deck pills reflect stored cards', (tester) async {
    final env = TestEnv();
    final repo = FlashcardsRepository(env.db, env.clock);
    await tester.runAsync(() async {
      final deck = await repo.createDeck('Words', color: 0xFF6C4CFF);
      final a = await repo.addCard(deck, 'a', 'b');
      await repo.addCard(deck, 'c', 'd');
      await repo.recordReview(a, ReviewRating.again);
    });
    env.clock.advance(const Duration(minutes: 2));
    await pumpScreen(tester, const DecksScreen(), env: env);
    await settle(tester);
    final l10n = _l10n(tester);
    expect(find.text(l10n.flashcardsDueBanner(1)), findsOneWidget);
    expect(find.byKey(const Key('reviewNowButton')), findsOneWidget);
    expect(find.text(l10n.deckCards(2)), findsNothing, reason: 'the count lives in the ring only');
    expect(find.text(l10n.flashcardsDueCount(1)), findsOneWidget);
    await env.dispose();
  });

  for (final tag in ['en', 'ar']) {
    testWidgets('glass screen: header line, one icon per deck, language bar ($tag)', (
      tester,
    ) async {
      final env = TestEnv();
      final repo = FlashcardsRepository(env.db, env.clock);
      await tester.runAsync(() async {
        await repo.createDeck('One', color: 0xFF2EC4B6);
        await repo.createDeck('Two', color: 0xFF6C5CE7);
      });
      // Tall enough to build the whole list, footer button included (it ends the list).
      await pumpScreen(
        tester,
        const DecksScreen(),
        localeTag: tag,
        env: env,
        size: const Size(800, 1600),
      );
      await settle(tester);
      final l10n = _l10n(tester);
      expect(find.text(l10n.flashTitle), findsOneWidget);
      expect(find.text(l10n.flashSubtitle), findsOneWidget);
      expect(find.byKey(const Key('cardSearchButton')), findsOneWidget);
      expect(find.byKey(const Key('decksMenu')), findsOneWidget);
      expect(find.byKey(const Key('newDeckFab')), findsOneWidget);
      expect(find.byKey(const Key('dailyRoundCard')), findsOneWidget);
      expect(find.byType(GlassTitleBar), findsOneWidget);
      expect(find.byType(DeckKindIcon), findsNWidgets(2), reason: 'no deck is without an icon');
      expect(find.byType(GlassProgressRing), findsNWidgets(2));
      expect(tester.takeException(), isNull);
      await env.dispose();
    });
  }

  for (final tag in ['en', 'ar']) {
    testWidgets('narrow phone: one row per deck, one number, 16dp gutters ($tag)', (tester) async {
      final env = TestEnv();
      final repo = FlashcardsRepository(env.db, env.clock);
      final id = (await tester.runAsync(() async {
        final deck = await repo.createDeck('One', color: 0xFF2EC4B6);
        await repo.addCard(deck, 'a', 'b');
        return deck;
      }))!;
      await pumpScreen(
        tester,
        const DecksScreen(),
        localeTag: tag,
        env: env,
        size: const Size(360, 800),
      );
      await settle(tester);
      final l10n = _l10n(tester);
      // The count shows once (in the ring); no "N cards" / "N new" badges.
      expect(find.text(l10n.deckCards(1)), findsNothing);
      expect(find.byType(GlassProgressRing), findsOneWidget);
      // Play and options sit on one row with the same size.
      final play = tester.getRect(find.byKey(Key('studyDeck_$id')));
      final more = tester.getRect(find.byKey(Key('deckMore_$id')));
      expect(play.center.dy, closeTo(more.center.dy, 1));
      expect(play.size, more.size);
      // Ring and icon never overlap.
      final ring = tester.getRect(find.byType(GlassProgressRing));
      final cover = tester.getRect(find.byType(DeckKindIcon));
      expect(ring.overlaps(cover), isFalse);
      // Quick tiles: same height, so the whole hint shows in both.
      expect(
        tester.getSize(find.byKey(const Key('starterDecksCard'))).height,
        tester.getSize(find.byKey(const Key('wordPacksCard'))).height,
      );
      final pill = tester.getRect(find.byType(GlassSectionHeader));
      expect(tag == 'ar' ? pill.right : pill.left, tag == 'ar' ? 360 - 16 : 16);
      expect(tester.takeException(), isNull);
      await env.dispose();
    });

    testWidgets('wide screen: two columns, centred in 720dp ($tag)', (tester) async {
      final env = TestEnv();
      final repo = FlashcardsRepository(env.db, env.clock);
      final ids = (await tester.runAsync(() async {
        return [
          for (final n in ['A', 'B', 'C']) await repo.createDeck('Deck $n', color: 0xFF2EC4B6),
        ];
      }))!;
      await pumpScreen(
        tester,
        const DecksScreen(),
        localeTag: tag,
        env: env,
        size: const Size(1000, 1600),
      );
      await settle(tester);
      Rect tile(int i) => tester.getRect(find.byKey(Key('deckMore_${ids[i]}')));
      final top = [for (var i = 0; i < 3; i++) tile(i).top];
      final sameRow = [for (var i = 1; i < 3; i++) (top[i] - top[0]).abs() < 4];
      expect(sameRow.where((b) => b).length, 1, reason: 'two tiles share a row, one wraps');
      final bar = tester.getRect(find.byType(GlassTitleBar));
      expect(bar.width, lessThanOrEqualTo(720 - 32 + 0.5));
      expect(bar.center.dx, closeTo(500, 1), reason: 'centred');
      expect(tester.takeException(), isNull);
      await env.dispose();
    });
  }

  testWidgets('each level deck wears its own level icon, others a kind icon', (tester) async {
    final env = TestEnv();
    final repo = FlashcardsRepository(env.db, env.clock);
    await tester.runAsync(() async {
      for (final name in ['English · A1', 'English · A2', 'English · B1', 'Plain']) {
        await repo.createDeck(name, color: 0xFF2EC4B6);
      }
    });
    await pumpScreen(tester, const DecksScreen(), env: env, size: const Size(411, 1400));
    await settle(tester);
    for (final level in ['A1', 'A2', 'B1']) {
      expect(find.byWidgetPredicate((w) => w is DeckLevelIcon && w.level == level), findsOneWidget);
    }
    expect(find.byType(DeckLevelIcon), findsNWidgets(3));
    final tones = {
      for (final w in tester.widgetList<GlassGlyphTile>(
        find.descendant(of: find.byType(DeckLevelIcon), matching: find.byType(GlassGlyphTile)),
      ))
        w.tone,
    };
    expect(tones, hasLength(3), reason: 'A1, A2 and B1 each have their own colour');
    expect(find.byType(DeckKindIcon), findsOneWidget, reason: 'the deck without a level');
    expect(tester.takeException(), isNull);
    await env.dispose();
  });

  testWidgets('long text and large font render without overflow', (tester) async {
    final env = TestEnv();
    final repo = FlashcardsRepository(env.db, env.clock);
    await tester.runAsync(() async {
      await repo.createDeck(
        'A very long deck name that keeps going and going for translation checks',
        description: List.filled(12, 'Description words').join(' '),
        color: 0xFF6C4CFF,
      );
    });
    await pumpScreen(
      tester,
      Builder(
        builder: (c) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(2)),
          child: const DecksScreen(),
        ),
      ),
      localeTag: 'ru',
      env: env,
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
    await env.dispose();
  });

  testWidgets('deck options from the list; decks can be dragged into a new order (ar)', (
    tester,
  ) async {
    final env = TestEnv();
    final repo = FlashcardsRepository(env.db, env.clock);
    final a = (await tester.runAsync(() => repo.createDeck('أول', color: 0xFF2EC4B6)))!;
    final b = (await tester.runAsync(() => repo.createDeck('ثانٍ', color: 0xFF6C5CE7)))!;
    await pumpScreen(tester, const DecksScreen(), localeTag: 'ar', env: env);
    await settle(tester);
    double y(String name) => tester.getTopLeft(find.text(name).first).dy;
    final firstBefore = y('أول') < y('ثانٍ') ? 'أول' : 'ثانٍ';

    await tester.tap(find.byKey(Key('deckMore_$a')));
    await settle(tester);
    expect(find.byKey(const Key('deckAction_delete')), findsOneWidget);
    await tester.tap(find.byKey(const Key('deckAction_arrange')));
    await settle(tester);
    final handle = find.byKey(Key('deckDrag_${firstBefore == 'أول' ? a : b}'));
    final drag = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 600));
    await drag.moveBy(const Offset(0, 140));
    await tester.pump();
    await drag.up();
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await settle(tester);
    }
    Navigator.of(tester.element(find.byKey(const Key('arrangeDecks')))).pop();
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(find.byKey(const Key('arrangeDecks')), findsNothing);
    final firstAfter = y('أول') < y('ثانٍ') ? 'أول' : 'ثانٍ';
    expect(firstAfter, isNot(firstBefore), reason: 'the dragged order is kept');
    await closeEnv(tester, env);
  });

  for (final tag in ['en', 'ar']) {
    testWidgets('each deck has a handle beside it: touch-drag reorders at once ($tag)', (
      tester,
    ) async {
      final env = TestEnv();
      final repo = FlashcardsRepository(env.db, env.clock);
      final a = (await tester.runAsync(() => repo.createDeck('أول', color: 0xFF2EC4B6)))!;
      final b = (await tester.runAsync(() => repo.createDeck('ثانٍ', color: 0xFF6C5CE7)))!;
      await pumpScreen(tester, const DecksScreen(), localeTag: tag, env: env);
      await settle(tester);
      double y(String name) => tester.getTopLeft(find.text(name).first).dy;
      final firstBefore = y('أول') < y('ثانٍ') ? 'أول' : 'ثانٍ';
      final handle = find.byKey(Key('deckHandle_${firstBefore == 'أول' ? a : b}'));
      expect(handle, findsOneWidget, reason: 'a handle sits beside every deck');

      // The handle sits at the end of the row: right in LTR, left in RTL.
      final screen = tester.getRect(find.byType(DecksScreen));
      final center = tester.getCenter(handle);
      expect(tag == 'ar' ? center.dx < screen.center.dx : center.dx > screen.center.dx, isTrue);

      // No long press: touch the handle and move.
      final drag = await tester.startGesture(center);
      await tester.pump(const Duration(milliseconds: 50));
      await drag.moveBy(const Offset(0, 160));
      await tester.pump();
      await drag.up();
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await settle(tester);
      }
      final firstAfter = y('أول') < y('ثانٍ') ? 'أول' : 'ثانٍ';
      expect(firstAfter, isNot(firstBefore), reason: 'the dragged order is kept');
      await closeEnv(tester, env);
    });
  }

  test('moveDeckInOrder only trades the places of the dragged group', () {
    final all = ['a', 'x', 'b', 'y', 'c'];
    expect(moveDeckInOrder(all, ['a', 'b', 'c'], 0, 2), ['b', 'x', 'c', 'y', 'a']);
    expect(moveDeckInOrder(all, ['a', 'b', 'c'], 2, 0), ['c', 'x', 'a', 'y', 'b']);
    expect(moveDeckInOrder(all, ['x', 'y'], 1, 0), ['a', 'y', 'b', 'x', 'c']);
  });
}
