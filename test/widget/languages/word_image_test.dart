import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/data/word_images.dart';
import 'package:future_os/features/languages/presentation/word_image.dart';
import 'package:material_ui/material_ui.dart';

/// The picture on a word card: present by its key when the box has
/// one, and honestly absent — no placeholder, no broken frame — when
/// it does not.
void main() {
  Widget app(WordImages images) => ProviderScope(
    overrides: [wordImagesProvider.overrideWith((_) async => images)],
    child: const MaterialApp(
      home: Scaffold(body: WordImage(appKey: 'W00001', label: 'water')),
    ),
  );

  testWidgets('no entry for the key renders nothing at all', (tester) async {
    await tester.pumpWidget(app(WordImages.empty));
    await tester.pump();
    expect(find.byKey(const Key('wordImage_W00001')), findsNothing);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('an entry renders the 256 card image by key', (tester) async {
    final images = WordImages.parse(
      '{"items":{"W00001":{"card":"256/W00001.webp",'
      '"zoom":"512/W00001.webp"}}}',
    );
    await tester.pumpWidget(app(images));
    await tester.pump();
    expect(find.byKey(const Key('wordImage_W00001')), findsOneWidget);
    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as NetworkImage).url,
      '${WordImages.defaultBaseUrl}/256/W00001.webp',
    );
  });
}
