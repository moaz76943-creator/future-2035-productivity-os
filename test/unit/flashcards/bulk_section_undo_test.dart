import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/sections/section_assign.dart';

import '../../helpers.dart';

void main() {
  late TestEnv env;
  late FlashcardsRepository repo;

  setUp(() {
    env = TestEnv();
    repo = FlashcardsRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  test('bulk section move undoes to each card\'s exact prior section', () async {
    final deck = await repo.createDeck('D', color: 1);
    final a = await repo.addCard(deck, 'a', '1', tags: 'A1 mine sec_kitchen');
    final b = await repo.addCard(deck, 'b', '2', tags: 'sec_travel A1');
    final c = await repo.addCard(deck, 'c', '3', tags: 'mine');
    final ids = [a, b, c];

    // The snapshot the deck screen takes before the move.
    final prior = <String, String?>{
      for (final id in ids) id: sectionTagOf((await repo.getCard(id))!.tags),
    };
    expect(prior, {a: 'kitchen', b: 'travel', c: null});

    await repo.setSection(ids, 'verbs');
    for (final id in ids) {
      expect(sectionTagOf((await repo.getCard(id))!.tags), 'verbs');
    }

    // Undo, grouped by prior section exactly as the snack bar does.
    final bySection = <String?, List<String>>{};
    prior.forEach((id, section) => bySection.putIfAbsent(section, () => []).add(id));
    for (final entry in bySection.entries) {
      await repo.setSection(entry.value, entry.key);
    }

    expect((await repo.getCard(a))!.tags, 'A1 mine sec_kitchen');
    expect((await repo.getCard(b))!.tags, 'A1 sec_travel');
    expect((await repo.getCard(c))!.tags, 'mine');
  });

  test('setSection with null removes only the section tag; unknown ids are a no-op', () async {
    final deck = await repo.createDeck('D', color: 1);
    final a = await repo.addCard(deck, 'a', '1', tags: 'A1 sec_kitchen');
    await repo.setSection([a, 'missing-id'], null);
    expect((await repo.getCard(a))!.tags, 'A1');
  });
}
