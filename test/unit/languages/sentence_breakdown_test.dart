import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/sentence_tiles.dart';

/// The breakdown half of sentence_tiles_test.dart: which tiles may carry a
/// gloss, what the four languages without word spaces get instead, and the
/// constant both shapes sit behind. Split only because a hand-written file
/// here stays under 400 lines; the witnesses and the reasons are the same.
void main() {
  group('glosses', () {
    UniqueWordGlosses index() => UniqueWordGlosses.of(
      [
        {'id': 'W1', 'value': 'Zug'},
        {'id': 'W2', 'value': 'Bank'}, // shared below
        {'id': 'W3', 'value': 'Bank'},
        {'id': 'W4', 'value': 'Schloss'}, // sense-note flagged
        {'id': 'W5', 'value': 'Taxi'},
        {'id': 'W6', 'value': 'ohne Bedeutung'}, // meaning not on phone
      ],
      meanings: const {
        'words|W1': 'قطار',
        'words|W2': 'مصرف',
        'words|W3': 'مقعد',
        'words|W4': 'قفل',
        'words|W5': 'سيارة أجرة',
      },
      hasSenseNote: (id) => id == 'W4',
    );

    test('only a unique, unflagged value with a meaning may gloss', () {
      final b = sentenceBreakdown(
        'de',
        'Der Zug und die Bank und das Schloss.',
        glosses: index(),
      )!;
      expect(b.glosses, [
        (start: 1, length: 1, conceptId: 'W1', meaning: 'قطار'),
      ]);
      // The tiles without glosses are the ordinary case, still all there.
      expect(b.tiles.length, 8);
      expect(b.finalPunctuation, '.');
    });

    test('lookup strips the comma and the opening mark, display does not', () {
      final g = UniqueWordGlosses.of(
        [
          {'id': 'W1', 'value': 'Dónde'},
          {'id': 'W2', 'value': 'llave'},
        ],
        meanings: const {'words|W1': 'أين', 'words|W2': 'مفتاح'},
        hasSenseNote: (_) => false,
      );
      final b = sentenceBreakdown(
        'es',
        '¿Dónde está la llave?',
        glosses: g,
      )!;
      expect(b.tiles.first, '¿Dónde');
      expect(b.glosses.map((x) => x.conceptId).toList(), ['W1', 'W2']);
    });

    test("the Afrikaans article matches with its apostrophe or not at all", () {
      final g = UniqueWordGlosses.of(
        [
          {'id': 'W1', 'value': "'n"},
          {'id': 'W2', 'value': 'n'},
        ],
        meanings: const {'words|W1': 'أداة تنكير', 'words|W2': 'حرف'},
        hasSenseNote: (_) => false,
      );
      final b = sentenceBreakdown(
        'af',
        "Ek woon in 'n klein huis.",
        glosses: g,
      )!;
      expect(b.glosses.single.conceptId, 'W1');
    });

    test('Vietnamese glosses the longest sequence, not a syllable', () {
      // vi S0002 shape: nhà alone is a word, but inside nhà bếp the
      // syllable must not claim "house" for the kitchen.
      final g = UniqueWordGlosses.of(
        [
          {'id': 'W1', 'value': 'nhà'},
          {'id': 'W2', 'value': 'nhà bếp'},
          {'id': 'W3', 'value': 'bếp'},
        ],
        meanings: const {
          'words|W1': 'بيت',
          'words|W2': 'مطبخ',
          'words|W3': 'موقد',
        },
        hasSenseNote: (_) => false,
      );
      final b = sentenceBreakdown(
        'vi',
        'Mẹ tôi nấu ăn trong nhà bếp.',
        glosses: g,
      )!;
      expect(b.unit, SentenceUnit.syllables);
      expect(b.glosses, [
        (start: 5, length: 2, conceptId: 'W2', meaning: 'مطبخ'),
      ]);
    });

    test('a bare dash tile breaks a sequence instead of joining one', () {
      final g = UniqueWordGlosses.of(
        [
          {'id': 'W1', 'value': 'молоко простая'},
          // A three-tile value elsewhere, so the scan really does reach
          // across the dash; without it this test could not fail.
          {'id': 'W2', 'value': 'один два три'},
        ],
        meanings: const {'words|W1': 'معنى', 'words|W2': 'أعداد'},
        hasSenseNote: (_) => false,
      );
      final b = sentenceBreakdown(
        'ru',
        'Финики и молоко — простая и полезная еда.',
        glosses: g,
      )!;
      expect(b.glosses, isEmpty);
    });

    test('Hindi last word is findable past the danda', () {
      final g = UniqueWordGlosses.of(
        [
          {'id': 'W1', 'value': 'घर'},
        ],
        meanings: const {'words|W1': 'بيت'},
        hasSenseNote: (_) => false,
      );
      // Internal as well as final: the final danda already came off with
      // the tiles, so only a clause-ending one proves the lookup strip.
      final b = sentenceBreakdown(
        'hi',
        'यह मेरा घर। वह बड़ा है।',
        glosses: g,
      )!;
      expect(b.tiles[2], 'घर।');
      expect(b.glosses.single.conceptId, 'W1');
      final u = UniqueWordGlosses.of(
        [
          {'id': 'W1', 'value': 'گھر'},
        ],
        meanings: const {'words|W1': 'بيت'},
        hasSenseNote: (_) => false,
      );
      final ub = sentenceBreakdown(
        'ur',
        'یہ میرا گھر۔ وہ بڑا ہے۔',
        glosses: u,
      )!;
      expect(ub.tiles[2], 'گھر۔');
      expect(ub.glosses.single.conceptId, 'W1');
    });
  });

  group('the four languages without word spaces', () {
    test('witnessed words are marked and the rest stays connected', () {
      // th S0001: บ้าน is "house"; an improvised segmenter once split it
      // into บ้า "crazy" + น, which is why only witnessed spans appear.
      const text = 'ฉันอาศัยอยู่ในบ้านหลังเล็ก.';
      final start = text.indexOf('บ้าน');
      final b = sentenceBreakdown(
        'th',
        text,
        knownSpans: [
          {'concept_id': 'W1', 'start': start, 'length': 4, 'surface': 'บ้าน'},
        ],
        meanings: const {'words|W1': 'بيت'},
      )!;
      expect(b.unit, SentenceUnit.unsegmented);
      expect(b.tiles, isEmpty);
      expect(b.segments.map((s) => s.text).join(), text);
      expect(b.segments.where((s) => s.conceptId != null).single.text, 'บ้าน');
      expect(
        b.segments.where((s) => s.conceptId != null).single.meaning,
        'بيت',
      );
    });

    test('no witnessed word is one connected segment, not a failure', () {
      final b = sentenceBreakdown(
        'ja',
        '私は小さい家に住んでいます。',
      )!;
      expect(b.segments.length, 1);
      expect(b.segments.single.text, '私は小さい家に住んでいます。');
      expect(b.segments.single.conceptId, isNull);
    });

    test(
      'spans count UTF-16 units, the contract word_links.dart already reads',
      () {
        // 𠮷 is one code point and two UTF-16 units, so 家 starts at 3 in
        // the generator's converted span and at 2 in Python's own counting.
        // Reading the field in the wrong unit would highlight 野 instead,
        // and the surface check is what makes that absence, not a lesson.
        const text = '𠮷野家で食べます。';
        final b = sentenceBreakdown(
          'ja',
          text,
          knownSpans: [
            {'concept_id': 'W1', 'start': 3, 'length': 1, 'surface': '家'},
          ],
          meanings: const {'words|W1': 'بيت'},
          )!;
        expect(b.segments.map((s) => s.text).join(), text);
        expect(b.segments.where((s) => s.conceptId != null).single.text, '家');
      },
    );

    test(
      'a span whose surface disagrees drops instead of highlighting wrongly',
      () {
        final b = sentenceBreakdown(
          'zh',
          '我住在一所小房子里。',
          knownSpans: [
            {'concept_id': 'W1', 'start': 0, 'length': 2, 'surface': '房子'},
            {'concept_id': 'W2', 'start': 6, 'length': 2, 'surface': '房子'},
            {'concept_id': 'W3', 'start': 99, 'length': 2, 'surface': '房子'},
            {
              'concept_id': 'W4',
              'start': 7,
              'length': 2,
              'surface': '子里',
            }, // overlaps W2
          ],
          meanings: const {'words|W2': 'بيت'},
          )!;
        expect(b.segments.map((s) => s.text).join(), '我住在一所小房子里。');
        expect(
          b.segments
              .where((s) => s.conceptId != null)
              .map((s) => s.conceptId)
              .toList(),
          ['W2'],
        );
      },
    );

    test('at one start the longer witnessed word wins', () {
      final b = sentenceBreakdown(
        'zh_Hant',
        '我住在一所小房子裡。',
        knownSpans: [
          {'concept_id': 'W1', 'start': 6, 'length': 1, 'surface': '房'},
          {'concept_id': 'W2', 'start': 6, 'length': 2, 'surface': '房子'},
        ],
      )!;
      expect(
        b.segments.where((s) => s.conceptId != null).single.conceptId,
        'W2',
      );
    });

    test('Thai phrase spaces do not turn it into a spaced language', () {
      final b = sentenceBreakdown(
        'th',
        'ฉันไป ตลาด วันนี้',
      )!;
      expect(b.unit, SentenceUnit.unsegmented);
      expect(b.tiles, isEmpty);
    });
  });

  group('behind the shipped constant', () {
    test('the shipped recommended shows, an explicit current shows nothing', () {
      // Shipped 'recommended' since Omran's 2026-12-23 decision, in both
      // shapes; the old planner's word still hides the whole surface.
      expect(sentenceBreakdown('el', 'Πού είναι το κλειδί;'), isNotNull);
      expect(sentenceBreakdown('th', 'ฉันอาศัยอยู่ในบ้านหลังเล็ก.'), isNotNull);
      expect(
        sentenceBreakdown('el', 'Πού είναι το κλειδί;', policy: 'current'),
        isNull,
      );
      expect(
        sentenceBreakdown('th', 'ฉันอาศัยอยู่ในบ้านหลังเล็ก.', policy: 'current'),
        isNull,
      );
    });

    test('an unknown policy refuses by name like the rest of the surface', () {
      expect(
        () => sentenceBreakdown('de', 'Der Zug.', policy: 'on'),
        throwsArgumentError,
      );
    });
  });
}
