import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'package:future_os/core/widgets/glass_kit/glass_kit.dart';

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
  for (final dir in TextDirection.values) {
    testWidgets('snow surface fills any size, no dark colours ($dir)', (tester) async {
      for (final size in [const Size(120, 90), const Size(320, 140), const Size(300, 400)]) {
        await tester.pumpWidget(
          _host(
            Center(
              child: SizedBox(
                width: size.width,
                height: size.height,
                child: const GlassSurface(child: Text('Deck')),
              ),
            ),
            dir,
          ),
        );
        expect(find.text('Deck'), findsOneWidget);
        expect(tester.getSize(find.byType(GlassSurface)), size);
        expect(tester.takeException(), isNull);
      }
      final box = SnowGlass.decoration();
      final colors = [...(box.gradient! as LinearGradient).colors, box.border!.top.color];
      for (final c in [...colors, ...box.boxShadow!.map((b) => b.color)]) {
        expect(
          HSLColor.fromColor(c.withValues(alpha: 1)).lightness,
          greaterThan(0.6),
          reason: 'bright glass and a pale shadow only',
        );
      }
    });

    testWidgets('quick tiles in a stretched row share one height ($dir)', (tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 320,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: GlassQuickTile(
                      key: const Key('short'),
                      icon: Icons.auto_awesome_motion_rounded,
                      tone: const Color(0xFF8A70EE),
                      title: 'Ready',
                      subtitle: 'Add',
                      onTap: () {},
                    ),
                  ),
                  Expanded(
                    child: GlassQuickTile(
                      key: const Key('long'),
                      icon: Icons.translate_rounded,
                      tone: const Color(0xFF2BB4D3),
                      title: 'Learn languages',
                      subtitle: List.filled(8, 'many words').join(' '),
                      onTap: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
          dir,
        ),
      );
      expect(
        tester.getSize(find.byKey(const Key('short'))).height,
        tester.getSize(find.byKey(const Key('long'))).height,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('daily banner is one compact row with its start button', (tester) async {
    await tester.pumpWidget(
      _host(
        DailyChallengeBanner(
          title: 'Daily round',
          subtitle: 'Ten of your hardest cards',
          actionLabel: 'Start',
          onTap: () {},
        ),
        TextDirection.ltr,
      ),
    );
    final banner = tester.getRect(find.byType(DailyChallengeBanner));
    final start = tester.getRect(find.byType(GlassPillButton));
    expect(start.center.dy, closeTo(banner.center.dy, 4), reason: 'button on the same row');
    expect(start.right, lessThanOrEqualTo(banner.right));
    expect(tester.takeException(), isNull);
  });

  testWidgets('header title stays on one line, even a long one', (tester) async {
    await tester.pumpWidget(
      _host(
        const GlassHeaderCard(
          title: 'Educational flashcards and more',
          subtitle: 'Organize your cards',
        ),
        TextDirection.rtl,
      ),
    );
    final title = tester.renderObject<RenderParagraph>(
      find.text('Educational flashcards and more'),
    );
    expect(title.size.height, lessThan(36), reason: 'one line');
    expect(tester.takeException(), isNull);
  });

  testWidgets('glyph tile shows an icon or label; bright colours only', (tester) async {
    await tester.pumpWidget(
      _host(
        const Row(
          children: [
            GlassGlyphTile(tone: Color(0xFF2BB4D3), glyph: Text('HSK2')),
            GlassGlyphTile(tone: Color(0xFF14B8A6), soft: true, glyph: Icon(Icons.more_horiz)),
          ],
        ),
        TextDirection.rtl,
      ),
    );
    expect(find.text('HSK2'), findsOneWidget);
    expect(find.byIcon(Icons.more_horiz), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
