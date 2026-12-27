import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/import_duplicates.dart';

/// An import may not delete a card because its search key matched.
///
/// The search key strips punctuation and accents because searching wants
/// that. Identity does not, and every case below that ends in `similar` used
/// to end with the card gone and nobody told which one.
void main() {
  ImportDuplicateIndex deck(
    List<(String, String)> cards, {
    String? frontLang,
    String? backLang,
    bool frontOnly = false,
  }) => ImportDuplicateIndex(
    [for (final c in cards) (front: c.$1, back: c.$2)],
    frontLang: frontLang,
    backLang: backLang,
    frontOnly: frontOnly,
  );

  group('what an import keeps', () {
    test('the Uzbek pair that named the defect both arrive', () {
      final i = deck([], frontLang: 'uz', backLang: 'ar');
      expect(i.take('qoʻl', 'يد'), ImportMatch.fresh);
      expect(i.take('qol', 'ابقَ'), ImportMatch.similar);
      // In the other order too, and in a deck that never named its language:
      // the mark's presence is not something the language has to supply.
      final j = deck([]);
      expect(j.take('qol', 'ابقَ'), ImportMatch.fresh);
      expect(j.take('qoʻl', 'يد'), ImportMatch.similar);
    });

    test('a mark, an accent and a capital are all part of the word', () {
      final i = deck([
        ("п'ять", 'خمسة'),
        ('thé', 'شاي'),
        ('essen', 'يأكل'),
        ("l'école", 'المدرسة'),
        ('مدرسة', 'school'),
        ('hello', 'مرحبا'),
      ]);
      expect(i.take('пять', '؟'), ImportMatch.similar);
      expect(i.take('the', 'الـ'), ImportMatch.similar);
      // German capitalises its nouns, so this is food, not eating.
      expect(i.take('Essen', 'طعام'), ImportMatch.similar);
      expect(i.take('lécole', '؟'), ImportMatch.similar);
      expect(i.take('مدرسه', 'school'), ImportMatch.similar);
      expect(i.take('hello!', 'مرحبا'), ImportMatch.similar);
      expect(i.take('goodbye', 'وداعا'), ImportMatch.fresh);
    });

    test('a second sense of one front is a card, not a duplicate', () {
      final i = deck([('bank', 'مصرف')]);
      expect(i.take('bank', 'ضفة النهر'), ImportMatch.similar);
      expect(i.take('bank', 'مصرف'), ImportMatch.duplicate);
    });

    test('punctuation-only fronts do not resemble each other', () {
      // All of them key to nothing, which used to make the first one in a
      // deck swallow every later one.
      final i = deck([('?!', 'تعجب')]);
      expect(i.take('...', 'حذف'), ImportMatch.fresh);
      expect(i.take('—', 'شرطة'), ImportMatch.fresh);
      expect(i.take('?!', 'تعجب'), ImportMatch.duplicate);
    });
  });

  group('what an import still recognises', () {
    test('the same file again adds nothing, smart quotes and all', () {
      final cards = [('qoʻl', 'يد'), ('qol', 'ابقَ'), ("l'école", 'المدرسة'), ('Essen', 'طعام')];
      final i = deck(cards, frontLang: 'uz');
      for (final c in cards) {
        expect(i.take(c.$1, c.$2), ImportMatch.duplicate, reason: c.$1);
      }
      // A round trip through a word processor changes every apostrophe's
      // encoding and nothing a reader can see.
      expect(i.take('qo’l', 'يد'), ImportMatch.duplicate);
      expect(i.take('l’école', 'المدرسة'), ImportMatch.duplicate);
      expect(i.take("qo'l", 'يد'), ImportMatch.duplicate);
    });

    test('spacing is not identity, on either side', () {
      final i = deck([('good morning', 'صباح الخير')]);
      expect(i.take('  good   morning ', 'صباح   الخير'), ImportMatch.duplicate);
    });

    test('a file that repeats itself is judged against its own rows', () {
      final i = deck([]);
      expect(i.take('thé', 'شاي'), ImportMatch.fresh);
      expect(i.take('thé', 'شاي'), ImportMatch.duplicate);
      expect(i.take('the', 'الـ'), ImportMatch.similar);
      // And the similar card it kept is recognised the second time round,
      // so keeping it does not cost idempotence.
      expect(i.take('the', 'الـ'), ImportMatch.duplicate);
    });

    test('the boundary between the sides is part of the identity', () {
      final i = deck([('a b', 'c')]);
      expect(i.take('a', 'b c'), isNot(ImportMatch.duplicate));
    });

    test('the deck language decides which marks are apostrophes', () {
      // The Armenian mark folds in Armenian and nowhere else, exactly as
      // the lesson checker has it.
      expect(cardSideKey('մ՚', lang: 'hy'), cardSideKey("մ'", lang: 'hy'));
      expect(cardSideKey('մ՚', lang: 'uk'), isNot(cardSideKey("մ'", lang: 'uk')));
      // Uzbek's two marks stay two, by position, under their own language.
      expect(cardSideKey("qo'l", lang: 'uz'), 'qoʻl');
      expect(cardSideKey("ma'no", lang: 'uz'), 'maʼno');
    });
  });

  group('a word pack topping its deck up', () {
    test('one card per word, and both Uzbek words are words', () {
      final i = deck([('qoʻl', 'يد')], frontLang: 'uz', frontOnly: true);
      // The pack grew and its gloss changed; the deck still has the word.
      expect(i.take('qoʻl', 'يد الإنسان'), ImportMatch.duplicate);
      expect(i.take('qo’l', 'يد'), ImportMatch.duplicate);
      expect(i.take('qol', 'ابقَ'), ImportMatch.similar);
      expect(i.take('qol', 'امكث'), ImportMatch.duplicate);
    });
  });
}
