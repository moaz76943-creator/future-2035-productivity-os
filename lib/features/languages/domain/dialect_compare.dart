/// Two varieties out of one measured family file, and only what the data
/// actually measured.
///
/// Every row already differs — the builder kept 19,799 sentences that do
/// and left the agreeing majority out of the file — so this code never has
/// to decide whether a difference exists. What it must not do is upgrade
/// the evidence on its way to the screen:
///
/// * `teachable: false` rows stay out. A template artifact (`O senhor/a
///   senhora` on both sides, 158 Portuguese rows the checker caught) or a
///   pure rephrasing is not a difference between varieties, and the flag is
///   the builder's judgement after its fixes, not a hint.
/// * A diff the data calls rephrasing or punctuation is not shown as a
///   difference either. Its own explanation says it is not a difference of
///   language; printing it beside real ones would contradict the file.
/// * `fragment_not_word_pair` fragments stay out of the chips. Chinese
///   lexical fragments are cut automatically and may slice a word boundary,
///   so `所 → 棟` presented as a word pair would claim an alignment nobody
///   made. Both sentences are still there, whole, which is what the data
///   asks the learner to read.
/// * Diffs are measured against the family's base (`en->en_GB`). Comparing
///   British with Australian has no measured diff list, so the screen shows
///   the two sentences and no chips rather than borrowing the base's.
library;

import 'record_access.dart';

/// Categories worth showing as a difference. The rest are in the file so a
/// reviewer can see why a row was kept, not so a learner can study them.
const teachableDiffCategories = {'lexical', 'spelling', 'grammar', 'script', 'local_reality'};

class DialectDiff {
  const DialectDiff({this.from, this.to, this.explanationAr});

  /// Null on one side for a script row, which has no fragments at all:
  /// Gurmukhi against Shahmukhi cannot be aligned word by word without the
  /// written pronunciation this app refuses.
  final String? from;
  final String? to;

  /// Arabic only, because that is what exists. The screen shows it to a
  /// learner whose meaning language is Arabic and does not machine-translate
  /// it for anyone else.
  final String? explanationAr;

  bool get hasFragments => from != null || to != null;
}

class DialectRow {
  const DialectRow({
    required this.id,
    required this.level,
    required this.a,
    required this.b,
    required this.diffs,
    required this.diffsReversed,
  });

  final String id;
  final String? level;

  /// The sentence in the learner's variety, then in the other one.
  final String a;
  final String b;
  final List<DialectDiff> diffs;

  /// True when the measured diffs run from the other variety to this one.
  /// The screen puts the learner's fragment first either way, which it can
  /// only do honestly because this says which side each fragment is.
  final bool diffsReversed;
}

/// The teachable rows where [mine] and [other] really differ, in file order.
///
/// A row one side lacks is a gap in our data, not dialectology, and a row
/// where these two agree is left out even when a third variety differs —
/// English families carry eight texts, and most pairs agree on most rows.
List<DialectRow> dialectRows(List<Rec> records, String mine, String other) {
  final out = <DialectRow>[];
  for (final r in records) {
    if (r['teachable'] != true || r['has_artifact'] == true) continue;
    final texts = r.nested('texts');
    final a = texts?.s(mine);
    final b = texts?.s(other);
    if (a == null || b == null || a == b) continue;
    final diffs = r.nested('diffs') ?? const <String, dynamic>{};
    final forward = diffs.maps('$mine->$other');
    final measured = forward.isNotEmpty ? forward : diffs.maps('$other->$mine');
    out.add(
      DialectRow(
        id: r.s('id') ?? '',
        level: r.s('level'),
        a: a,
        b: b,
        diffsReversed: forward.isEmpty && measured.isNotEmpty,
        diffs: [
          for (final d in measured)
            if (teachableDiffCategories.contains(d.s('category')) &&
                d['fragment_not_word_pair'] != true)
              DialectDiff(from: d.s('from'), to: d.s('to'), explanationAr: d.s('explanation_ar')),
        ],
      ),
    );
  }
  return out;
}

/// Levels present in [rows], in CEFR order rather than file order.
List<String> dialectLevels(List<DialectRow> rows) {
  const order = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  final present = {for (final r in rows) ?r.level};
  return [
    for (final l in order)
      if (present.contains(l)) l,
  ];
}
