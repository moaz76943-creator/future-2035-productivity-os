import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/conversation_simulator.dart';
import 'package:future_os/features/languages/domain/record_access.dart';

/// The simulator must branch, repair, complete and refuse honestly,
/// from the pack alone: no invented line, no other language, and no
/// practice where the material cannot support one.
Rec _dialogue(
  String id, {
  String section = 'travel',
  String sub = 'directions_station',
  String scenarioEn = 'Asking Directions to the Station',
  List<String>? mine,
  List<String>? theirs,
}) {
  final a = mine ?? ['Where is the station, please?', 'Is it far from here?', 'Thank you very much.'];
  final b = theirs ?? ['Go straight, then turn left.', 'About ten minutes on foot.', 'You are welcome.'];
  return {
    'dialogue_id': id,
    'section_main': section,
    'section_sub': sub,
    'title': 'Dialogue $id',
    'scenario_title_en': scenarioEn,
    'cefr': 'A1',
    'roles': [
      {'key': 'a', 'label': 'Traveler'},
      {'key': 'b', 'label': 'Passerby'},
    ],
    'turns': [
      for (var i = 0; i < a.length; i++) ...[
        {'turn_no': i * 2 + 1, 'speaker': 'a', 'text': a[i]},
        if (i < b.length) {'turn_no': i * 2 + 2, 'speaker': 'b', 'text': b[i]},
      ],
    ],
    'key_expressions': ['Excuse me', 'Thank you'],
  };
}

List<Rec> _pack() => [
      _dialogue('D0001'),
      _dialogue('D0002', sub: 'bus_ticket', mine: [
        'One ticket to the city, please.',
        'Does this bus stop at the market?',
        'Here is the money.',
      ]),
      _dialogue('D0003', sub: 'train_ticket', mine: [
        'When does the next train leave?',
        'Which platform is it, please?',
        'A window seat, if possible.',
      ]),
      _dialogue('D0004', section: 'food_shopping', sub: 'buying_bread', mine: [
        'Two loaves of bread, please.',
        'How much is that in total?',
        'That is all, thank you.',
      ]),
    ];

void main() {
  test('choices carry the real line and two borrowed same-language lines', () {
    final pack = _pack();
    final sim = ConversationSim.build(pack.first, pack)!;
    expect(sim.total, 3);
    expect(sim.choices, hasLength(3));
    expect(sim.choices, contains('Where is the station, please?'));
    final borrowed = sim.choices.where((c) => c != 'Where is the station, please?');
    expect(borrowed, hasLength(2));
    // Borrowed lines are learner lines from other dialogues of the
    // same pack, never partner lines and never invented text.
    final learnerLines = {
      for (final r in pack.skip(1))
        for (final t in r.maps('turns'))
          if (t.s('speaker') == 'a') t.s('text'),
    };
    expect(borrowed.every(learnerLines.contains), isTrue);
  });

  test('a wrong choice branches to repair and asks again', () {
    final pack = _pack();
    final sim = ConversationSim.build(pack.first, pack)!;
    final wrong = sim.choices.firstWhere((c) => c != 'Where is the station, please?');
    expect(sim.choose(wrong), SimBranch.repair);
    expect(sim.branches, 1);
    expect(sim.answered, 0);
    expect(sim.repairHint, 'Excuse me');
    expect(sim.choose('Where is the station, please?'), SimBranch.advance);
    expect(sim.firstTry, 0, reason: 'repaired turns are not first-try');
    // The partner answer to the real line is now visible.
    expect(sim.seen.map((l) => l.text), contains('Go straight, then turn left.'));
  });

  test('completing every turn completes, scores and closes the dialogue', () {
    final pack = _pack();
    final sim = ConversationSim.build(pack.first, pack)!;
    expect(sim.choose('Where is the station, please?'), SimBranch.advance);
    expect(sim.choose('Is it far from here?'), SimBranch.advance);
    expect(sim.choose('Thank you very much.'), SimBranch.complete);
    expect(sim.done, isTrue);
    expect(sim.firstTry, 3);
    expect(sim.choices, isEmpty);
    expect(sim.seen.last.text, 'You are welcome.');
    expect(sim.choose('Thank you very much.'), SimBranch.absent);
  });

  test('the same dialogue offers the same choices on every run', () {
    final pack = _pack();
    final first = ConversationSim.build(pack.first, pack)!;
    final second = ConversationSim.build(pack.first, pack)!;
    expect(first.choices, second.choices);
  });

  test('absence is honest where the pack cannot support practice', () {
    final pack = _pack();
    // A pack of one dialogue has nothing to borrow from.
    expect(ConversationSim.build(pack.first, [pack.first]), isNull);
    // One learner turn is not a conversation to practise.
    final thin = _dialogue('D0009', mine: ['Hello.'], theirs: ['Hello.']);
    expect(ConversationSim.build(thin, [...pack, thin]), isNull);
    // An empty turn refuses the whole dialogue rather than skipping it.
    final holed = _dialogue('D0010', mine: ['Hello there.', '', 'Goodbye now.']);
    expect(ConversationSim.build(holed, [...pack, holed]), isNull);
    expect(ConversationSim.usableCount(const []), 0);
  });

  test('romance, alcohol and religious scenarios are refused by metadata', () {
    final pack = _pack();
    for (final (sub, title) in [
      ('dating_someone', 'Dating Someone New'),
      ('ordering_wine', 'Ordering Wine at Dinner'),
      ('church_visit', 'Visiting a Church'),
      ('yoga_class', 'Joining a Yoga Class'),
    ]) {
      final refused = _dialogue('D0100', sub: sub, scenarioEn: title);
      expect(
        ConversationSim.build(refused, [...pack, refused]),
        isNull,
        reason: sub,
      );
    }
    // A whole-token guard: an ordinary scenario is not refused for a
    // substring that merely looks like a refused word.
    final ordinary = _dialogue('D0101', sub: 'barcode_scan', scenarioEn: 'Scanning a Barcode');
    expect(ConversationSim.build(ordinary, [...pack, ordinary]), isNotNull);
  });

  test('next situations branch within the same section only', () {
    final pack = _pack();
    final next = ConversationSim.nextSituations(pack.first, pack);
    expect(next.map((r) => r.s('dialogue_id')), unorderedEquals(['D0002', 'D0003']));
    expect(ConversationSim.usableCount(pack), 4);
  });
}
