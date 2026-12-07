import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/word_packs.dart';
import 'package:future_os/features/flashcards/domain/starter_decks.dart';

WordPack _pack(Map<String, String> items, {Map<String, String> ar = const {}}) =>
    WordPack(names: const {}, items: items, fallbackMeanings: ar);

String? _meaning(
  String key, {
  required WordPack learn,
  WordPack? mine,
  WordPack? en,
  bool arabicApp = false,
}) {
  final m = mine ?? _pack(const {});
  final e = en ?? _pack(const {});
  return packMeaning(
    key,
    learn: learn,
    mine: m,
    en: e,
    arabicApp: arabicApp,
    mineByArabic: m.byArabic(),
    enByArabic: e.byArabic(),
  );
}

void main() {
  // A list-pack word: its own id, only an Arabic meaning.
  final learn = _pack(
    {'home.list.d1': 'der Topf', 'home.kitchen.cup': 'die Tasse'},
    ar: {'home.list.d1': 'قدر', 'home.kitchen.cup': 'كوب'},
  );

  group('packMeaning', () {
    test('the same concept key in the app language wins', () {
      final mine = _pack({'home.kitchen.cup': 'cup'});
      expect(_meaning('home.kitchen.cup', learn: learn, mine: mine), 'cup');
    });

    test('a different id is bridged through the shared Arabic meaning', () {
      final mine = _pack({'home.kitchen.pot': 'pot'}, ar: {'home.kitchen.pot': 'قدر'});
      expect(_meaning('home.list.d1', learn: learn, mine: mine), 'pot');
    });

    test('an Arabic app shows the Arabic meaning', () {
      expect(_meaning('home.list.d1', learn: learn, arabicApp: true), 'قدر');
    });

    test('English fills in, by key and through Arabic, when the app language lacks it', () {
      final en = _pack(
        {'home.kitchen.cup': 'cup', 'home.kitchen.pot': 'pot'},
        ar: {'home.kitchen.pot': 'قدر'},
      );
      expect(_meaning('home.kitchen.cup', learn: learn, en: en), 'cup');
      expect(_meaning('home.list.d1', learn: learn, en: en), 'pot');
    });

    test('Arabic is never the last resort for another app language: the word is left out', () {
      expect(_meaning('home.list.d1', learn: learn), isNull);
      expect(_meaning('home.kitchen.cup', learn: learn), isNull);
    });

    test('a word with no meaning at all is left out', () {
      expect(_meaning('home.list.zzz', learn: learn, arabicApp: true), isNull);
    });
  });

  group('starter decks', () {
    test('the Arabic-only everyday words are offered to an Arabic app only', () {
      expect(starterDecks(arabic: true).map((d) => d.id), ['words', 'capitals', 'elements']);
      expect(starterDecks(arabic: false).map((d) => d.id), ['capitals', 'elements']);
    });
  });
}
