import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/text/text_normalizer.dart';

void main() {
  group('TextNormalizer.normalize', () {
    test('empty string returns empty', () {
      expect(TextNormalizer.normalize(''), '');
    });

    test('lowercases Latin and strips common diacritics', () {
      expect(TextNormalizer.normalize('École'), 'ecole');
      expect(TextNormalizer.normalize('ÇA VA'), 'ca va');
      expect(TextNormalizer.normalize('São Paulo'), 'sao paulo');
      expect(TextNormalizer.normalize('Straße'), 'strasse');
      expect(TextNormalizer.normalize('Cœur'), 'coeur');
      expect(TextNormalizer.normalize('Æble'), 'aeble');
    });

    test('Cyrillic yo maps to ye', () {
      expect(TextNormalizer.normalize('Ёлка'), 'елка');
    });

    test('Arabic alef variants unify to plain alef', () {
      expect(TextNormalizer.normalize('\u0623\u0625\u0622\u0671'), '\u0627\u0627\u0627\u0627');
    });

    test('Arabic ta marbuta and alef maqsura unify', () {
      expect(TextNormalizer.normalize('\u0629'), '\u0647');
      expect(TextNormalizer.normalize('\u0649'), '\u064a');
    });

    test('Arabic hamza on waw and ya unify', () {
      expect(TextNormalizer.normalize('\u0624'), '\u0648');
      expect(TextNormalizer.normalize('\u0626'), '\u064a');
    });

    test('Arabic harakat and tatweel are removed', () {
      expect(
        TextNormalizer.normalize('\u0645\u0640\u062f\u0631\u064e\u0633\u064b'),
        '\u0645\u062f\u0631\u0633',
      );
    });

    test('Arabic ta marbuta matches he after normalization', () {
      expect(
        TextNormalizer.normalize('\u0645\u062f\u0631\u0633\u0629'),
        TextNormalizer.normalize('\u0645\u062f\u0631\u0633\u0647'),
      );
    });

    test('Devanagari nukta is removed', () {
      expect(TextNormalizer.normalize('\u0915\u093C'), '\u0915');
    });

    test('Arabic-Indic digits become Western digits', () {
      expect(TextNormalizer.normalize('\u0660\u0661\u0662'), '012');
    });

    test('Eastern Arabic-Indic digits become Western digits', () {
      expect(TextNormalizer.normalize('\u06F0\u06F1\u06F2'), '012');
    });

    test('Devanagari digits become Western digits', () {
      expect(TextNormalizer.normalize('\u0966\u0967\u0968'), '012');
    });

    test('decomposed combining diacritics are stripped', () {
      expect(TextNormalizer.normalize('e\u0301'), 'e');
    });

    test('CJK text is left intact', () {
      expect(TextNormalizer.normalize('東京'), '東京');
    });

    test('whitespace is collapsed and trimmed', () {
      expect(TextNormalizer.normalize('  a \t\n\r\u00A0\u3000 b  '), 'a b');
    });
  });

  group('TextNormalizer.westernDigits', () {
    test('empty string returns empty', () {
      expect(TextNormalizer.westernDigits(''), '');
    });

    test('Arabic-Indic digits are converted', () {
      expect(
        TextNormalizer.westernDigits(
          '\u0660\u0661\u0662\u0663\u0664\u0665\u0666\u0667\u0668\u0669',
        ),
        '0123456789',
      );
    });

    test('Eastern Arabic-Indic digits are converted', () {
      expect(
        TextNormalizer.westernDigits(
          '\u06F0\u06F1\u06F2\u06F3\u06F4\u06F5\u06F6\u06F7\u06F8\u06F9',
        ),
        '0123456789',
      );
    });

    test('Devanagari and other digit blocks are converted', () {
      expect(TextNormalizer.westernDigits('\u0966\u0967\u0968'), '012');
      expect(TextNormalizer.westernDigits('\u09E6\u09E7'), '01');
      expect(TextNormalizer.westernDigits('\uFF10\uFF11'), '01');
    });

    test('non-digit characters are unchanged', () {
      expect(TextNormalizer.westernDigits('abc\u0660def'), 'abc0def');
    });
  });
}
