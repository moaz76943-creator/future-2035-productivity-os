import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/card_import.dart';

void main() {
  group('Data classes', () {
    test('ImportedCard stores fields and defaults', () {
      const card = ImportedCard('Hello', 'World');
      expect(card.front, 'Hello');
      expect(card.back, 'World');
      expect(card.tags, '');
      expect(card.custom, isEmpty);

      const full = ImportedCard('Q', 'A', tags: 't1', custom: {'k': 'v'});
      expect(full.tags, 't1');
      expect(full.custom, {'k': 'v'});
    });

    test('ImportPreview body skips header only when hasHeader is true', () {
      const noHeader = ImportPreview(
        rows: [
          ['a', 'b'],
          ['c', 'd'],
        ],
        columns: ['front', 'back'],
        hasHeader: false,
      );
      expect(noHeader.body, hasLength(2));

      const withHeader = ImportPreview(
        rows: [
          ['Front', 'Back'],
          ['a', 'b'],
        ],
        columns: ['front', 'back'],
        hasHeader: true,
      );
      expect(withHeader.body, [
        ['a', 'b'],
      ]);

      const onlyHeader = ImportPreview(
        rows: [
          ['Front', 'Back'],
        ],
        columns: ['front', 'back'],
        hasHeader: true,
      );
      expect(onlyHeader.body, isEmpty);
    });

    test('ParsedImport holds cards and invalid count', () {
      const parsed = ParsedImport([ImportedCard('f', 'b')], 2);
      expect(parsed.cards, hasLength(1));
      expect(parsed.invalid, 2);
    });
  });

  group('CardImportParser.detectDelimiter', () {
    test('detects tab, semicolon, and comma in priority order', () {
      expect(CardImportParser.detectDelimiter(''), ',');
      expect(CardImportParser.detectDelimiter('   \n\n  '), ',');
      expect(CardImportParser.detectDelimiter('\n  \na\tb;c,d'), '\t');
      expect(CardImportParser.detectDelimiter('a;b,c'), ';');
      expect(CardImportParser.detectDelimiter('a,b'), ',');
      expect(CardImportParser.detectDelimiter('single'), ',');
    });
  });

  group('CardImportParser.rows', () {
    test('parses RFC 4180 quotes, doubled quotes, CRLF, and embedded newlines', () {
      expect(CardImportParser.rows('', ','), isEmpty);
      expect(CardImportParser.rows(' \n \r\n ', ','), isEmpty);

      const input = '"a, b","c ""d""",e\r\n"line1\nline2",f,g';
      expect(CardImportParser.rows(input, ','), [
        ['a, b', 'c "d"', 'e'],
        ['line1\nline2', 'f', 'g'],
      ]);
    });

    test('treats mid-field quotes literally', () {
      expect(CardImportParser.rows('a"b,c', ','), [
        ['a"b', 'c'],
      ]);
    });
  });

  group('CardImportParser.preview', () {
    test('handles empty input and strips UTF-8 BOM', () {
      final empty = CardImportParser.preview('   \n  ');
      expect(empty.rows, isEmpty);
      expect(empty.columns, isEmpty);
      expect(empty.hasHeader, isFalse);

      final bom = CardImportParser.preview('\uFEFFQuestion,Answer,Tags,Notes\nQ1,A1,t,n');
      expect(bom.hasHeader, isTrue);
      expect(bom.columns, ['front', 'back', 'tags', 'notes']);
      expect(bom.body, [
        ['Q1', 'A1', 't', 'n'],
      ]);
    });

    test('detects Arabic headers and defaults when header incomplete', () {
      final ar = CardImportParser.preview(' السؤال ; الإجابة ; مثال \nس;ج;م');
      expect(ar.hasHeader, isTrue);
      expect(ar.columns, ['front', 'back', 'example']);

      final noBack = CardImportParser.preview('front,other,extra,fourth\na,b,c,d');
      expect(noBack.hasHeader, isFalse);
      expect(noBack.columns, ['front', 'back', 'tags', '']);
    });

    test('splits mixed separators when row has single cell', () {
      final p = CardImportParser.preview('a\tb\nc;d');
      expect(p.rows, [
        ['a', 'b'],
        ['c', 'd'],
      ]);
    });
  });

  group('CardImportParser.build and parse', () {
    test('validates rows, unescapes formula apostrophe, and truncates long fields', () {
      final longFront = 'x' * (CardImportParser.maxFieldChars + 50);
      final res = CardImportParser.build(
        [
          ['  $longFront  ', " '=1+1 ", 't1', 'ignored', 'ex'],
          ['onlyFront', ''],
          ['', 'onlyBack'],
        ],
        ['front', 'back', 'tags', '', 'example'],
      );

      expect(res.invalid, 2);
      expect(res.cards, hasLength(1));
      expect(res.cards.first.front.length, CardImportParser.maxFieldChars);
      expect(res.cards.first.back, '=1+1');
      expect(res.cards.first.tags, 't1');
    });

    test('caps cards at maxCards', () {
      final rows = List.generate(CardImportParser.maxCards + 5, (i) => ['f$i', 'b$i']);
      final res = CardImportParser.build(rows, const ['front', 'back']);
      expect(res.cards.length, CardImportParser.maxCards);
    });

    test('parse integrates preview and build', () {
      final parsed = CardImportParser.parse('Term;Definition;Tag\nDog;Animal;bio\nBad;');
      expect(parsed.cards, hasLength(1));
      expect(parsed.cards.first.front, 'Dog');
      expect(parsed.cards.first.back, 'Animal');
      expect(parsed.cards.first.tags, 'bio');
      expect(parsed.invalid, 1);
    });

    test('exposes expected fields and constants', () {
      expect(CardImportParser.maxCards, 20000);
      expect(CardImportParser.maxFieldChars, 4000);
      expect(CardImportParser.fields, [
        'front',
        'back',
        'tags',
        'example',
        'explanation',
        'notes',
        '',
      ]);
    });
  });

  group('CardImportParser.csvCell', () {
    test('quotes special chars and protects formulas but not numbers', () {
      expect(CardImportParser.csvCell('plain'), 'plain');
      expect(CardImportParser.csvCell('a,b'), '"a,b"');
      expect(CardImportParser.csvCell('say "hi"'), '"say ""hi"""');
      expect(CardImportParser.csvCell('line1\nline2'), '"line1\nline2"');
      expect(CardImportParser.csvCell('=SUM(A1)'), "'=SUM(A1)");
      expect(CardImportParser.csvCell(' +cmd'), "' +cmd");
      expect(CardImportParser.csvCell('@user'), "'@user");
      expect(CardImportParser.csvCell('-42'), '-42');
      expect(CardImportParser.csvCell(' -3.14 '), ' -3.14 ');
    });
  });

  group('looksLikeCards', () {
    test('accepts valid card lists and rejects empty, shell, or oversized text', () {
      expect(looksLikeCards(''), isFalse);
      expect(looksLikeCards('   \n  '), isFalse);
      expect(looksLikeCards('a\tb\nc\td\ne'), isTrue);
      expect(looksLikeCards('a - b\nc – d\ne = f'), isTrue);
      expect(looksLikeCards('one\ntwo\nthree\nfour\nfive,six'), isFalse);
      expect(looksLikeCards('a,b\nc,d | grep foo'), isFalse);
      expect(looksLikeCards('a,b && c,d'), isFalse);
      expect(looksLikeCards(r'a,b\n$HOME,c'), isFalse);

      final tooMany = List.filled(5001, 'a,b').join('\n');
      expect(looksLikeCards(tooMany), isFalse);
    });
  });
}
