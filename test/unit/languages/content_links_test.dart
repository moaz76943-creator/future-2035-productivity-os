import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/content_links.dart';
import 'package:future_os/features/languages/domain/record_access.dart';

/// Shipped links against a phone that may not hold their other end.
///
/// The cases that matter are the ordinary ones, not the complete one: a
/// words section nobody downloaded, a concept a later content version
/// removed, a grammar section absent entirely, a pack built before a
/// field existed. Each has to shorten a list quietly, because the screen
/// renders an empty list as nothing and a missing item as no row — never
/// as a blank line, a raw axis code, or a download offered mid-session.
void main() {
  group('textWords', () {
    final words = <String, Rec>{
      'W06429': {'id': 'W06429', 'value': 'Notizbuch'},
      'W01481': {'id': 'W01481', 'value': 'Bibliothek'},
      'W00752': {'id': 'W00752', 'value': '  '},
    };
    Rec? wordOf(String id) => words[id];

    test('keeps the author order and the meaning where it came down too', () {
      final out = textWords(
        {
          'target_concept_ids': ['W01481', 'W06429'],
        },
        wordOf: wordOf,
        meanings: {'words|W06429': 'دفتر'},
      );
      expect(out.map((w) => w.value), ['Bibliothek', 'Notizbuch']);
      expect(out.first.meaning, isNull);
      expect(out.last.meaning, 'دفتر');
    });

    test('a missing concept drops alone, and the rest still show', () {
      final out = textWords(
        {
          'target_concept_ids': ['W99999', 'W06429', 'W00752'],
        },
        wordOf: wordOf,
        meanings: const {},
      );
      expect(out.map((w) => w.id), ['W06429']);
    });

    test(
      'no words section, no field, or a malformed field is an empty list',
      () {
        expect(
          textWords(
            {
              'target_concept_ids': ['W06429'],
            },
            wordOf: (_) => null,
            meanings: const {},
          ),
          isEmpty,
        );
        expect(
          textWords({'text_id': 'GT001'}, wordOf: wordOf, meanings: const {}),
          isEmpty,
        );
        expect(
          textWords(
            {'target_concept_ids': 'W06429'},
            wordOf: wordOf,
            meanings: const {},
          ),
          isEmpty,
        );
        expect(
          textWords(
            {
              'target_concept_ids': [42, null, ''],
            },
            wordOf: wordOf,
            meanings: const {},
          ),
          isEmpty,
        );
      },
    );

    test('repeats collapse and a blank meaning is no meaning', () {
      final out = textWords(
        {
          'target_concept_ids': ['W06429', 'W06429'],
        },
        wordOf: wordOf,
        meanings: {'words|W06429': ' '},
      );
      expect(out, hasLength(1));
      expect(out.single.meaning, isNull);
    });
  });

  group('axisCards', () {
    final grammar = <Rec>[
      {
        'card_id': 'GR-de-G01.1',
        'axis_id': 'G01.1',
        'title_target': 'Satzbau',
        'related_axis_ids': ['G04.1', 'G01.1', 'G99.9', 'G04.1'],
      },
      {'card_id': 'GR-de-G04.1', 'axis_id': 'G04.1', 'title_target': 'Artikel'},
      // A real card explaining an absence, as Afrikaans gender is. It is in
      // the grammar section's own list, so it stays here too.
      {
        'card_id': 'GR-af-G02.2',
        'axis_id': 'G02.2',
        'title_target': 'Geen grammatikale geslag nie',
        'applicability': 'not_applicable',
      },
      {'card_id': 'GR-de-G05.1', 'axis_id': 'G05.1'},
      {'card_id': 'GR-de-G06.1', 'axis_id': 'G06.1', 'title_ar': 'حروف الجر'},
    ];

    test('a text names its axes in its own order', () {
      final out = textGrammar({
        'grammar_axis_ids': ['G04.1', 'G02.2', 'G06.1'],
      }, grammar);
      expect(out.map((c) => c.s('axis_id')), ['G04.1', 'G02.2', 'G06.1']);
    });

    test('a neighbour list never offers the card already open', () {
      final out = relatedCards(grammar.first, grammar);
      expect(out.map((c) => c.s('axis_id')), ['G04.1']);
    });

    test('a card with no title is skipped, never shown as its axis code', () {
      expect(
        textGrammar({
          'grammar_axis_ids': ['G05.1'],
        }, grammar),
        isEmpty,
      );
    });

    test('no grammar section and no field are both an empty list', () {
      expect(
        textGrammar({
          'grammar_axis_ids': ['G04.1'],
        }, const []),
        isEmpty,
      );
      expect(textGrammar({'text_id': 'GT001'}, grammar), isEmpty);
      expect(relatedCards({'axis_id': 'G01.1'}, grammar), isEmpty);
      expect(
        relatedCards({'axis_id': 'G01.1', 'related_axis_ids': 7}, grammar),
        isEmpty,
      );
    });

    test(
      'a duplicated axis in the section resolves once, to its first card',
      () {
        final out = axisCards(
          ['G04.1'],
          [
            ...grammar,
            {
              'card_id': 'GR-de-G04.1b',
              'axis_id': 'G04.1',
              'title_target': 'Später',
            },
          ],
        );
        expect(out.single.s('card_id'), 'GR-de-G04.1');
      },
    );
  });
  group('readingTextWords', () {
    // Witnesses in the shape of the real German records (GT001 links
    // Heft, Schule, Bibliothek, Tasche and Stuhl), plus the statuses the stale 2026-12-18
    // build still carries. The full-corpus run lives beside the report;
    // these are the rules it would be too coarse to see.
    final mine = <Rec>[
      {'id': 'W06429', 'value': 'Heft', 'status': 'present'},
      {'id': 'W01481', 'value': 'Tasche', 'status': 'present'},
      {'id': 'W00001', 'value': 'gehalten', 'status': 'blocked_filter'},
      {'id': 'W00002', 'value': 'wartend', 'status': 'hold_review'},
    ];
    final arabic = <Rec>[
      {'id': 'W06429', 'value': 'دفتر', 'status': 'present'},
      {'id': 'W00001', 'value': 'محجوب', 'status': 'present'},
      {'id': 'W00002', 'value': 'منتظر', 'status': 'present'},
      // W01481 is absent: a meaning language that lacks the concept.
    ];
    final text = {
      'target_concept_ids': ['W06429', 'W01481', 'W00001', 'W00002'],
    };

    test('a held word and a concept the meaning language lacks both vanish', () {
      final out = readingTextWords(text, words: mine, meaningWords: arabic);
      expect(out.map((w) => w.id), ['W06429']);
      expect(out.single.meaning, 'دفتر');
    });

    test('a held meaning hides the word rather than glossing it', () {
      final out = readingTextWords(
        {'target_concept_ids': ['W06429']},
        words: mine,
        meaningWords: [
          {'id': 'W06429', 'value': 'دفتر', 'status': 'blocked_religious'},
        ],
      );
      expect(out, isEmpty);
    });

    test('no meaning section at all still shows the words, unglossed', () {
      final out = readingTextWords(text, words: mine, meaningWords: null);
      expect(out.map((w) => w.id), ['W06429', 'W01481']);
      expect(out.every((w) => w.meaning == null), isTrue);
    });

    test('no words section, or a text with no links, is an empty list', () {
      expect(readingTextWords(text, words: null, meaningWords: arabic), isEmpty);
      expect(
        readingTextWords({'text_id': 'GT001'}, words: mine, meaningWords: arabic),
        isEmpty,
      );
    });

    test('the hold vocabulary mirrors the builder, and ordinary stays ordinary', () {
      for (final status in ['blocked_filter', 'blocked_religious', 'hold_review', 'hold', 'unknown', 'missing']) {
        expect(recordHeld({'status': status}), isTrue, reason: status);
      }
      for (final rec in <Rec>[{'status': 'present'}, {'id': 'W1'}, {'status': 7}]) {
        expect(recordHeld(rec), isFalse);
      }
    });
  });

  group('readingTextEnd', () {
    // The real German GT001 in shape: it links five concepts and the axes
    // G04.1, G02.1 and G06.1, and its cards carry a target title with the
    // explanation titles beside it. The full-corpus run lives beside the
    // report; what matters here is that the two halves of the ending do
    // not take each other down.
    final text = {
      'text_id': 'GT001',
      'target_concept_ids': ['W06429'],
      'grammar_axis_ids': ['G04.1', 'G02.1', 'G06.1'],
    };
    final words = <Rec>[
      {'id': 'W06429', 'value': 'Heft', 'status': 'present'},
    ];
    final arabic = <Rec>[
      {'id': 'W06429', 'value': 'دفتر', 'status': 'present'},
    ];
    final grammar = <Rec>[
      {
        'card_id': 'GR-de-G04.1',
        'axis_id': 'G04.1',
        'cefr_level': 'A1',
        'title_target': 'Präsens',
        'title_ar': 'المضارع',
        'applicability': 'filled',
      },
      {
        'card_id': 'GR-de-G02.1',
        'axis_id': 'G02.1',
        'title_target': 'Artikel',
        'applicability': 'filled',
      },
      {
        'card_id': 'GR-de-G06.1',
        'axis_id': 'G06.1',
        'title_target': 'Präpositionen des Ortes',
        'applicability': 'filled',
      },
    ];

    test('a whole phone ends with the glossed words and the three cards', () {
      final end = readingTextEnd(
        text,
        words: words,
        meaningWords: arabic,
        grammar: grammar,
      );
      expect(end.words.single.meaning, 'دفتر');
      expect(end.grammar.map((c) => c.s('axis_id')), ['G04.1', 'G02.1', 'G06.1']);
    });

    test('a phone without the words still gets the grammar', () {
      final end = readingTextEnd(
        text,
        words: null,
        meaningWords: null,
        grammar: grammar,
      );
      expect(end.words, isEmpty);
      expect(end.grammar, hasLength(3));
    });

    test('a phone without the grammar still gets the words', () {
      final end = readingTextEnd(
        text,
        words: words,
        meaningWords: arabic,
        grammar: null,
      );
      expect(end.words, hasLength(1));
      expect(end.grammar, isEmpty);
    });

    test('a held card and a dangling axis drop alone', () {
      final end = readingTextEnd(
        {
          'grammar_axis_ids': ['G04.1', 'G02.1', 'G99.9'],
        },
        words: null,
        meaningWords: null,
        grammar: [
          grammar.first,
          {...grammar[1], 'status': 'blocked_filter'},
        ],
      );
      expect(end.grammar.map((c) => c.s('axis_id')), ['G04.1']);
    });

    test('a pack built before either field ends with nothing', () {
      final end = readingTextEnd(
        {'text_id': 'GT001', 'body': 'Sara hat ein blaues Notizbuch.'},
        words: words,
        meaningWords: arabic,
        grammar: grammar,
      );
      expect(end.words, isEmpty);
      expect(end.grammar, isEmpty);
    });
  });
  group('dialogueEnd', () {
    final dialogue = <String, dynamic>{
      'dialogue_id': 'D0114',
      'linked_concept_ids': ['W06429', 'W06752', 'W06429'],
      'linked_verb_ids': ['V1061', 'V0302', 'V0260'],
    };
    final words = <Rec>[
      {'id': 'W06429', 'value': 'Notizbuch'},
      // W06752 is the Finnish shape: present in another language, so the
      // builder keeps the link, and absent here, so the screen must not.
    ];
    final arabic = <Rec>[
      {'id': 'W06429', 'value': 'دفتر'},
      {'id': 'W06752', 'value': 'شيء'},
    ];
    final index = <Rec>[
      {'verb_id': 'V1061', 'base_form': 'gehen', 'lemma_en': 'go', 'tier': 1},
      {'verb_id': 'V0260', 'lemma_en': 'eager', 'tier': 1}, // no base form
      // V0302 is not in the index at all: a pack built before the
      // builder's verb guard still links an empty German verb.
    ];

    test('words and verbs resolve, and the dangling ends drop alone', () {
      final end = dialogueEnd(dialogue, words: words, meaningWords: arabic, verbIndex: index);
      expect(end.words.map((w) => w.value), ['Notizbuch']);
      expect(end.words.single.meaning, 'دفتر');
      expect(end.verbs.map((v) => v.s('verb_id')), ['V1061']);
    });

    test('each absence is its own', () {
      expect(dialogueEnd(dialogue, words: null, meaningWords: null, verbIndex: index).verbs,
          hasLength(1));
      expect(dialogueEnd(dialogue, words: words, meaningWords: arabic, verbIndex: null).words,
          hasLength(1));
      final bare = dialogueEnd({'dialogue_id': 'D0001'},
          words: words, meaningWords: arabic, verbIndex: index);
      expect(bare.words, isEmpty);
      expect(bare.verbs, isEmpty);
    });

    test('a held index entry never walks back in through a dialogue', () {
      final end = dialogueEnd(dialogue,
          words: null,
          meaningWords: null,
          verbIndex: [
            {...index.first, 'status': 'blocked_filter'},
          ]);
      expect(end.verbs, isEmpty);
    });
  });
}
