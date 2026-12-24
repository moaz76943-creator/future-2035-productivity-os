import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/data/word_packs.dart';
import 'package:future_os/features/languages/domain/language_codes.dart';
import 'package:future_os/features/flashcards/presentation/widgets/word_packs_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

class _Packs implements WordPackSource {
  int calls = 0;
  @override
  Future<WordPack> load(String code) async {
    calls++;
    final words = {
      'en': ['sofa', 'lamp', 'table', 'chair', 'rug'],
      'de': ['das Sofa', 'die Lampe', 'der Tisch', 'der Stuhl', 'der Teppich'],
    }[code];
    if (words == null) return const WordPack(names: {}, items: {});
    const ids = ['sofa', 'lamp', 'table', 'chair', 'rug'];
    return WordPack(
      names: {'home': code == 'en' ? 'Home' : 'Zuhause', 'home.living': 'Living room'},
      items: {for (var i = 0; i < 5; i++) 'home.living.${ids[i]}': words[i]},
      emoji: code == 'en' ? {'home': '🏠', 'home.living.sofa': '🛋️'} : const {},
    );
  }
}

/// German list pack: [withMeaning] words match the English pack's ids; the other [arabicOnly]
/// words have their own ids and only an Arabic meaning.
class _MixedPacks implements WordPackSource {
  _MixedPacks({required this.withMeaning, required this.arabicOnly});
  final int withMeaning;
  final int arabicOnly;

  @override
  Future<WordPack> load(String code) async {
    if (code == 'en') {
      return WordPack(
        names: const {},
        items: {for (var i = 0; i < withMeaning; i++) 'home.living.w$i': 'word $i'},
      );
    }
    if (code != 'de') return const WordPack(names: {}, items: {});
    return WordPack(
      names: const {},
      items: {
        for (var i = 0; i < withMeaning; i++) 'home.living.w$i': 'Wort $i',
        for (var i = 0; i < arabicOnly; i++) 'home.living.d$i': 'Topf $i',
      },
      fallbackMeanings: {for (var i = 0; i < arabicOnly; i++) 'home.living.d$i': 'قدر $i'},
      branchOrder: const ['home.living'],
    );
  }
}

/// Words plus (optionally) phrases, like a real pack: English carries the phrase texts too.
class _WithPhrases implements WordPackSource {
  _WithPhrases({required this.phrases});
  final bool phrases;

  @override
  Future<WordPack> load(String code) async {
    final en = code == 'en';
    if (!en && code != 'de') return const WordPack(names: {}, items: {});
    const ids = ['sofa', 'lamp', 'table', 'chair', 'rug'];
    const pids = ['see_you_soon', 'see_you_later', 'good_night', 'take_care', 'have_a_nice_day'];
    final words = en
        ? ['sofa', 'lamp', 'table', 'chair', 'rug']
        : ['das Sofa', 'die Lampe', 'der Tisch', 'der Stuhl', 'der Teppich'];
    final says = en
        ? ['See you soon', 'See you later', 'Good night', 'Take care', 'Have a nice day']
        : ['Bis bald', 'Bis später', 'Gute Nacht', 'Pass auf dich auf', 'Schönen Tag noch'];
    return WordPack(
      names: {'home': en ? 'Home' : 'Zuhause', 'home.living': 'Living room'},
      items: {
        for (var i = 0; i < 5; i++) 'home.living.${ids[i]}': words[i],
        if (phrases)
          for (var i = 0; i < 5; i++) 'phrases.hello_bye.${pids[i]}': says[i],
      },
      branchOrder: ['home.living', if (phrases) 'phrases.hello_bye'],
    );
  }
}

void main() {
  test('pack file parses; bad values are ignored; codes map from tags', () {
    final p = WordPack.parse('{"names":{"a":"A","a.b":"B"},"items":{"a.b.x":"x","a.b.y":3}}');
    expect(p.tree(), {
      'a': ['a.b'],
    });
    expect(p.branch('a.b'), {'a.b.x': 'x'});
    expect(WordPack.parse('[]').items, isEmpty);
    // Only the old topic packs fold a variety to its base, and by name.
    expect(legacyPackCode('pt-BR'), 'pt');
    expect(legacyPackCode('zh-TW'), 'zh_Hant');
    expect(contentCodeForTag('en-GB'), 'en_GB');
  });

  test('converted packs: concept keys, Arabic fallback and topics without names', () {
    final p = WordPack.parse(
      '{"lang":"de","items":{"home.kitchen.cup":"die Tasse","home.kitchen.de_9":"der Topf"},'
      '"ar":{"home.kitchen.cup":"كوب","home.kitchen.de_9":"قدر"}}',
    );
    expect(p.tree(), {
      'home': ['home.kitchen'],
    });
    expect(p.fallbackMeanings['home.kitchen.de_9'], 'قدر');
    expect(p.levels['home.kitchen.cup'], 'A1');
  });

  testWidgets('choose a language, download the language as one deck', (tester) async {
    final env = TestEnv();
    final packs = _Packs();
    await pumpScreen(
      tester,
      const Scaffold(body: WordPacksSheet()),
      env: env,
      overrides: [wordPackSourceProvider.overrideWithValue(packs)],
    );
    await settle(tester);
    // 81 varieties: German is below the fold now, so search for it the way
    // a person would instead of assuming the whole list is on screen.
    await tester.enterText(find.byKey(const Key('wordPacksLanguage')), 'Deutsch');
    await settle(tester);
    await tester.tap(find.text('Deutsch').last);
    await settle(tester);
    expect(find.byKey(const Key('wordTopic_home')), findsOneWidget);
    await tester.tap(find.byKey(const Key('wordPacksAddAll')));
    await settle(tester);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    final decks = await tester.runAsync(
      () => FlashcardsRepository(env.db, env.clock).watchDecks().first,
    );
    // The whole language becomes one deck; each card keeps its topic as a tag.
    expect(decks!.single.name, 'Deutsch');
    final cards = await tester.runAsync(
      () => FlashcardsRepository(env.db, env.clock).practiceCards(decks.single.id),
    );
    expect(cards!.length, 5);
    expect(cards.every((c) => c.tags == 'Home'), isTrue);
    await closeEnv(tester, env);
  });

  Future<void> pickGerman(WidgetTester tester, TestEnv env, WordPackSource packs) async {
    await pumpScreen(
      tester,
      const Scaffold(body: WordPacksSheet()),
      env: env,
      overrides: [wordPackSourceProvider.overrideWithValue(packs)],
    );
    await settle(tester);
    // 81 varieties: German is below the fold now, so search for it the way
    // a person would instead of assuming the whole list is on screen.
    await tester.enterText(find.byKey(const Key('wordPacksLanguage')), 'Deutsch');
    await settle(tester);
    await tester.tap(find.text('Deutsch').last);
    await settle(tester);
  }

  testWidgets('words with only an Arabic meaning are not offered to a non-Arabic app', (
    tester,
  ) async {
    final env = TestEnv();
    await pickGerman(tester, env, _MixedPacks(withMeaning: 0, arabicOnly: 8));
    // Nothing in the app language: a clear message, no add button, no Arabic cards.
    expect(find.text('Words for this language are still being prepared.'), findsOneWidget);
    expect(find.byKey(const Key('wordPacksAddAll')), findsNothing);
    await closeEnv(tester, env);
  });

  testWidgets('only words with a meaning in the app language are added', (tester) async {
    final env = TestEnv();
    await pickGerman(tester, env, _MixedPacks(withMeaning: 6, arabicOnly: 9));
    await tester.tap(find.byKey(const Key('wordPacksAddAll')));
    await settle(tester);
    final repo = FlashcardsRepository(env.db, env.clock);
    final decks = await tester.runAsync(() => repo.watchDecks().first);
    final cards = await tester.runAsync(() => repo.practiceCards(decks!.single.id));
    expect(cards!.length, 6);
    expect(cards.every((c) => c.back.startsWith('word ')), isTrue);
    expect(cards.any((c) => RegExp('[\\u0600-\\u06FF]').hasMatch(c.back)), isFalse);
    await closeEnv(tester, env);
  });

  testWidgets('the meaning (back) language can be chosen, not only the app language', (
    tester,
  ) async {
    final env = TestEnv();
    await pumpScreen(
      tester,
      const Scaffold(body: WordPacksSheet()),
      env: env,
      overrides: [wordPackSourceProvider.overrideWithValue(_Packs())],
    );
    await settle(tester);
    // The app is English: its meaning language is English (shown once, on the pair bar) and
    // English is not offered as a language to learn.
    expect(find.byKey(const Key('pairMine')), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pairMine')));
    await settle(tester);
    // While choosing, the current meaning language stays in the list, ticked.
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    await tester.enterText(find.byKey(const Key('wordPacksLanguage')), 'Deutsch');
    await settle(tester);
    await tester.tap(find.text('Deutsch').last);
    await settle(tester);
    // Now German is the meaning language and English can be learned.
    await tester.enterText(find.byKey(const Key('wordPacksLanguage')), 'English');
    await settle(tester);
    await tester.tap(find.text('English').last);
    await settle(tester);
    await tester.tap(find.byKey(const Key('wordPacksAddAll')));
    await settle(tester);
    final repo = FlashcardsRepository(env.db, env.clock);
    final decks = await tester.runAsync(() => repo.watchDecks().first);
    final cards = await tester.runAsync(() => repo.practiceCards(decks!.single.id));
    expect(cards!.map((c) => c.front), containsAll(['sofa', 'lamp']));
    expect(cards.any((c) => c.back.contains('das Sofa')), isTrue);
    expect(cards.any((c) => c.back.contains('sofa')), isFalse);
    await closeEnv(tester, env);
  });

  testWidgets('every variety is offered, not one per base language', (tester) async {
    // Step 0's acceptance: the picker used to deduplicate by base code, so
    // British English could be registered and still appear nowhere.
    final env = TestEnv();
    await pumpScreen(
      tester,
      const Scaffold(body: WordPacksSheet(back: 'de')),
      env: env,
      overrides: [wordPackSourceProvider.overrideWithValue(_Packs())],
    );
    await settle(tester);
    await tester.enterText(find.byKey(const Key('wordPacksLanguage')), 'English');
    await settle(tester);
    for (final tag in ['en', 'en-GB', 'en-US', 'en-AU']) {
      expect(find.byKey(Key('wordLang_$tag')), findsOneWidget, reason: tag);
    }
    await closeEnv(tester, env);
  });

  testWidgets('the pair bar swaps the learned and the meaning language in one tap', (tester) async {
    final env = TestEnv();
    await pumpScreen(
      tester,
      const Scaffold(
        body: WordPacksSheet(learn: 'de', back: 'en'),
      ),
      env: env,
      overrides: [wordPackSourceProvider.overrideWithValue(_Packs())],
    );
    await settle(tester);
    // Opened on the given pair: German is learned, English is the meaning language.
    expect(
      find.descendant(of: find.byKey(const Key('pairLearn')), matching: find.text('Deutsch')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(const Key('pairMine')), matching: find.text('English')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('pairSwap')));
    await settle(tester);
    expect(
      find.descendant(of: find.byKey(const Key('pairLearn')), matching: find.text('English')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(const Key('pairMine')), matching: find.text('Deutsch')),
      findsOneWidget,
    );
    await closeEnv(tester, env);
  });

  testWidgets('phrases come in the same download, and a second download tops up the same deck', (
    tester,
  ) async {
    final env = TestEnv();
    await pumpScreen(
      tester,
      const Scaffold(body: WordPacksSheet()),
      env: env,
      overrides: [wordPackSourceProvider.overrideWithValue(_WithPhrases(phrases: false))],
    );
    await settle(tester);
    // 81 varieties: German is below the fold now, so search for it the way
    // a person would instead of assuming the whole list is on screen.
    await tester.enterText(find.byKey(const Key('wordPacksLanguage')), 'Deutsch');
    await settle(tester);
    await tester.tap(find.text('Deutsch').last);
    await settle(tester);
    await tester.tap(find.byKey(const Key('wordPacksAddAll')));
    await settle(tester);
    var repo = FlashcardsRepository(env.db, env.clock);
    var decks = await tester.runAsync(() => repo.watchDecks().first);
    expect(decks!.length, 1);
    expect((await tester.runAsync(() => repo.practiceCards(decks!.single.id)))!.length, 5);

    // The pack now also carries phrases: downloading again adds them to the SAME deck.
    await tester.pumpWidget(const SizedBox());
    await pumpScreen(
      tester,
      const Scaffold(body: WordPacksSheet()),
      env: env,
      overrides: [wordPackSourceProvider.overrideWithValue(_WithPhrases(phrases: true))],
    );
    await settle(tester);
    // 81 varieties: German is below the fold now, so search for it the way
    // a person would instead of assuming the whole list is on screen.
    await tester.enterText(find.byKey(const Key('wordPacksLanguage')), 'Deutsch');
    await settle(tester);
    await tester.tap(find.text('Deutsch').last);
    await settle(tester);
    await tester.tap(find.byKey(const Key('wordPacksAddAll')));
    await settle(tester);
    repo = FlashcardsRepository(env.db, env.clock);
    decks = await tester.runAsync(() => repo.watchDecks().first);
    expect(decks!.length, 1);
    final cards = await tester.runAsync(() => repo.practiceCards(decks!.single.id));
    expect(cards!.length, 10);
    expect(cards.map((c) => c.front), contains('Bis bald'));
    expect(cards.firstWhere((c) => c.front == 'Bis bald').back, 'See you soon');
    await closeEnv(tester, env);
  });
}
