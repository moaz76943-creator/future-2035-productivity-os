import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/text/apostrophe_fold.dart';
import 'package:future_os/core/text/text_normalizer.dart';
import 'package:future_os/features/languages/domain/lesson_check.dart';

/// The apostrophe's encoding is not the answer, and the apostrophe is.
///
/// Every pair here was measured in shipped content on 2026-12-19, because
/// an invented example would prove only that the function does what its
/// author imagined. The refusals matter as much as the acceptances: a fold
/// that dropped the mark would pass every acceptance test in this file and
/// quietly accept `qol` for `qoʻl`.
void main() {
  group('one word, several encodings in the content itself', () {
    test('Ukrainian writes п\'ять three ways, one of them the card\'s mark', () {
      expect(normalizeAnswer("п'ять", lang: 'uk'), normalizeAnswer('п’ять', lang: 'uk'));
      expect(normalizeAnswer('пʼять', lang: 'uk'), normalizeAnswer('п’ять', lang: 'uk'));
      expect(normalizeAnswer("люб'язний", lang: 'uk'), normalizeAnswer('люб’язний', lang: 'uk'));
      expect(normalizeAnswer('здоровʼя', lang: 'uk'), normalizeAnswer("здоров'я", lang: 'uk'));
    });

    test('the other measured families fold the same way', () {
      expect(normalizeAnswer("сям'я", lang: 'be'), normalizeAnswer('сям’я', lang: 'be'));
      expect(normalizeAnswer("'рбет", lang: 'mk'), normalizeAnswer('’рбет', lang: 'mk'));
      expect(
        normalizeAnswer("s'il vous plaît", lang: 'fr'),
        normalizeAnswer('s’il vous plaît', lang: 'fr'),
      );
      expect(
        normalizeAnswer("l'habitació", lang: 'ca'),
        normalizeAnswer('l’habitació', lang: 'ca'),
      );
      expect(normalizeAnswer("d'accordo", lang: 'it'), normalizeAnswer('d’accordo', lang: 'it'));
      expect(normalizeAnswer("liu'utte", lang: 'fi'), normalizeAnswer('liu’utte', lang: 'fi'));
      expect(normalizeAnswer("'ਤੇ", lang: 'pa'), normalizeAnswer('’ਤੇ', lang: 'pa'));
      expect(normalizeAnswer("'n", lang: 'af'), normalizeAnswer('’n', lang: 'af'));
      expect(normalizeAnswer("απ' το", lang: 'el'), normalizeAnswer('απ’ το', lang: 'el'));
    });

    test('a keyboard may also produce a grave, an acute or a left quote', () {
      for (final typed in ["l`école", 'l´école', 'l‘école', 'lʼécole']) {
        expect(normalizeAnswer(typed, lang: 'fr'), normalizeAnswer("l'école", lang: 'fr'));
      }
    });
  });

  group('Uzbek keeps its two marks apart', () {
    test('any keyboard reaches oʻ and gʻ', () {
      for (final typed in ["qo'l", 'qo`l', 'qo’l', 'qoʼl']) {
        expect(normalizeAnswer(typed, lang: 'uz'), normalizeAnswer('qoʻl', lang: 'uz'));
      }
      expect(normalizeAnswer("bog'", lang: 'uz'), normalizeAnswer('bogʻ', lang: 'uz'));
      expect(
        normalizeAnswer("O'zbekiston", lang: 'uz'),
        normalizeAnswer('Oʻzbekiston', lang: 'uz'),
      );
    });

    test('the tutuq is the other mark, not the same one', () {
      expect(foldApostrophes("mash'al", lang: 'uz'), 'mashʼal');
      expect(foldApostrophes("qo'l", lang: 'uz'), 'qoʻl');
      expect(foldApostrophes('qoʻl', lang: 'uz'), isNot(foldApostrophes('qol', lang: 'uz')));
    });
  });

  group('what must stay wrong', () {
    test('dropping a letter is a different word', () {
      final pairs = <String, List<String>>{
        'uz': ['qoʻl', 'qol'],
        'sw': ["ng'ombe", 'ngombe'],
        'mk': ["'рж", 'рж'],
        'af': ["'n", 'n'],
        'pa': ["'ਤੇ", 'ਤੇ'],
        'uk': ["п'ять", 'пять'],
        'be': ["сям'я", 'сямя'],
        'sq': ["t'i", 'ti'],
        'fr': ["l'aide", 'laide'],
        'en': ["it's", 'its'],
        'tr': ["Ankara'da", 'Ankarada'],
        'it': ["po'", 'po'],
        'el': ["απ'", 'απ'],
      };
      pairs.forEach((lang, pair) {
        expect(
          normalizeAnswer(pair[0], lang: lang),
          isNot(normalizeAnswer(pair[1], lang: lang)),
          reason: lang,
        );
      });
    });

    test('moving the mark is not re-encoding it', () {
      expect(normalizeAnswer("п'ять", lang: 'uk'), isNot(normalizeAnswer("пя'ть", lang: 'uk')));
      expect(normalizeAnswer("l'école", lang: 'fr'), isNot(normalizeAnswer("lé'cole", lang: 'fr')));
    });

    test('lookalikes that are not apostrophes stay put', () {
      // Prime is minutes, ء is a letter, ՛ is Armenian emphasis and the
      // caron letters are not a letter plus an apostrophe.
      expect(foldApostrophes('5′30″', lang: 'en'), '5′30″');
      expect(foldApostrophes('ماء', lang: 'ar'), 'ماء');
      expect(foldApostrophes('մի՛', lang: 'hy'), 'մի՛');
      expect(foldApostrophes('ďakujem', lang: 'sk'), 'ďakujem');
      expect(
        normalizeAnswer('ďakujem', lang: 'sk'),
        isNot(normalizeAnswer("d'akujem", lang: 'sk')),
      );
      // Armenian ՚ folds in Armenian only.
      expect(foldApostrophes('՚', lang: 'hy'), "'");
      expect(foldApostrophes('՚', lang: 'uk'), '՚');
    });

    test('diacritics and punctuation are still the spelling', () {
      expect(normalizeAnswer('قبلتُ'), isNot(normalizeAnswer('قبلت')));
      expect(
        normalizeAnswer("l'école.", lang: 'fr'),
        isNot(normalizeAnswer("l'école", lang: 'fr')),
      );
    });
  });

  group('search and distinctness', () {
    test('a query typed with one encoding finds the other', () {
      expect(TextNormalizer.normalize('люб’язний'), TextNormalizer.normalize("люб'язний"));
      expect(TextNormalizer.normalize('qoʻl'), TextNormalizer.normalize("qo'l"));
      expect(TextNormalizer.normalize('mashʼal'), TextNormalizer.normalize("mash'al"));
    });

    test('content codes and tags both name the language', () {
      expect(foldApostrophes("qo'l", lang: 'uz'), foldApostrophes("qo'l", lang: 'uz-Latn'));
      expect(foldApostrophes("s'il", lang: 'fr_CA'), foldApostrophes('s’il', lang: 'fr-CA'));
    });

    test('two encodings of one word are never two options', () {
      LessonPair pair(String id, String answer) => LessonPair(
        itemId: id,
        prompt: 'prompt $id',
        answer: answer,
        promptTag: 'ar',
        answerTag: 'uk',
      );
      final target = pair('a', "п'ять");
      final choice = lessonChoice(target, [
        target,
        pair('b', 'п’ять'),
        pair('c', 'пʼять'),
        pair('d', 'шість'),
        pair('e', 'сім'),
        pair('f', 'вісім'),
      ]);
      expect(choice, isNotNull);
      expect(choice!.options, contains("п'ять"));
      expect(choice.options, isNot(contains('п’ять')));
      expect(choice.options, isNot(contains('пʼять')));
    });

    test('text without a mark comes back untouched', () {
      const s = 'Eigentlich ist das Wasser kalt.';
      expect(identical(foldApostrophes(s, lang: 'de'), s), isTrue);
    });
  });
}
