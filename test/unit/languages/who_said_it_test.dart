import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/who_said_it.dart';

/// The builder decides fairness; this only proves the screen never invents
/// a question from a pack that cannot support one.
Map<String, dynamic> _record({
  List<Map<String, dynamic>>? roles,
  Map<String, dynamic>? question,
  bool withQuestion = true,
}) => {
  'item_id': 'dlg_ar_D0031',
  'mode': 'dialogue_listening',
  'roles':
      roles ??
      [
        {'key': 'a', 'label': 'الضيف'},
        {'key': 'b', 'label': 'موظف خدمة الضيوف'},
      ],
  'turns': [
    {'speaker': 'a', 'speak_text': 'صباح الخير، عندي حجز.', 'turn_no': 1},
    {
      'speaker': 'b',
      'speak_text': 'غرفتك جاهزة في الطابق الثالث.',
      'turn_no': 2,
    },
    {'speaker': 'a', 'speak_text': 'هل الإفطار مشمول في الحجز؟', 'turn_no': 3},
  ],
  if (withQuestion)
    'who_said_it':
        question ??
        {
          'turn_no': 2,
          'option_keys': ['b', 'a'],
          'evidence': ['جاهزة'],
        },
};

void main() {
  test('a fair turn keeps the builder order and names both people', () {
    final q = whoSaidIt(_record())!;
    expect(q.turnNo, 2);
    expect(q.answerKey, 'b');
    expect(q.options.map((o) => o.label), ['موظف خدمة الضيوف', 'الضيف']);
    expect(q.answerLabel, 'موظف خدمة الضيوف');
  });

  test('a one-character Japanese guest is a person, not a letter', () {
    final q = whoSaidIt(
      _record(
        roles: [
          {'key': 'a', 'label': '客'},
          {'key': 'b', 'label': '係員'},
        ],
      ),
    );
    expect(q, isNotNull);
  });

  test('what cannot be asked cleanly comes back null', () {
    final cases = <String, Map<String, dynamic>>{
      'no field': _record(withQuestion: false),
      'letter label': _record(
        roles: [
          {'key': 'a', 'label': 'a'},
          {'key': 'b', 'label': 'موظف'},
        ],
      ),
      'identical labels': _record(
        roles: [
          {'key': 'a', 'label': 'صديق'},
          {'key': 'b', 'label': 'صديق'},
        ],
      ),
      'turn the pack lost': _record(
        question: {
          'turn_no': 99,
          'option_keys': ['a', 'b'],
        },
      ),
      'one button': _record(
        question: {
          'turn_no': 2,
          'option_keys': ['b'],
        },
      ),
      'same person twice': _record(
        question: {
          'turn_no': 2,
          'option_keys': ['b', 'b'],
        },
      ),
      'stranger on a button': _record(
        question: {
          'turn_no': 2,
          'option_keys': ['b', 'c'],
        },
      ),
    };
    for (final entry in cases.entries) {
      expect(whoSaidIt(entry.value), isNull, reason: entry.key);
    }
  });
}
