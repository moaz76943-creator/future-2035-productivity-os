/// The graded question a dialogue can honestly support, or nothing.
///
/// The builder chose the turn, because fairness needs the whole language's
/// dialogues: one voice speaks both sides, so the turn itself has to carry
/// evidence of its speaker, and a "yes, thank you" never does. This file
/// only refuses what it cannot ask cleanly. A pack built before the field
/// shipped, a dialogue with no fair turn, identical labels for two people,
/// a letter standing in for a name, or a turn the pack no longer holds all
/// come back null, and the body stays plain listening rather than inventing
/// a question from whatever survived.
library;

import 'record_access.dart';

/// One turn to hear again, and the two people it could belong to.
class WhoSaidIt {
  const WhoSaidIt({
    required this.turnNo,
    required this.text,
    required this.options,
    required this.answerKey,
  });

  final int turnNo;

  /// Spoken, never shown before the answer: printed, it would turn a
  /// listening question into a reading one.
  final String text;

  /// `(key, label)` in the builder's order, which balances where the
  /// correct button sits across a language. The key never reaches the
  /// screen; the label is the person.
  final List<({String key, String label})> options;
  final String answerKey;

  String get answerLabel => options.firstWhere((o) => o.key == answerKey).label;
}

WhoSaidIt? whoSaidIt(Rec record) {
  // Not record.map(...): Map.map is an instance member and always wins
  // over the RecordAccess extension, so that call does not compile. The
  // merge line renames the extension nested(); reading the field directly
  // compiles on both lines.
  final raw = record['who_said_it'];
  final q = raw is Map ? raw.cast<String, dynamic>() : null;
  if (q == null) return null;
  final roles = <String, String>{};
  for (final r in record.maps('roles')) {
    final key = r.s('key');
    final label = r.s('label')?.trim();
    if (key == null || label == null || label.isEmpty) return null;
    // An a/b letter is a key that escaped, not a person. Length alone
    // proves nothing: the Japanese guest is one character, 客.
    if ({'a', 'b'}.contains(label.toLowerCase())) return null;
    if (roles.containsKey(key)) return null;
    roles[key] = label;
  }
  if (roles.length != 2 || roles.values.toSet().length != 2) return null;

  final turnNo = q.i('turn_no');
  final turn = record
      .maps('turns')
      .where((t) => t.i('turn_no') == turnNo)
      .firstOrNull;
  final speaker = turn?.s('speaker');
  final text = turn?.s('speak_text');
  if (turnNo == null || speaker == null || text == null) return null;
  if (!roles.containsKey(speaker)) return null;

  final keys = q.strings('option_keys');
  // Exactly the two people, once each. Anything else is a builder bug, and
  // guessing an order here would also lose the position balance.
  if (keys.length != 2 || keys.toSet().length != 2) return null;
  if (!keys.every(roles.containsKey)) return null;

  return WhoSaidIt(
    turnNo: turnNo,
    text: text,
    options: [for (final k in keys) (key: k, label: roles[k]!)],
    answerKey: speaker,
  );
}
