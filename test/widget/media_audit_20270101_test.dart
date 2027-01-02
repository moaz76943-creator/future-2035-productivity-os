import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/app/localization/app_locales.dart';
import 'package:future_os/core/design_system/tokens.dart';
import 'package:future_os/core/speech/tts_service.dart';
import 'package:future_os/core/widgets/glass_kit/glass_art.dart';
import 'package:future_os/features/flashcards/data/curated_word_media.dart';
import 'package:future_os/features/languages/presentation/search_field.dart';
import 'package:future_os/features/languages/presentation/word_image.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

double _contrastOnWhite(Color c) => 1.05 / (c.computeLuminance() + 0.05);

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAwMCAO+ip1sAAAAASUVORK5CYII=',
);

class _FakeMedia extends CuratedWordMedia {
  _FakeMedia() : super(http.Client());

  @override
  Future<Uint8List?> imageFor(
    String key, {
    String? frontLocale,
    String? backLocale,
    bool large = false,
  }) async => _png;
}

Widget _host(Widget child) => MaterialApp(
  localizationsDelegates: AppLocales.delegates,
  supportedLocales: AppLocales.locales,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  group('contrast: fills that carry white text or icons', () {
    test('every module hue deepened for white reaches 4.5:1', () {
      for (final hue in ModuleHue.values) {
        expect(
          _contrastOnWhite(fillForWhiteText(hue.a)),
          greaterThanOrEqualTo(4.5),
          reason: hue.name,
        );
      }
    });

    test('mutation guard: the raw bright hues really do fail', () {
      // If a call site goes back to raw hue.a under white, this is the
      // measured failure it reintroduces (lagoon, turquoise, seafoam).
      expect(_contrastOnWhite(ModuleHue.flashcards.a), lessThan(3.0));
      expect(_contrastOnWhite(ModuleHue.sounds.a), lessThan(3.0));
      expect(_contrastOnWhite(Palette.lagoonInk), greaterThanOrEqualTo(4.5));
    });
  });

  group('weak phone: images decode near display size', () {
    testWidgets('glass nav art shown at 48dp decodes at 48dp x dpr, not 512px', (tester) async {
      await tester.pumpWidget(_host(const GlassArtImage(GlassArt.navHome, width: 48)));
      final image = tester.widget<Image>(find.byType(Image));
      final provider = image.image as ResizeImage;
      final dpr = tester.view.devicePixelRatio;
      expect(provider.width, (48 * dpr).round());
      expect(provider.width, lessThan(GlassArt.navHome.width));
    });

    testWidgets('word thumbnail shown at 56dp decodes at 56dp x dpr, not 256px', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [curatedWordMediaProvider.overrideWithValue(_FakeMedia())],
          child: _host(
            const WordImage(
              conceptKey: 'home.furniture.chair',
              label: 'chair',
              frontTag: 'en',
              backTag: 'ar',
            ),
          ),
        ),
      );
      await tester.pump();
      final image = tester.widget<Image>(find.byType(Image));
      final provider = image.image as ResizeImage;
      expect(provider.width, (56 * tester.view.devicePixelRatio).round());
    });
  });

  group('word image zoom', () {
    testWidgets('dialog has a named close button that dismisses it', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [curatedWordMediaProvider.overrideWithValue(_FakeMedia())],
          child: _host(
            const WordImage(
              conceptKey: 'home.furniture.chair',
              label: 'chair',
              frontTag: 'en',
              backTag: 'ar',
            ),
          ),
        ),
      );
      // Settle first: one pump can leave the thumbnail at zero size
      // while its bytes decode, and a tap then misses entirely (the
      // shard-1 failure; same root cause #675 fixed in word_image_test).
      await tester.pumpAndSettle();
      final thumb = find.byKey(const Key('wordImage_home.furniture.chair'));
      expect(thumb, findsOneWidget);
      expect(tester.getSize(thumb).width, greaterThan(0));
      // One merged TalkBack node: word label, image+button, tap action.
      final semantics = tester.ensureSemantics();
      expect(
        tester.getSemantics(thumb),
        matchesSemantics(
          label: 'chair',
          isImage: true,
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
      await tester.ensureVisible(thumb);
      await tester.pumpAndSettle();
      await tester.tap(thumb);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('wordImageClose')), findsOneWidget);
      expect(
        tester.widget<IconButton>(find.byKey(const Key('wordImageClose'))).tooltip,
        isNotEmpty,
      );
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(find.byKey(const Key('wordImageClose')));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    });
  });

  group('search clear', () {
    testWidgets('clear appears only with a query and empties it in one tap', (tester) async {
      final controller = TextEditingController();
      var query = '';
      var clears = 0;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => SectionSearchField(
              fieldKey: const Key('s'),
              controller: controller,
              hint: 'Search',
              hasQuery: query.isNotEmpty,
              onChanged: (v) => setState(() => query = v),
              onClear: () => setState(() {
                clears++;
                controller.clear();
                query = '';
              }),
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('learnSearchClear')), findsNothing);
      await tester.enterText(find.byKey(const Key('s')), 'xyz');
      await tester.pump();
      expect(find.byKey(const Key('learnSearchClear')), findsOneWidget);
      await tester.tap(find.byKey(const Key('learnSearchClear')));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(clears, 1);
      expect(find.byKey(const Key('learnSearchClear')), findsNothing);
    });

    testWidgets('no-results row offers the same one-tap exit', (tester) async {
      var clears = 0;
      await tester.pumpWidget(_host(SearchNoResults(onClear: () => clears++)));
      await tester.tap(find.byKey(const Key('learnSearchClearEmpty')));
      expect(clears, 1);
    });
  });

  group('audio: tts channel safety', () {
    const channel = MethodChannel('future_os/tts');
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (call) async {
          calls.add(call);
          return switch (call.method) {
            'speak' => 'ok',
            'voices' => [
              {'name': 'good', 'locale': 'en-US'},
              {'name': '', 'locale': 'en-US'},
              {'name': 'no-locale', 'locale': ''},
              {'name': 'null-locale'},
            ],
            _ => null,
          };
        },
      );
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    });

    test('wild or non-finite rate/pitch never reach the engine', () async {
      const tts = PlatformTtsService();
      await tts.speak('hello', languageTag: 'en', rate: 99, pitch: -5);
      var args = calls.single.arguments as Map;
      expect(args['rate'], 3.0);
      expect(args['pitch'], 0.5);
      calls.clear();
      await tts.speak('hello', languageTag: 'en', rate: double.nan, pitch: double.infinity);
      args = calls.single.arguments as Map;
      expect(args['rate'], 1.0);
      expect(args['pitch'], 1.0);
    });

    test('a voice with no name or locale is not listed as proof', () async {
      const tts = PlatformTtsService();
      final voices = await tts.voices();
      expect(voices.map((v) => v.name), ['good']);
      expect(voices.single.localeTag, 'en-US');
    });
  });
}
