import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:future_os/core/widgets/glass_kit/glass_kit.dart';
import 'package:future_os/features/flashcards/presentation/widgets/deck_cover.dart';

Widget _host(Widget child, TextDirection dir) => MaterialApp(
  home: Directionality(
    textDirection: dir,
    child: Scaffold(
      backgroundColor: const Color(0xFFF4FAFF),
      body: Center(child: SizedBox(width: 360, child: child)),
    ),
  ),
);

void main() {
  test('every art has a positive size and a sane ratio', () {
    for (final art in GlassArt.values) {
      expect(art.width, greaterThan(0), reason: art.name);
      expect(art.height, greaterThan(0), reason: art.name);
      expect(art.aspectRatio, closeTo(art.width / art.height, 1e-9));
    }
  });

  test('DeckCover resolves only stable keys', () {
    for (final cover in DeckCover.values) {
      expect(DeckCover.fromKey(cover.key), cover);
    }
    expect(DeckCover.fromKey(null), isNull);
    expect(DeckCover.fromKey('English B1'), isNull);
  });

  testWidgets('GlassArtImage derives the missing side from the art ratio', (tester) async {
    await tester.pumpWidget(
      _host(
        const Center(child: GlassArtImage(GlassArt.deckChemistry, width: 140)),
        TextDirection.ltr,
      ),
    );
    final size = tester.getSize(find.byType(GlassArtImage));
    expect(size.width, 140);
    expect(size.height, closeTo(140 / GlassArt.deckChemistry.aspectRatio, 0.01));
  });

  for (final dir in TextDirection.values) {
    group('render $dir', () {
      testWidgets('pill button keeps the art ratio and taps', (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          _host(
            Center(
              child: GlassPillButton(label: 'Start', height: 50, onPressed: () => taps++),
            ),
            dir,
          ),
        );
        final size = tester.getSize(find.byType(GlassPillButton));
        expect(size.width / size.height, closeTo(GlassArt.startPill.aspectRatio, 0.01));
        await tester.tap(find.text('Start'));
        expect(taps, 1);
        expect(tester.takeException(), isNull);
      });

      testWidgets('pill button exposes its tap to screen readers', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(GlassPillButton(label: 'Go', onPressed: () {}), dir));
        final node = tester.getSemantics(find.bySemanticsLabel('Go'));
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
        handle.dispose();
      });

      testWidgets('disabled pill button ignores taps', (tester) async {
        await tester.pumpWidget(_host(const GlassPillButton(label: 'Off', onPressed: null), dir));
        await tester.tap(find.text('Off'));
        expect(tester.takeException(), isNull);
      });

      testWidgets('deck cover card shows data and reacts to taps', (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          _host(
            SizedBox(
              width: 180,
              child: DeckCoverCard(
                cover: GlassArt.deckEnglishB1,
                title: 'English B1',
                countLabel: '120',
                progress: 0.5,
                onTap: () => taps++,
              ),
            ),
            dir,
          ),
        );
        expect(find.text('English B1'), findsOneWidget);
        expect(find.text('120'), findsOneWidget);
        expect(find.text('50'), findsOneWidget);
        await tester.tap(find.text('English B1'));
        expect(taps, 1);
        expect(tester.takeException(), isNull);
      });

      testWidgets('progress ring clamps and exposes its value', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(const GlassProgressRing(value: 1.7, semanticsLabel: 'Mastered'), dir),
        );
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Mastered'), findsOneWidget);
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      testWidgets('title bar (compact pill + gold rule) and art divider render', (tester) async {
        await tester.pumpWidget(
          _host(
            const Column(
              children: [
                GlassTitleBar(title: 'Languages', trailing: Text('3')),
                GlassArtDivider(),
              ],
            ),
            dir,
          ),
        );
        expect(find.text('Languages'), findsOneWidget);
        // A compact pill at the reading start; the gold rule fills the rest.
        final bar = tester.getRect(find.byType(GlassTitleBar));
        final pill = tester.getRect(find.byType(GlassSectionHeader));
        expect(pill.width, lessThan(bar.width * 0.7));
        expect(
          dir == TextDirection.ltr ? pill.left : pill.right,
          dir == TextDirection.ltr ? bar.left : bar.right,
        );
        final rule = tester.getRect(find.byType(GlassArtRule));
        expect(dir == TextDirection.ltr ? rule.left > pill.right : rule.right < pill.left, isTrue);
        expect(rule.width, greaterThan(bar.width * 0.3));
        // The title starts at the reading start, the count sits at the end.
        final title = tester.getCenter(find.text('Languages')).dx;
        final count = tester.getCenter(find.text('3')).dx;
        expect(title < count, dir == TextDirection.ltr);
        expect(tester.takeException(), isNull);
      });

      testWidgets('quick card taps and shows the whole hint', (tester) async {
        var taps = 0;
        const hint = 'Browse ready-made word packs for many languages and add one in a tap';
        await tester.pumpWidget(
          _host(
            SizedBox(
              width: 300,
              child: GlassQuickCard(
                icon: GlassArt.learnLanguages,
                title: 'Learn languages',
                subtitle: hint,
                onTap: () => taps++,
              ),
            ),
            dir,
          ),
        );
        final hintText = tester.widget<Text>(find.text(hint));
        expect(hintText.maxLines, isNull, reason: 'the hint wraps instead of being cut');
        expect(hintText.overflow, isNot(TextOverflow.ellipsis));
        await tester.tap(find.text('Learn languages'));
        expect(taps, 1);
        expect(tester.takeException(), isNull);
      });

      testWidgets('glass icon button has a 48dp target and taps', (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          _host(
            Center(
              child: GlassIconButton(
                art: GlassArt.optionsButton,
                size: 32,
                semanticLabel: 'Options',
                onPressed: () => taps++,
              ),
            ),
            dir,
          ),
        );
        final size = tester.getSize(find.byType(GlassIconButton));
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
        await tester.tap(find.byType(GlassIconButton));
        expect(taps, 1);
      });

      testWidgets('section header and divider render', (tester) async {
        await tester.pumpWidget(
          _host(
            const Column(
              children: [
                GlassSectionHeader(title: 'Languages'),
                GlassDivider(),
              ],
            ),
            dir,
          ),
        );
        expect(find.text('Languages'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('daily banner mirrors its order with the reading direction', (tester) async {
    Future<(double, double)> positions(TextDirection dir) async {
      await tester.pumpWidget(
        _host(
          DailyChallengeBanner(title: 'Daily', subtitle: 'Ten cards', progress: 0.3, onTap: () {}),
          dir,
        ),
      );
      final lightning = find.byWidgetPredicate(
        (w) => w is GlassArtImage && w.art == GlassArt.dailyLightning,
      );
      return (tester.getCenter(lightning).dx, tester.getCenter(find.text('Daily')).dx);
    }

    final (iconLtr, textLtr) = await positions(TextDirection.ltr);
    expect(iconLtr, lessThan(textLtr));
    final (iconRtl, textRtl) = await positions(TextDirection.rtl);
    expect(iconRtl, greaterThan(textRtl));
  });
  testWidgets('daily banner start button and card both open the round', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        DailyChallengeBanner(
          title: 'Daily',
          subtitle: 'Ten cards',
          actionLabel: 'Start',
          onTap: () => taps++,
        ),
        TextDirection.ltr,
      ),
    );
    await tester.tap(find.text('Start'));
    await tester.tap(find.text('Daily'));
    expect(taps, 2);
    expect(tester.takeException(), isNull);
  });

  for (final dir in TextDirection.values) {
    testWidgets('header card, round buttons and wide frame work ($dir)', (tester) async {
      var search = 0;
      var tile = 0;
      await tester.pumpWidget(
        _host(
          Column(
            children: [
              GlassHeaderCard(
                title: 'Flashcards',
                subtitle: 'Organize your cards',
                actions: [
                  GlassCircleButton(
                    icon: const Icon(Icons.search_rounded),
                    semanticLabel: 'Search',
                    onPressed: () => search++,
                  ),
                ],
              ),
              GlassWideFrameCard(onTap: () => tile++, child: const Text('Words')),
              GlassQuickTile(
                icon: GlassArt.readyDecks,
                title: 'Ready decks',
                subtitle: 'Add a set',
                onTap: () {},
              ),
            ],
          ),
          dir,
        ),
      );
      expect(find.text('Flashcards'), findsOneWidget);
      expect(find.text('Organize your cards'), findsOneWidget);
      final button = tester.getSize(find.byType(GlassCircleButton));
      expect(button.width, greaterThanOrEqualTo(48));
      expect(button.height, greaterThanOrEqualTo(48));
      await tester.tap(find.byType(GlassCircleButton));
      await tester.tap(find.text('Words'));
      expect((search, tile), (1, 1));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('scene top and bottom lay out the art without touching taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        Stack(
          children: [
            const SingleChildScrollView(child: GlassSceneTop(child: Text('Header'))),
            Align(
              alignment: Alignment.bottomCenter,
              child: GlassSceneBottom(
                child: GlassPillButton(label: 'New', onPressed: () => taps++),
              ),
            ),
          ],
        ),
        TextDirection.rtl,
      ),
    );
    expect(find.text('Header'), findsOneWidget);
    await tester.tap(find.text('New'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  test('every deck id gets a stable generic cover', () {
    expect(DeckCover.defaultFor('abc'), DeckCover.defaultFor('abc'));
    final used = {for (var i = 0; i < 200; i++) DeckCover.defaultFor('deck-$i')};
    expect(
      used,
      DeckCover.values.toSet()..remove(DeckCover.englishB1),
      reason: 'the B1 book has "B1" in its picture: a level, never a default',
    );
    expect(deckSlot(''), isNonNegative);
  });
}
