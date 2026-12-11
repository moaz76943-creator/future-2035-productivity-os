import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/text/text_normalizer.dart';

void main() {
  group('TextNormalizer.normalize', () {
    test('returns empty string for empty input', () {
      expect(TextNormalizer.normalize(''), '');
    });

    test('lowercases Latin and Cyrillic text', () {
      expect(TextNormalizer.normalize('HeLLo WoRLD'), 'hello world');
      expect(TextNormalizer.normalize('ПРИВЕТ МИР'), 'привет мир');
      expect(TextNormalizer.normalize('Ёжик ёлка'), 'ежик елка');
    });

    test('folds accented Latin characters and ligatures', () {
      expect(TextNormalizer.normalize('Café résumé naïve'), 'cafe resume naive');
      expect(TextNormalizer.normalize('ÀÁÂÃÄÅ Ç ÈÉÊË ÌÍÎÏ'), 'aaaaaa c eeee iiii');
      expect(TextNormalizer.normalize('Ñ ÒÓÔÕÖØ ÙÚÛÜ ÝŸ'), 'n oooooo uuuu yy');
      expect(TextNormalizer.normalize('Straße œuf æon'), 'strasse oeuf aeon');
      expect(TextNormalizer.normalize('ďđ śŝşšș ţťțŧ źżž'), 'dd sssss tttt zzz');
    });

    test('strips combining diacritics', () {
      expect(TextNormalizer.normalize('e\u0301 a\u0300 u\u0308'), 'e a u');
    });

    test('normalizes Arabic harakat, tatweel, and letter variants', () {
      expect(TextNormalizer.normalize('مَدْرَسَةٌ'), 'مدرسه');
      expect(TextNormalizer.normalize('أإآٱ'), 'اااا');
      expect(TextNormalizer.normalize('على'), 'علي');
      expect(TextNormalizer.normalize('مؤمن مئذنة'), 'مومن ميذنه');
      expect(TextNormalizer.normalize('كـــتـــاب'), 'كتاب');
    });

    test('removes Devanagari nukta', () {
      expect(TextNormalizer.normalize('क़ ख़ ग़'), 'क ख ग');
    });

    test('converts Arabic-Indic, Eastern Arabic-Indic, and Devanagari digits', () {
      expect(TextNormalizer.normalize('٠١٢٣٤٥٦٧٨٩'), '0123456789');
      expect(TextNormalizer.normalize('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
      expect(TextNormalizer.normalize('०१२३४५६७८९'), '0123456789');
    });

    test('collapses whitespace and trims leading/trailing spaces', () {
      expect(TextNormalizer.normalize('  hello   world  '), 'hello world');
      expect(TextNormalizer.normalize('\t\n\r\u00A0\u3000a\u3000b\n'), 'a b');
      expect(TextNormalizer.normalize('   \t\n  '), '');
    });

    test('strips zero-width and bidi marks', () {
      expect(TextNormalizer.normalize('a\u200Bb\u200Cc\u200Dd\u200Ee\u200Ff\uFEFFg'), 'abcdefg');
    });

    test('leaves CJK text intact', () {
      expect(TextNormalizer.normalize('東京 大阪'), '東京 大阪');
    });
  });

  group('TextNormalizer.westernDigits', () {
    test('returns empty string for empty input', () {
      expect(TextNormalizer.westernDigits(''), '');
    });

    test('leaves Western digits and non-digit text unchanged', () {
      expect(TextNormalizer.westernDigits('abc 0123456789!'), 'abc 0123456789!');
    });

    test('converts Arabic-Indic and Eastern Arabic-Indic digits', () {
      expect(TextNormalizer.westernDigits('٠١٢٣٤٥٦٧٨٩'), '0123456789');
      expect(TextNormalizer.westernDigits('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
    });

    test('converts Indic, Southeast Asian, and full-width digits', () {
      expect(TextNormalizer.westernDigits('०१२३४५६७८९'), '0123456789'); // Devanagari
      expect(TextNormalizer.westernDigits('০১২৩৪৫৬৭৮৯'), '0123456789'); // Bengali
      expect(TextNormalizer.westernDigits('੦੧੨੩੪੫੬੭੮੯'), '0123456789'); // Gurmukhi
      expect(TextNormalizer.westernDigits('૦૧૨૩૪૫૬૭૮૯'), '0123456789'); // Gujarati
      expect(TextNormalizer.westernDigits('௦௧௨௩௪௫௬௭௮௯'), '0123456789'); // Tamil
      expect(TextNormalizer.westernDigits('౦౧౨౩౪౫౬౭౮౯'), '0123456789'); // Telugu
      expect(TextNormalizer.westernDigits('೦೧೨೩೪೫೬೭೮೯'), '0123456789'); // Kannada
      expect(TextNormalizer.westernDigits('൦൧൨൩൪൫൬൭൮൯'), '0123456789'); // Malayalam
      expect(TextNormalizer.westernDigits('๐๑๒๓๔๕๖๗๘๙'), '0123456789'); // Thai
      expect(TextNormalizer.westernDigits('໐໑໒໓໔໕໖໗໘໙'), '0123456789'); // Lao
      expect(TextNormalizer.westernDigits('၀၁၂၃၄၅၆၇၈၉'), '0123456789'); // Myanmar
      expect(TextNormalizer.westernDigits('០១២៣៤៥៦៧៨៩'), '0123456789'); // Khmer
      expect(TextNormalizer.westernDigits('０１２３４５６７８９'), '0123456789'); // Full-width
    });

    test('converts mixed text with embedded non-Western digits', () {
      expect(TextNormalizer.westernDigits('Page ٥ of １０'), 'Page 5 of 10');
    });
  });
}
