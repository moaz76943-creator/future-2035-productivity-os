import 'package:future_os/features/languages/data/word_images.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WordImages.parse', () {
    test('card and zoom resolve by app_key from content-packs media', () {
      final images = WordImages.parse(
        '{"items":{"W00001":{"card":"256/W00001.webp",'
        '"zoom":"512/W00001.webp"}}}',
      );
      expect(
        images.cardUrl('W00001'),
        '${WordImages.defaultBaseUrl}/256/W00001.webp',
      );
      expect(
        images.zoomUrl('W00001'),
        '${WordImages.defaultBaseUrl}/512/W00001.webp',
      );
    });

    test('a word with no entry honestly has no picture', () {
      final images = WordImages.parse('{"items":{}}');
      expect(images.isEmpty, isTrue);
      expect(images.cardUrl('W00001'), isNull);
      expect(images.zoomUrl('W00001'), isNull);
    });

    test('a plain string serves both sizes, base_url is honoured', () {
      final images = WordImages.parse(
        '{"base_url":"https://example.test/media/",'
        '"items":{"W00002":"W00002.webp"}}',
      );
      expect(images.cardUrl('W00002'), 'https://example.test/media/W00002.webp');
      expect(images.zoomUrl('W00002'), images.cardUrl('W00002'));
    });

    test('unsafe or half entries are dropped, never guessed', () {
      final images = WordImages.parse(
        '{"items":{'
        '"A":{"card":"256/A.png","zoom":"512/A.webp"},'
        '"B":{"card":"../B.webp","zoom":"512/B.webp"},'
        '"C":{"card":"https://evil.test/C.webp","zoom":"512/C.webp"},'
        '"D":{"card":"256/D.webp"},'
        '"E":"/abs/E.webp",'
        '"F":{"card":"256/F.webp","zoom":"512/F.webp"}}}',
      );
      for (final key in ['A', 'B', 'C', 'D', 'E']) {
        expect(images.cardUrl(key), isNull, reason: key);
      }
      expect(images.cardUrl('F'), isNotNull);
    });

    test('a broken manifest is empty, not an error', () {
      expect(WordImages.parse('not json').isEmpty, isTrue);
      expect(WordImages.parse('[]').isEmpty, isTrue);
      expect(WordImages.parse('{}').isEmpty, isTrue);
    });
  });
}
