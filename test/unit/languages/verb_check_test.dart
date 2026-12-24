import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/verb_check.dart';

/// T13: what a table may say about the cell that was asked for.
///
/// The failure these pin down was quiet. A facet the current content
/// no longer held fell through to the first askable cell, so the
/// learner answered one cell, the schedule stored evidence about
/// another, and the cell that was really due stayed due with nothing
/// anywhere explaining it.
void main() {
  Map<String, dynamic> table({bool past = true, bool pastForm = true}) => {
    'verb_id': 'V1',
    'base_form': 'akzeptieren',
    'columns': [
      {'key': 'present', 'label_ar': 'المضارع', 'label_en': 'Present'},
      if (past) {'key': 'past', 'label_ar': 'الماضي', 'label_en': 'Past'},
    ],
    'cells': [
      {'column': 'present', 'person': '1sg', 'pronoun': 'ich', 'form': 'akzeptiere'},
      {'column': 'present', 'person': '2sg', 'pronoun': 'du', 'form': 'akzeptierst'},
      {'column': 'present', 'person': '3sg', 'pronoun': 'er', 'form': 'akzeptiert'},
      {'column': 'present', 'person': '1pl', 'pronoun': 'wir', 'form': 'akzeptieren'},
      if (past)
        {
          'column': 'past',
          'person': '1sg',
          'pronoun': 'ich',
          // An explained absence carries no form at all, which is how
          // most missing cells actually look in the packs.
          if (pastForm) 'form': 'akzeptierte',
        },
    ],
  };

  test('T13: a column a content update removed is missing, not the first cell', () {
    final check = verbCheck(table(past: false), 'past|1sg', backCode: 'en');
    expect(check, isA<VerbCheckMissing>());
    expect((check as VerbCheckMissing).facet, 'past|1sg');
  });

  test('T13: a cell that became an explained absence is missing too', () {
    expect(verbCheck(table(pastForm: false), 'past|1sg', backCode: 'en'), isA<VerbCheckMissing>());
  });

  test('T13: an empty target is still a new verb, and starts where the table starts', () {
    final check = verbCheck(table(past: false), '', backCode: 'en');
    expect(check, isA<VerbCheckReady>());
    expect((check as VerbCheckReady).question.facet, 'present|1sg');
  });

  test('the cell that was scheduled is the cell that is asked and recorded', () {
    final check = verbCheck(table(), 'past|1sg', backCode: 'en');
    expect(check, isA<VerbCheckReady>());
    final q = (check as VerbCheckReady).question;
    expect(q.facet, 'past|1sg');
    expect(q.answer, 'akzeptierte');
  });

  test('a table with no forms at all separates missing from nothing to ask', () {
    final empty = <String, dynamic>{'verb_id': 'V2', 'columns': <dynamic>[], 'cells': <dynamic>[]};
    expect(verbCheck(empty, 'present|1sg', backCode: 'en'), isA<VerbCheckMissing>());
    expect(verbCheck(empty, '', backCode: 'en'), isA<VerbCheckNone>());
  });

  test('a verb whose forms do not differ is none, never missing', () {
    final flat = <String, dynamic>{
      'verb_id': 'V3',
      'base_form': '接受',
      'columns': [
        {'key': 'present', 'label_en': 'Present'},
      ],
      'cells': [
        {'column': 'present', 'person': '1sg', 'pronoun': '我', 'form': '接受'},
        {'column': 'present', 'person': '2sg', 'pronoun': '你', 'form': '接受'},
      ],
    };
    // The scheduled cell is right there. The data just cannot support
    // a question about it, and the two facts must not share a state:
    // one is read and marked done, the other is explained and left due.
    expect(verbCheck(flat, 'present|1sg', backCode: 'en'), isA<VerbCheckNone>());
    expect(verbCheck(flat, '', backCode: 'en'), isA<VerbCheckNone>());
  });
}
