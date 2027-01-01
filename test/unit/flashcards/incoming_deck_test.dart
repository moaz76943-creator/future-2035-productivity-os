import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/platform/incoming_file.dart';
import 'package:future_os/core/providers/core_providers.dart';
import 'package:future_os/features/flashcards/application/flashcards_providers.dart';
import 'package:future_os/features/flashcards/application/incoming_deck.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';

import '../../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('disposing before the first frame leaves the launch file pending', (tester) async {
    final file = MemoryIncomingFile()..launch = 'pending';
    addTearDown(file.dispose);
    final container = ProviderContainer(
      overrides: [incomingFilePlatformProvider.overrideWithValue(file)],
    );
    container.read(incomingDeckProvider);
    container.dispose();
    await tester.pump();
    expect(file.launch, 'pending');
  });

  test('the provider closes its file stream on disposal', () async {
    final container = ProviderContainer();
    final done = container.read(incomingFilePlatformProvider).opened.drain<void>();
    container.dispose();
    await done;
  });

  test('a deck file sent to the app becomes a new deck; other text is ignored', () async {
    final env = TestEnv();
    addTearDown(env.dispose);
    final platform = MemoryIncomingFile();
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(env.db),
        clockProvider.overrideWithValue(env.clock),
        incomingFilePlatformProvider.overrideWithValue(platform),
      ],
    );
    addTearDown(c.dispose);
    final repo = c.read(flashcardsRepositoryProvider);
    final source = await repo.createDeck('Shared', color: 0xFF6C4CFF);
    await repo.addCard(source, 'hola', 'hello');
    await repo.addCard(source, 'adiós', 'bye');
    final json = await repo.exportDeck(source);

    c.read(incomingDeckProvider);
    platform.receive('not a deck at all');
    platform.receive(json);
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    final decks = await repo.watchDecks().first;
    expect(decks, hasLength(2), reason: 'the junk text created nothing');
    final copy = decks.firstWhere((d) => d.id != source);
    expect(copy.name, 'Shared');
    expect(await repo.practiceCards(copy.id), hasLength(2));
  });

  test('a deck whose import fails after creation leaves no orphan deck', () async {
    final env = TestEnv();
    addTearDown(env.dispose);
    final platform = MemoryIncomingFile();
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(env.db),
        clockProvider.overrideWithValue(env.clock),
        incomingFilePlatformProvider.overrideWithValue(platform),
      ],
    );
    addTearDown(c.dispose);
    final repo = c.read(flashcardsRepositoryProvider);
    c.read(incomingDeckProvider);
    // Parses as a deck, so the deck is created, then importCards refuses
    // the oversized source: the created deck must be rolled back.
    platform.receive(
      '{"format":"future-os-deck","name":"Big","description":"${'x' * 8400000}","cards":[]}',
    );
    for (var i = 0; i < 50; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(await repo.watchDecks().first, isEmpty);
  });
}
