import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';

import '../../helpers.dart';

void main() {
  late TestEnv env;
  late FlashcardsRepository repo;

  setUp(() {
    env = TestEnv();
    repo = FlashcardsRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  test('bulk tag undo removes only from cards that did not already carry it', () async {
    final deck = await repo.createDeck('D', color: 1);
    final a = await repo.addCard(deck, 'a', '1', tags: 'one verbs');
    final b = await repo.addCard(deck, 'b', '2', tags: 'two');
    final c = await repo.addCard(deck, 'c', '3');
    final ids = [a, b, c];

    // The snapshot the deck screen takes before adding the tag.
    final normalized = repo.normalizeTag(' verbs ');
    final already = <String>{};
    for (final id in ids) {
      final tags = (await repo.getCard(id))!.tags.split(RegExp(r'[,\s]+'));
      if (tags.contains(normalized)) already.add(id);
    }
    expect(already, {a});

    await repo.addTag(ids, ' verbs ');
    expect((await repo.getCard(a))!.tags, 'one verbs');
    expect((await repo.getCard(b))!.tags, 'two verbs');
    expect((await repo.getCard(c))!.tags, 'verbs');

    // Undo, exactly as the snack bar does.
    await repo.removeTag(ids.where((id) => !already.contains(id)), ' verbs ');
    expect((await repo.getCard(a))!.tags, 'one verbs');
    expect((await repo.getCard(b))!.tags, 'two');
    expect((await repo.getCard(c))!.tags, '');
  });

  test('removeTag uses the same normalisation as addTag; missing tag/id is a no-op', () async {
    final deck = await repo.createDeck('D', color: 1);
    final a = await repo.addCard(deck, 'a', '1', tags: 'one');
    await repo.addTag([a], 'My Tag');
    expect((await repo.getCard(a))!.tags, 'one My-Tag');
    await repo.removeTag([a, 'missing-id'], 'my tag');
    expect((await repo.getCard(a))!.tags, 'one My-Tag');
    await repo.removeTag([a], 'My  Tag');
    expect((await repo.getCard(a))!.tags, 'one');
    await repo.removeTag([a], 'never-there');
    expect((await repo.getCard(a))!.tags, 'one');
  });
}
