import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/lesson_check.dart';
import 'package:future_os/features/languages/domain/record_access.dart';

/// The checks a lesson can build, and the ones it must refuse to.
///
/// Most of these are refusals on purpose. A check with two right answers, a
/// blanked contraction or a question about a pair the language collapses
/// into one word all schedule the learner on evidence that was never real,
/// which is worse than an item that only records progress.
void main() {
  LessonPair? pair(String section, Rec r, {String? meaning, String backCode = 'ar'}) =>
      lessonPair(
        section,
        'X1',
        r,
        tag: 'de',
        backTag: backCode,
        backCode: backCode,
        meaning: meaning,
      );

  group('lessonPair', () {
    test('a word pairs with the same id in the meaning language', () {
      final p = pair('words', {'id': 'W1', 'value': 'Wasser'}, meaning: 'ماء');
      expect(p?.prompt, 'Wasser');
      expect(p?.answer, 'ماء');
      expect(p?.answerTag, 'ar');
    });

    test('a word with no meaning for this pair gets no check', () {
      expect(pair('words', {'id': 'W1', 'value': 'Wasser'}), isNull);
    });

    test('a collapsed synonym pair is not a question', () {
      // German Straße covers road and street, and the data says so rather
      // than inventing a difference. Asking for the other word would be
      // asking for a word the language does not have.
      expect(
        pair('synonyms_antonyms', {'a': 'Straße', 'b': 'Straße', 'type': 'synonym'}),
        isNull,
      );
      final ok = pair('synonyms_antonyms', {'a': 'froh', 'b': 'freudig', 'type': 'synonym'});
      // The caption is written in the meaning language, not left as a code.
      expect(ok?.caption, 'كلمات مترادفة');
    });

    test('a number says which form it wants', () {
      final p = pair('numbers_time', {
        'input': 1,
        'output': 'واحدة',
        'section_main': 'numbers',
        'section_sub': 'cardinal',
        'gender': 'f',
      });
      expect(p?.prompt, contains('1'));
      expect(p?.prompt, contains('مؤنث'));
    });

    test('an adposition is blanked only where the sentence contains it', () {
      final p = pair('prepositions', {
        'adposition': 'in',
        'usages': [
          {'example': 'Ich bin in der Schule.', 'sense': 'place'},
        ],
      });
      expect(p?.prompt, 'Ich bin ___ der Schule.');
      expect(p?.answer, 'in');
      // `im` is a contraction, not `in` with something after it.
      expect(
        pair('prepositions', {
          'adposition': 'in',
          'usages': [
            {'example': 'Wir fahren im Juli.'},
          ],
        }),
        isNull,
      );
    });

    test('dialogues and grammar cards carry no check in the data', () {
      expect(pair('conversations', {'title': 'Im Café', 'key_expressions': ['Bitte']}), isNull);
      expect(pair('grammar', {'title_target': 'Der Dativ'}), isNull);
    });

    test('Arabic collocations use the meaning language, not the form again', () {
      final r = {
        'form': 'الصباح الباكر',
        'meaning_ar': 'الصباح الباكر',
        'meaning_en': 'the first part of the morning',
      };
      expect(pair('collocations', r, backCode: 'en')?.answer, 'the first part of the morning');
      expect(pair('collocations', r), isNull);
    });
  });

  group('lessonChoice', () {
    LessonPair make(String id, String prompt, String answer, {String group = ''}) => LessonPair(
      itemId: id,
      prompt: prompt,
      answer: answer,
      promptTag: 'de',
      answerTag: 'ar',
      group: group,
    );

    test('options are distinct, include the answer, and repeat exactly', () {
      final pool = [
        make('1', 'Wasser', 'ماء'),
        make('2', 'Brot', 'خبز'),
        make('3', 'Milch', 'حليب'),
        make('4', 'Tee', 'شاي'),
        make('5', 'Kaffee', 'قهوة'),
      ];
      final a = lessonChoice(pool.first, pool);
      final b = lessonChoice(pool.first, pool);
      expect(a?.options, hasLength(4));
      expect(a?.options.toSet(), hasLength(4));
      expect(a?.options, contains('ماء'));
      expect(a?.options, b?.options, reason: 'a restart must not reshuffle the lesson');
    });

    test('another concept with the same meaning is never a wrong option', () {
      final pool = [
        make('1', 'Wasser', 'ماء'),
        make('2', 'Gewässer', 'ماء'),
        make('3', 'Brot', 'خبز'),
        make('4', 'Milch', 'حليب'),
      ];
      final c = lessonChoice(pool.first, pool);
      expect(c?.options.where((o) => o == 'ماء'), hasLength(1));
    });

    test('distractors come from the same group first', () {
      final pool = [
        make('1', 'Wasser', 'ماء', group: 'food'),
        make('2', 'Berg', 'جبل', group: 'nature'),
        make('3', 'Brot', 'خبز', group: 'food'),
        make('4', 'Milch', 'حليب', group: 'food'),
        make('5', 'Tee', 'شاي', group: 'food'),
        make('6', 'Fluss', 'نهر', group: 'nature'),
      ];
      expect(lessonChoice(pool.first, pool)?.options, isNot(contains('جبل')));
    });

    test('too small a pool means no check, not a coin toss', () {
      final pool = [make('1', 'Wasser', 'ماء'), make('2', 'Brot', 'خبز')];
      expect(lessonChoice(pool.first, pool), isNull);
    });
  });

  group('verbCheck', () {
    final table = <String, dynamic>{
      'verb_id': 'V1',
      'base_form': 'akzeptieren',
      'columns': [
        {'key': 'present', 'label_ar': 'المضارع', 'label_en': 'Present'},
        {'key': 'past', 'label_ar': 'الماضي', 'label_en': 'Past'},
      ],
      'cells': [
        {'column': 'present', 'person': '1sg', 'pronoun': 'ich', 'form': 'akzeptiere'},
        {'column': 'present', 'person': '2sg', 'pronoun': 'du', 'form': 'akzeptierst'},
        {'column': 'present', 'person': '3sg', 'pronoun': 'er', 'form': 'akzeptiert'},
        {'column': 'present', 'person': '1pl', 'pronoun': 'wir', 'form': 'akzeptieren'},
        {'column': 'past', 'person': '1sg', 'pronoun': 'ich', 'form': 'akzeptierte'},
      ],
    };

    test('a review asks about the cell the exercise scheduled', () {
      final c = verbCheck(table, 'present|2sg', backCode: 'ar');
      expect(c?.facet, 'present|2sg');
      expect(c?.answer, 'akzeptierst');
      expect(c?.prompt, contains('du'));
      expect(c?.options.toSet(), hasLength(c?.options.length));
    });

    test('a new verb starts where its table starts', () {
      expect(verbCheck(table, '', backCode: 'en')?.facet, 'present|1sg');
      expect(verbCheck(table, 'gone|9sg', backCode: 'en')?.facet, 'present|1sg');
    });

    test('a verb with one form for the whole table cannot be asked about', () {
      final flat = <String, dynamic>{
        'verb_id': 'V2',
        'base_form': '接受',
        'columns': [
          {'key': 'present', 'label_en': 'Present'},
        ],
        'cells': [
          {'column': 'present', 'person': '1sg', 'pronoun': '我', 'form': '接受'},
          {'column': 'present', 'person': '2sg', 'pronoun': '你', 'form': '接受'},
        ],
      };
      expect(verbCheck(flat, '', backCode: 'ar'), isNull);
    });
  });

  test('typing is judged on the word, not on the keyboard', () {
    expect(normalizeAnswer('  Eigentlich   ist '), 'eigentlich ist');
    expect(normalizeAnswer('قبلتُ'), isNot(normalizeAnswer('قبلت')));
  });
}
