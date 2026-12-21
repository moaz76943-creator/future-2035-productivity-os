import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/lesson_check.dart';
import 'package:future_os/features/languages/domain/verb_check.dart';
import 'package:future_os/features/languages/domain/verb_cell_display.dart';

/// The verb display contract, on cells copied from the real tables.
///
/// Both directions matter. A rule that only refused the Tamil inanimate
/// form under "I" would also strip the heading from every Korean topic
/// particle and every Japanese は, which is most of two languages, so the
/// clean witnesses here are as load-bearing as the defects.

/// The question, where the table had one. Local to the test on purpose:
/// production code has to name all three states, and a shared
/// "question or null" would let a screen forget the missing one again.
VerbQuestion? _q(VerbCheck check) => switch (check) {
  VerbCheckReady(:final question) => question,
  _ => null,
};

void main() {
  Map<String, dynamic> cell(
    String? pronoun,
    String? form,
    String? phrase, {
    String column = 'present',
    String? reason,
  }) => {
    'column': column,
    'person': '1sg',
    'pronoun': pronoun,
    'form': form,
    'full_phrase': phrase,
    'null_reason': reason,
  };

  group('the phrase has replaced the pronoun', () {
    test('a Tamil defective verb shows its phrase alone', () {
      final d = verbCellDisplay(
        cell('நான்', 'கூறுகளைக் கொண்டிருக்கிறது', 'இது கூறுகளைக் கொண்டிருக்கிறது'),
      );
      expect(d.pronoun, isNull);
      expect(d.text, 'இது கூறுகளைக் கொண்டிருக்கிறது');
      expect(d.askable, isFalse);
    });

    test('dative owners and clitics are not nominative headings', () {
      for (final c in [
        cell('నేను', 'ఉంది', 'నాకు ఉంది'), // Telugu have
        cell('es', 'ir', 'man ir'), // Latvian have
        cell('ako', 'gidawat', 'gidawat nako', column: 'completed'), // Cebuano
        cell('હું', 'સ્વીકાર કર્યો', 'મેં સ્વીકાર કર્યો', column: 'past'), // Gujarati ergative
        cell('on', 'stojí', 'to stojí'), // Czech cost
      ]) {
        expect(verbCellDisplay(c).pronoun, isNull, reason: '$c');
        expect(verbCellDisplay(c).askable, isFalse, reason: '$c');
      }
    });

    test('an impersonal bare form gets no invented subject', () {
      final d = verbCellDisplay(cell('ನಾನು', 'ಇದು ಒಳಗೊಂಡಿದೆ', 'ಇದು ಒಳಗೊಂಡಿದೆ'));
      expect(d.pronoun, isNull);
      expect(d.askable, isFalse);
    });
  });

  group('the heading is honest and stays', () {
    test('particles, elision, clitic order and verb-first order all pass', () {
      for (final c in [
        cell('나', '받아들여요', '나는 받아들여요', column: 'present_polite'),
        cell('私', '受け入れます', '私は受け入れます', column: 'present_polite'),
        cell('मैं', 'स्वीकार किया', 'मैंने स्वीकार किया', column: 'past'),
        cell('je', 'accepte', "j'accepte"),
        cell('je', 'ai accepté', "j'ai accepté", column: 'perfect'),
        cell('já', 'přizpůsobuji se', 'já se přizpůsobuji'),
        cell('ako', 'tumanggap', 'tumanggap ako', column: 'completed'),
        cell(
          'kamo',
          'nagdesinyo sa estruktura',
          'nagdesinyo kamo sa estruktura',
          column: 'completed',
        ),
        cell('我', '接受', '我接受'),
        cell('tu', 'accepta', 'tu, accepta', column: 'imperative'),
      ]) {
        expect(verbCellDisplay(c).pronoun, isNotNull, reason: '$c');
        expect(verbCellDisplay(c).askable, isTrue, reason: '$c');
      }
    });

    test('a bare imperative keeps its person label', () {
      final d = verbCellDisplay(cell('du', 'akzeptier', 'Akzeptier!', column: 'imperative'));
      expect(d.pronoun, 'du');
      expect(d.text, 'akzeptier');
      expect(d.askable, isTrue);
    });
  });

  group('absence with a stated reason', () {
    test('a Korean polite addressee shows the bare phrase and why', () {
      final d = verbCellDisplay(
        cell(null, '받아들여요', '받아들여요', column: 'present_polite', reason: 'لا ضمير مخاطب مهذب'),
      );
      expect(d.pronoun, isNull);
      expect(d.text, '받아들여요');
      expect(d.reason, 'لا ضمير مخاطب مهذب');
      expect(d.askable, isFalse);
    });

    test('a missing form keeps its pronoun and its reason', () {
      final d = verbCellDisplay(
        cell('நான்', null, null, column: 'imperative', reason: 'الأمر للمخاطب فقط في التاميلية'),
      );
      expect(d.text, isEmpty);
      expect(d.reason, contains('الأمر'));
      expect(d.askable, isFalse);
    });
  });

  group('the encoding of a mark is not a second pronoun', () {
    // Measured 2026-12-19 over the 29,103 cells carrying a mark: none
    // mixes encodings today, but Belarusian holds 148 cells in U+2019
    // beside 94 in U+0027, and re-encoding one field of those real cells
    // flipped 10,390 decisions before this fold. The witnesses are real
    // cells with one field re-encoded, which is what an edit by another
    // tool, or a unification batch that misses full_phrase, would do.
    test('a phrase re-encoded by another tool still proves its form', () {
      final d = verbCellDisplay(cell('я', "п'ю", 'я п’ю'), lang: 'be');
      expect(d.pronoun, 'я');
      expect(d.text, "п'ю", reason: 'printed text keeps the record spelling');
      expect(d.askable, isTrue);
    });

    test('French elision does not depend on which encoding French settles on', () {
      // The elision rules named U+0027 and U+2019 by hand, and 4,752 real
      // French cells rode on French never using a third.
      for (final phrase in ["j'accepte", 'j’accepte', 'jʼaccepte', 'j‘accepte', 'j`accepte']) {
        final d = verbCellDisplay(cell('je', 'accepte', phrase), lang: 'fr');
        expect(d.pronoun, 'je', reason: phrase);
        expect(d.askable, isTrue, reason: phrase);
      }
    });

    test('the mark itself still counts, and Uzbek keeps its two apart', () {
      // Dropping the mark makes another word, so it proves nothing.
      expect(verbCellDisplay(cell('я', "п'ю", 'я пю'), lang: 'be').askable, isFalse);
      final uz = verbCellDisplay(
        cell('men', 'rozi boʻlaman', "men rozi bo'laman", column: 'aorist'),
        lang: 'uz',
      );
      expect(uz.askable, isTrue);
      expect(uz.text, 'rozi boʻlaman');
    });
  });

  group('verbCheck respects the contract', () {
    final table = <String, dynamic>{
      'verb_id': 'V0116',
      'base_form': 'būt',
      'columns': [
        {'key': 'present', 'label_ar': 'الحاضر', 'label_en': 'Present'},
        {'key': 'past', 'label_ar': 'الماضي', 'label_en': 'Past'},
      ],
      'cells': [
        {
          'column': 'present',
          'person': '1sg',
          'pronoun': 'es',
          'form': 'esmu',
          'full_phrase': 'es esmu',
        },
        {
          'column': 'present',
          'person': '2sg',
          'pronoun': 'tu',
          'form': 'esi',
          'full_phrase': 'tu esi',
        },
        {
          'column': 'present',
          'person': '3sg.m',
          'pronoun': 'viņš',
          'form': 'ir',
          'full_phrase': 'viņam ir',
        },
        {
          'column': 'past',
          'person': '1sg',
          'pronoun': 'es',
          'form': 'biju',
          'full_phrase': 'es biju',
        },
        {
          'column': 'past',
          'person': '2sg',
          'pronoun': 'tu',
          'form': 'biji',
          'full_phrase': 'tu biji',
        },
      ],
    };

    test('a scheduled cell the phrase contradicts gets no question', () {
      expect(verbCheck(table, 'present|3sg.m', backCode: 'ar'), isA<VerbCheckNone>());
    });

    test('its form does not sneak back in as a wrong option', () {
      final c = _q(verbCheck(table, 'present|1sg', backCode: 'ar'));
      expect(c?.answer, 'esmu');
      expect(c?.options, isNot(contains('ir')));
    });

    test('a clitic table is asked by column, never by a replaced pronoun', () {
      final filipino = <String, dynamic>{
        'verb_id': 'V0002',
        'base_form': 'iangkop',
        'columns': [
          {'key': 'completed', 'label_ar': 'المكتمل', 'label_en': 'Completed'},
          {'key': 'ongoing', 'label_ar': 'الجار', 'label_en': 'Ongoing'},
          {'key': 'contemplated', 'label_ar': 'المزمع', 'label_en': 'Contemplated'},
        ],
        'cells': [
          {'column': 'completed', 'person': '1sg', 'pronoun': 'ako', 'form': 'iniangkop', 'full_phrase': 'iniangkop ko'},
          {'column': 'completed', 'person': '2sg', 'pronoun': 'ikaw', 'form': 'iniangkop', 'full_phrase': 'iniangkop mo'},
          {'column': 'ongoing', 'person': '1sg', 'pronoun': 'ako', 'form': 'iniaangkop', 'full_phrase': 'iniaangkop ko'},
          {'column': 'contemplated', 'person': '1sg', 'pronoun': 'ako', 'form': 'iaangkop', 'full_phrase': 'iaangkop ko'},
        ],
      };
      final c = _q(verbCheck(filipino, 'completed|1sg', backCode: 'ar'));
      expect(c?.answer, 'iniangkop');
      expect(c?.prompt, isNot(contains('ako')));
      expect(c?.prompt, contains('المكتمل'));
    });

    test('an unknown facet is missing, however askable the rest of the table is', () {
      expect(verbCheck(table, 'gone|9sg', backCode: 'en'), isA<VerbCheckMissing>());
    });
  });
}
