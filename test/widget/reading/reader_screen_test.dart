import 'package:future_os/core/database/app_database.dart' show ReadingTextsCompanion;
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/platform/focus_tools.dart';
import 'package:future_os/features/reading/application/reading_providers.dart';
import 'package:future_os/features/reading/data/reading_ambient.dart';
import 'package:future_os/features/reading/data/reading_speaker.dart';
import 'package:future_os/features/reading/presentation/reader_screen.dart';
import 'package:future_os/features/reading/presentation/reading_library_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../widget_helpers.dart';

void main() {
  testWidgets('library shows a saved text with its progress; reader plays and highlights', (tester) async {
    final speaker = MemoryReadingSpeaker(delay: const Duration(milliseconds: 50));
    final overrides = [
      readingSpeakerProvider.overrideWithValue(speaker),
      readingAmbientProvider.overrideWithValue(MemoryReadingAmbient()),
      focusToolsProvider.overrideWithValue(MemoryFocusTools()),
    ];
    final env = await pumpScreen(tester, const ReadingLibraryScreen(), overrides: overrides);
    await tester.runAsync(
      () => env.db.into(env.db.readingTexts).insert(
        ReadingTextsCompanion.insert(
          id: 'r1',
          title: const Value('Story'),
          body: const Value('First sentence here. Second one follows.'),
          charCount: const Value(40),
          language: const Value('en'),
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Story'), findsOneWidget);

    await pumpScreen(tester, const ReaderScreen(textId: 'r1'), env: env, overrides: overrides);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    expect(find.textContaining('First sentence', findRichText: true), findsWidgets);
    await tester.tap(find.byIcon(Icons.play_arrow_rounded).first);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump();
    expect(find.byIcon(Icons.pause_rounded), findsWidgets);
    await tester.tap(find.byIcon(Icons.pause_rounded).first);
    await tester.pump();
    expect(speaker.said.first.text, 'First sentence here.');
    expect(speaker.said.first.rate, 0.85);
    tester.view.physicalSize = const Size(300, 580) * tester.view.devicePixelRatio;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.skip_next_rounded), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });
}

