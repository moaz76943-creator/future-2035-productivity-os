import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/curated_word_media.dart';
import 'package:future_os/features/languages/domain/content_records.dart';
import 'package:future_os/features/languages/presentation/word_image.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

/// A picture box with two concepts in it and nothing else, so absence in
/// these tests is the box's answer, not a network failure.
class _FakeMedia extends CuratedWordMedia {
  _FakeMedia(this._pictures) : super(http.Client());

  final Map<String, Uint8List> _pictures;
  final asked = <String>[];

  @override
  Future<Uint8List?> imageFor(
    String key, {
    String? frontLocale,
    String? backLocale,
    bool large = false,
  }) async {
    asked.add(key);
    // One locale hold, to prove the row's languages reach the box.
    if (key == 'home.furniture.chair' && frontLocale == 'xx') return null;
    return _pictures[key];
  }
}

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAwMCAO+ip1sAAAAASUVORK5CYII=',
);

Widget _row(_FakeMedia media, WordImage image) => ProviderScope(
  overrides: [curatedWordMediaProvider.overrideWithValue(media)],
  child: MaterialApp(home: Scaffold(body: Row(children: [image, const Text('word')]))),
);

void main() {
  group('Concept.pictureKey', () {
    Concept concept({String branch = 'home.furniture', String? en = 'chair'}) => Concept(
      id: 'W00001',
      branch: branch,
      sectionMain: '',
      sectionSub: '',
      en: en,
    );

    test('is branch plus the slug of the English name', () {
      expect(concept().pictureKey, 'home.furniture.chair');
      expect(
        concept(branch: 'home.appliances', en: 'air conditioner').pictureKey,
        'home.appliances.air_conditioner',
      );
      expect(concept(en: '  T-shirt ').pictureKey, 'home.furniture.t_shirt');
    });

    test('is null without a branch or an English name: no guess', () {
      expect(concept(branch: '').pictureKey, isNull);
      expect(concept(en: null).pictureKey, isNull);
      expect(concept(en: '   ').pictureKey, isNull);
    });
  });

  testWidgets('a concept with a picture shows its own picture', (tester) async {
    final media = _FakeMedia({'home.furniture.chair': _png});
    await tester.pumpWidget(
      _row(
        media,
        const WordImage(
          conceptKey: 'home.furniture.chair',
          label: 'chair',
          frontTag: 'en',
          backTag: 'ar',
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('wordImage_home.furniture.chair')), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('the same concept in another language asks for the same key', (tester) async {
    final media = _FakeMedia({'home.furniture.chair': _png});
    await tester.pumpWidget(
      _row(
        media,
        const WordImage(
          conceptKey: 'home.furniture.chair',
          label: 'كرسي',
          frontTag: 'ar',
          backTag: 'en',
        ),
      ),
    );
    await tester.pump();
    expect(media.asked, ['home.furniture.chair']);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('a different meaning never borrows another concept picture', (tester) async {
    final media = _FakeMedia({'home.furniture.chair': _png});
    await tester.pumpWidget(
      _row(
        media,
        const WordImage(
          conceptKey: 'home.furniture.table',
          label: 'table',
          frontTag: 'en',
          backTag: 'ar',
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('no key and a locale hold are both honest absence', (tester) async {
    final media = _FakeMedia({'home.furniture.chair': _png});
    await tester.pumpWidget(
      _row(
        media,
        const WordImage(conceptKey: null, label: 'chair', frontTag: 'en', backTag: 'ar'),
      ),
    );
    await tester.pump();
    expect(find.byType(Image), findsNothing);
    expect(media.asked, isEmpty);

    await tester.pumpWidget(
      _row(
        media,
        const WordImage(
          conceptKey: 'home.furniture.chair',
          label: 'chair',
          frontTag: 'xx',
          backTag: 'ar',
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('audit D6: zoom dialog has a visible close button that dismisses', (tester) async {
    final media = _FakeMedia({'home.furniture.chair': _png});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [curatedWordMediaProvider.overrideWithValue(media)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: WordImage(
              conceptKey: 'home.furniture.chair',
              label: 'chair',
              frontTag: 'en',
              backTag: 'ar',
            ),
          ),
        ),
      ),
    );
    // The thumbnail slot is a fixed 56x56 even before its bytes decode:
    // Image.memory alone measures zero until its first frame, which is
    // how release runs 76/77 failed here (1646 passed, this one at width
    // 0) while sharded CI happened to decode in time. No settle can wait
    // for a decode, so the size must not depend on one.
    await tester.pumpAndSettle();
    final thumb = find.byKey(const Key('wordImage_home.furniture.chair'));
    expect(thumb, findsOneWidget);
    expect(tester.getSize(thumb), const Size(56, 56));
    await tester.ensureVisible(thumb);
    await tester.pumpAndSettle();
    await tester.tap(thumb);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wordImageClose')), findsOneWidget);
    await tester.tap(find.byKey(const Key('wordImageClose')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wordImageClose')), findsNothing);
  });
}
