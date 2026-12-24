import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/content_links.dart';
import 'package:future_os/features/languages/domain/record_access.dart';

/// A verb page against a grammar section that may not be on the phone.
///
/// The link runs from the card to the verb, so the page turns the section
/// around and asks by verb id. The cases that matter are the absences: a
/// section nobody downloaded must answer exactly as a verb no card names,
/// because the screen renders an empty list as nothing at all — no
/// heading, no apology, and no download offered behind a verb tap. The
/// shapes below mirror the measured data of 2026-12-20, where the Italian
/// spelling card names 219 verbs once each and Arabic كتب is named by
/// seventeen cards, so membership and example links share these rules.
void main() {
  final grammar = <Rec>[
    {
      'card_id': 'GR-it-G04.1',
      'axis_id': 'G04.1',
      'title_target': 'Presente regolare',
      'verb_ids': ['V0001'],
    },
    {
      'card_id': 'GR-it-G13.3',
      'axis_id': 'G13.3',
      'title_target': 'Ortografia dei verbi: cerchi, paghi, cominci, invii',
      'title_ar': 'تغيّرات إملائية',
      'verb_ids': ['V0004', 'V0018', 'V0001'],
    },
    {
      'card_id': 'GR-it-G13.5',
      'axis_id': 'G13.5',
      'title_ar': 'بطاقة بلا أفعال',
      'verb_ids': <String>[],
    },
  ];

  List<String?> axes(List<Rec> cards) => [for (final c in cards) c.s('axis_id')];

  group('verbGrammar', () {
    test('a member verb meets its cards in section order', () {
      expect(axes(verbGrammar('V0001', grammar)), ['G04.1', 'G13.3']);
      expect(axes(verbGrammar('V0004', grammar)), ['G13.3']);
    });

    test('no grammar section is no link, exactly as an unnamed verb is', () {
      expect(verbGrammar('V0004', null), isEmpty);
      expect(verbGrammar('V0004', const []), isEmpty);
      expect(verbGrammar('V9999', grammar), isEmpty);
      expect(verbGrammar('', grammar), isEmpty);
    });

    test('a pack built before the field existed links nothing', () {
      final old = <Rec>[
        {'card_id': 'GR-it-G13.3', 'axis_id': 'G13.3', 'title_target': 'Ortografia'},
        {
          'card_id': 'GR-it-G04.1',
          'axis_id': 'G04.1',
          'title_target': 'Presente',
          'verb_ids': 'V0004',
        },
        {
          'card_id': 'GR-it-G04.3',
          'axis_id': 'G04.3',
          'title_target': 'Futuro',
          'verb_ids': [42, null, ''],
        },
      ];
      expect(verbGrammar('V0004', old), isEmpty);
    });

    test('a dead reference indexes a verb no page can open, and no other', () {
      // The builder strips these at build time; a pack built before that
      // guard still carries one, and it must not leak onto a neighbour.
      final stale = <Rec>[
        {
          'card_id': 'GR-de-G13.3',
          'axis_id': 'G13.3',
          'title_target': 'Rechtschreibung',
          'verb_ids': ['V0302', 'V0004'],
        },
      ];
      expect(axes(verbGrammar('V0004', stale)), ['G13.3']);
      expect(grammarCardsByVerb(stale).keys, containsAll(['V0302', 'V0004']));
      expect(verbGrammar('V0005', stale), isEmpty);
    });

    test('a verb repeated inside one card is one row, not two', () {
      final doubled = <Rec>[
        {
          'card_id': 'GR-it-G13.3',
          'axis_id': 'G13.3',
          'title_target': 'Ortografia',
          'verb_ids': ['V0004', 'V0004', 'V0004'],
        },
      ];
      expect(verbGrammar('V0004', doubled), hasLength(1));
    });

    test('a second card claiming a given axis is ignored whole', () {
      final clash = <Rec>[
        ...grammar,
        {
          'card_id': 'GR-it-G13.3-copy',
          'axis_id': 'G13.3',
          'title_target': 'Copia',
          'verb_ids': ['V0004', 'V0777'],
        },
      ];
      expect(verbGrammar('V0004', clash), hasLength(1));
      expect(verbGrammar('V0004', clash).single.s('card_id'), 'GR-it-G13.3');
      expect(verbGrammar('V0777', clash), isEmpty);
    });

    test('held and untitled cards stay off the screen through this path too', () {
      final guarded = <Rec>[
        {
          'card_id': 'GR-it-G01.1',
          'axis_id': 'G01.1',
          'title_target': 'Bloccata',
          'status': 'blocked_religious',
          'verb_ids': ['V0004'],
        },
        {
          'card_id': 'GR-it-G01.2',
          'axis_id': 'G01.2',
          'title_target': 'In attesa',
          'status': 'hold_review',
          'verb_ids': ['V0004'],
        },
        {
          'card_id': 'GR-it-G01.3',
          'axis_id': 'G01.3',
          'title_target': '  ',
          'verb_ids': ['V0004'],
        },
        {
          'card_id': 'GR-it-G01.4',
          'title_target': 'Senza asse',
          'verb_ids': ['V0004'],
        },
        {
          'card_id': 'GR-it-G01.5',
          'axis_id': 'G01.5',
          'title_en': 'No grammatical gender',
          'applicability': 'not_applicable',
          'verb_ids': ['V0004'],
        },
      ];
      // Not applicable is a real card explaining an absence, so it stays,
      // exactly as it stays in the grammar section's own list.
      expect(axes(verbGrammar('V0004', guarded)), ['G01.5']);
    });

    test('an untitled first claimant does not bury a titled second card', () {
      final buried = <Rec>[
        {
          'card_id': 'GR-it-G13.3',
          'axis_id': 'G13.3',
          'verb_ids': ['V0004'],
        },
        {
          'card_id': 'GR-it-G13.3-b',
          'axis_id': 'G13.3',
          'title_target': 'Ortografia',
          'verb_ids': ['V0004'],
        },
      ];
      expect(axes(verbGrammar('V0004', buried)), ['G13.3']);
    });

    test('seventeen cards for one verb all stand, with no cap invented', () {
      final exemplar = <Rec>[
        for (var i = 1; i <= 17; i++)
          {
            'card_id': 'GR-ar-G${i.toString().padLeft(2, '0')}.1',
            'axis_id': 'G${i.toString().padLeft(2, '0')}.1',
            'title_ar': 'قاعدة $i',
            'verb_ids': ['V0257'],
          },
      ];
      expect(verbGrammar('V0257', exemplar), hasLength(17));
    });
  });
}
