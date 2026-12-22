import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/curated_word_media.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/domain/card_extras.dart';
import 'package:future_os/features/flashcards/presentation/review_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

final webp256 = base64Decode(
  'UklGRrwAAABXRUJQVlA4ILAAAAAwEQCdASoAAQABPm02mUmkIyKhICgAgA2JaW7hdrEe3AAAE9gHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snCgAD+/Qp//ySPVzHQf//zYH7efbzwsAAAAAAAAAAAAA==',
);
final webp512 = base64Decode(
  'UklGRiICAABXRUJQVlA4IBYCAACQOgCdASoAAgACPm02mUmkIyKhIAgAgA2JaW7hd2Ee3AAAFpbJyHvtk5D32ych77ZQMvFych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOQ99snIe+2TkPfbJyHvtk5D32ych77ZOP4AA/v+y3f//JI9XMoJ//522o9MNCkG+dacCr9BEQYSgQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
);

void main() {
  for (final key in [
    'home.furniture.chair',
    'phrases.sights.can_i_take_photos_here',
    'study.verbs_daily.grow',
  ]) {
    testWidgets('review fetches 256 on flip and 512 only in zoom ($key)', (tester) async {
      final env = TestEnv();
      final repository = FlashcardsRepository(env.db, env.clock);
      final requests = <String>[];
      http.Response catalog(Uint8List member, {required bool zoom}) => http.Response(
        jsonEncode({
          'format': 1,
          'items': {key: 'img'},
          'archives': {
            'a': {
              'name': 'deep-focus-vocabulary-webp-test-${zoom ? 512 : 256}.zip',
              'ref': '377f67b2fe29670447f22fe942e6dfb7d4b86bb2',
              'bytes': 1000,
            },
          },
          'files': {
            'img': {
              'archive': 'a',
              'offset': 30,
              'length': member.length,
              'size': member.length,
              'method': 0,
            },
          },
        }),
        200,
      );
      final loaded = CuratedWordMedia(
        MockClient((request) async {
          final path = request.url.path;
          requests.add(path);
          if (path.endsWith('index.json')) return catalog(webp256, zoom: false);
          if (path.endsWith('index_512.json')) return catalog(webp512, zoom: true);
          final member = path.endsWith('512.zip') ? webp512 : webp256;
          return http.Response.bytes(
            member,
            206,
            headers: {'content-range': 'bytes 30-${29 + member.length}/1000'},
          );
        }),
      );
      late final String deck;
      await tester.runAsync(() async {
        deck = await repository.createDeck('Exact keys', color: 1);
        await repository.addCard(deck, 'Vorderseite', 'Answer', extras: CardExtras(const {}, key));
      });
      await pumpScreen(
        tester,
        ReviewScreen(deckId: deck),
        env: env,
        overrides: [curatedWordMediaProvider.overrideWithValue(loaded)],
      );
      await settle(tester);
      expect(requests, isEmpty);
      await tester.tap(find.byKey(const Key('flipCard')));
      await settle(tester);
      expect(find.text('Answer'), findsOneWidget);
      expect(find.byKey(const Key('answerImage')), findsOneWidget);
      expect(requests.any((path) => path.endsWith('256.zip')), isTrue);
      expect(requests.any((path) => path.contains('512')), isFalse);
      await tester.tap(find.byKey(const Key('zoomAnswerImage')));
      await settle(tester);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(requests.any((path) => path.endsWith('512.zip')), isTrue);
      await tester.tap(find.byType(CloseButton).last);
      await settle(tester);
      expect(find.byType(InteractiveViewer), findsNothing);
      expect(find.text('Answer'), findsOneWidget);
      await closeEnv(tester, env);
    });
  }
}
