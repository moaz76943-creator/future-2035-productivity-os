import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cryptography/cryptography.dart';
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

const _directory = 'content-packs/vocabulary';
const _phrase = 'phrases.airport.could_i_have_a_blanket_and_a_pillow';
const _word = 'home.appliances.air_conditioner';
const _verb = 'study.verbs_daily.absorb';
const _held = 'home.tools_repair.paintbrush';
const _restored = 'world.vehicles.dashboard';
const _baselinePath = 'test/fixtures/approved_catalog_baseline.json';

class _RealFixtures {
  final paths = <String>[];
  bool offline = false;

  http.Client get client => MockClient((request) async {
    final filename = request.url.pathSegments.last;
    paths.add(filename);
    if (offline) throw const SocketException('fixture offline');
    final file = File('$_directory/$filename');
    if (!file.existsSync()) return http.Response('', 404);
    final bytes = file.readAsBytesSync();
    if (filename.endsWith('.json')) return http.Response.bytes(bytes, 200);
    final range = RegExp(r'^bytes=(\d+)-(\d+)$').firstMatch(request.headers['range'] ?? '');
    if (range == null) return http.Response('', 416);
    final first = int.parse(range[1]!);
    final last = int.parse(range[2]!);
    return http.Response.bytes(
      Uint8List.sublistView(bytes, first, last + 1),
      206,
      headers: {'content-range': 'bytes $first-$last/${bytes.length}'},
    );
  });
}

Future<(int, int)> _dimensions(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  try {
    final frame = await codec.getNextFrame();
    try {
      return (frame.image.width, frame.image.height);
    } finally {
      frame.image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

// A canonical record protects both the logical identity and its immutable
// on-demand byte range. A future batch can add entries without changing it.
List<Object?> _bindingRecord(Map<dynamic, dynamic> index, String key) {
  final id = (index['items'] as Map)[key];
  final file = (index['files'] as Map)[id] as Map;
  final archive = (index['archives'] as Map)[file['archive']] as Map;
  return [
    key,
    id,
    file['archive'],
    file['offset'],
    file['length'],
    file['size'],
    file['method'],
    archive['name'],
    archive['ref'],
    archive['bytes'],
  ];
}

Future<String> _bindingDigest(Map<dynamic, dynamic> index, List<String> keys) async {
  final records = keys.map((key) => _bindingRecord(index, key)).toList();
  final hash = await Sha256().hash(utf8.encode(jsonEncode(records)));
  return hash.bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
}

void main() {
  test('pinned v1 primary/zoom preserve all approved bindings and byte ranges', () async {
    final primary = jsonDecode(File('$_directory/app_media_index.json').readAsStringSync()) as Map;
    final zoom = jsonDecode(File('$_directory/app_media_index_512.json').readAsStringSync()) as Map;
    expect(primary['format'], 1);
    expect(zoom['format'], 1);
    final items = primary['items'] as Map;
    expect(zoom['items'], items);
    final baseline = jsonDecode(File(_baselinePath).readAsStringSync()) as Map;
    expect(baseline['version'], 1);
    final protectedKeys = <String>{};
    for (final entry in baseline['groups'] as List) {
      final group = entry as Map;
      final keys = List<String>.from(group['keys'] as List);
      expect(keys, isNotEmpty);
      expect(keys.toSet().length, keys.length);
      expect(protectedKeys.intersection(keys.toSet()), isEmpty);
      protectedKeys.addAll(keys);
      final name = group['name'];
      expect(items.keys, containsAll(keys), reason: 'Approved group: $name');
      expect(
        await _bindingDigest(primary, keys),
        group['sha256_256'],
        reason: 'Approved group 256: $name',
      );
      expect(
        await _bindingDigest(zoom, keys),
        group['sha256_512'],
        reason: 'Approved group 512: $name',
      );
    }
    expect(protectedKeys, isNotEmpty);
    final holds = primary['locale_holds'] as Map;
    for (final entry in (baseline['locale_holds'] as Map).entries) {
      expect(
        holds[entry.key],
        containsAll(entry.value as List),
        reason: 'Previously protected locale: ${entry.key}',
      );
    }
    expect(items.containsKey(_phrase), isTrue, reason: 'Verified Dot sentence archive restored');
    expect(primary['locale_holds'], zoom['locale_holds']);
    for (final index in [primary, zoom]) {
      final archives = index['archives'] as Map;
      for (final archive in archives.values) {
        final data = archive as Map;
        expect(File('$_directory/${data['name']}').lengthSync(), data['bytes']);
      }
    }
  });

  for (final (key, family) in [
    (_word, 'deep-focus-legacy-dual-'),
    (_verb, 'deep-focus-legacy-dual-'),
    (_phrase, 'deep-focus-dfs-approved-'),
    (_restored, 'deep-focus-legacy-dual-'),
  ]) {
    testWidgets('real bound WebPs reveal and zoom in ReviewScreen: $key', (tester) async {
      final fixture = _RealFixtures();
      final env = TestEnv();
      final repo = FlashcardsRepository(env.db, env.clock);
      final media = CuratedWordMedia(fixture.client);
      late final String deck;
      await tester.runAsync(() async {
        deck = await repo.createDeck('Exact catalog', color: 1);
        await repo.addCard(deck, 'Vorderseite', 'Answer', extras: CardExtras(const {}, key));
      });
      await pumpScreen(
        tester,
        ReviewScreen(deckId: deck),
        env: env,
        overrides: [curatedWordMediaProvider.overrideWithValue(media)],
      );
      await settle(tester);
      expect(fixture.paths, isEmpty);
      await tester.tap(find.byKey(const Key('flipCard')));
      await settle(tester);
      final image = tester.widget<Image>(find.byKey(const Key('answerImage')));
      expect(fixture.paths.any((path) => path.startsWith(family) && path.contains('256')), isTrue);
      expect(fixture.paths.any((path) => path.contains('512')), isFalse);
      final bytes = (image.image as MemoryImage).bytes;
      expect(await tester.runAsync(() => _dimensions(bytes)), (256, 256));

      await tester.tap(find.byKey(const Key('zoomAnswerImage')));
      await settle(tester);
      final zoom = tester.widget<Image>(
        find.descendant(of: find.byType(InteractiveViewer), matching: find.byType(Image)),
      );
      expect(fixture.paths.any((path) => path.startsWith(family) && path.contains('512')), isTrue);
      expect(await tester.runAsync(() => _dimensions((zoom.image as MemoryImage).bytes)), (
        512,
        512,
      ));
      await closeEnv(tester, env);
    });
  }

  test('real catalog cache survives offline restart; real locale hold still applies', () async {
    final fixture = _RealFixtures();
    final directory = await Directory.systemTemp.createTemp();
    addTearDown(() => directory.delete(recursive: true));
    CuratedWordMedia media() =>
        CuratedWordMedia(fixture.client, cacheDirectory: () async => directory);
    final online = media();
    final allowed = await online.imageFor(_held, frontLocale: 'en', backLocale: 'fr');
    expect(allowed, isNotNull);
    final original = await online.imageFor(_word, frontLocale: 'en', backLocale: 'de', large: true);
    expect(original, isNotNull);
    expect(await _dimensions(original!), (512, 512));
    fixture.offline = true;
    fixture.paths.clear();
    final offline = media();
    expect(await offline.imageFor(_held, frontLocale: 'en', backLocale: 'az'), isNull);
    expect(await offline.imageFor(_held, frontLocale: 'en', backLocale: 'fr'), allowed);
    expect(
      await offline.imageFor(_word, frontLocale: 'en', backLocale: 'de', large: true),
      original,
    );
    expect(fixture.paths.any((p) => p.endsWith('.zip')), isFalse);
  });

  testWidgets('custom answer image wins without any catalog lookup', (tester) async {
    final fixture = _RealFixtures();
    final env = TestEnv();
    final repo = FlashcardsRepository(env.db, env.clock);
    final data = <int>[
      ...base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aI8EAAAAASUVORK5CYII=',
      ),
    ];
    late final String deck;
    await tester.runAsync(() async {
      deck = await repo.createDeck('Custom image', color: 1);
      final card = await repo.addCard(
        deck,
        'Vorderseite',
        'Answer',
        extras: const CardExtras({}, _word),
      );
      await repo.addMedia(card, side: 'back', kind: 'image', bytes: data, mime: 'image/png');
    });
    await pumpScreen(
      tester,
      ReviewScreen(deckId: deck),
      env: env,
      overrides: [curatedWordMediaProvider.overrideWithValue(CuratedWordMedia(fixture.client))],
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('flipCard')));
    await settle(tester);
    final answer = tester.widget<Image>(find.byKey(const Key('answerImage')));
    expect((answer.image as MemoryImage).bytes, data);
    expect(find.byKey(const Key('zoomAnswerImage')), findsNothing);
    expect(fixture.paths, isEmpty);
    await closeEnv(tester, env);
  });
}
