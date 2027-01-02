/// What an exercise answer actually proves, and the tile arithmetic behind
/// word order.
///
/// Three outcomes, not two, because two of the five exercise kinds cannot
/// prove a learner wrong. A word-order item has one source sentence, but
/// free word order means a second order is often just as correct: the
/// independent reading behind this file found one in roughly 30 of 42
/// items before the meaning and the fixed first tile were added, and the
/// data says so on every one of the 60,475 items
/// (`on_mismatch: show_source_order_not_proven_wrong`). Error correction is
/// the same shape — a literal match can be accepted automatically, but a
/// different correct phrasing is not a mistake we can detect.
///
/// So a mismatch in those kinds is [ExerciseOutcome.notProvenWrong] until
/// the learner, who can see both texts, says otherwise. Only that button
/// makes it [ExerciseOutcome.wrong]. `ContentSrs.ratingFromExercise` holds
/// the matching exception to "wrong means Again", in one place, so no
/// screen has to remember it.
library;

enum ExerciseOutcome {
  /// Proved right: a chosen option, a matching order, an accepted spelling.
  correct,

  /// Proved wrong. For a self-checked kind this only ever comes from the
  /// learner pressing "I really got it wrong", never from a comparison.
  wrong,

  /// Different from the source, and that is all anyone knows. Not graded,
  /// not scored, not scheduled: the item stays as due as it was.
  notProvenWrong;

  bool get isGraded => this != notProvenWrong;

  /// `(correct, total)` for a session score. An ungraded item adds to
  /// neither, because counting it in the total would quietly take a point
  /// away for an answer nobody proved wrong.
  (int, int) get score => switch (this) {
    correct => (1, 1),
    wrong => (0, 1),
    notProvenWrong => (0, 0),
  };
}

/// Whether this record's mismatch may be called wrong at all.
///
/// The record decides, not the screen. The generator stamps
/// `show_source_order_not_proven_wrong` and
/// `reveal_and_self_check_not_wrong` on the kinds it knows it cannot judge,
/// and a future kind that carries one of those stamps gets the same
/// treatment without a code change here. A kind with no stamp is
/// auto-graded, which is what multiple choice is.
bool selfChecked(String? onMismatch) =>
    onMismatch == 'show_source_order_not_proven_wrong' ||
    onMismatch == 'reveal_and_self_check_not_wrong';

/// The tiles still in the tray.
///
/// [tiles] is the shuffled list as packed, and it contains the fixed first
/// tile. Exactly one occurrence of [fixedFirst] comes out, then one
/// occurrence of each tile the learner has placed. Removing by value
/// everywhere would break real items: in 179 of them the fixed tile occurs
/// again later in the sentence, and 3,781 carry some repeated tile, so
/// `where((t) => t != fixed)` would leave a sentence that cannot be built.
List<String> tileTray({
  required List<String> tiles,
  required String? fixedFirst,
  required List<String> placed,
}) {
  final tray = [...tiles];
  if (fixedFirst != null) tray.remove(fixedFirst); // one occurrence, by design
  for (final t in placed) {
    tray.remove(t);
  }
  return tray;
}

/// The order the learner has built, fixed tile included.
List<String> builtOrder({required String? fixedFirst, required List<String> placed}) => [
  ?fixedFirst,
  ...placed,
];

/// Sequence of texts, never tile identities: two identical tiles are
/// interchangeable, and asking which copy of "der" went where would mark a
/// correct sentence wrong for a distinction the learner cannot see.
bool sameOrder(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// The learner's order as a sentence, for showing beside the source.
///
/// Tiles keep their own internal punctuation and apostrophes, so this only
/// joins them and puts the final mark back. Nothing is corrected on the
/// way: what they compare has to be what they built.
String orderText(List<String> order, String? finalPunctuation) =>
    '${order.join(' ')}${finalPunctuation ?? ''}';

/// A word-order item a session may offer.
///
/// Without a meaning there is nothing to build towards, and a second
/// correct order is more likely, not less. Those items stay in the
/// catalogue, where opening one is the learner's choice, and sessions skip
/// them rather than inventing a meaning the filter refused.
bool sessionReady(Map<String, dynamic> record) {
  if (record['type'] != 'word_order') return true;
  final prompt = record['prompt'];
  return prompt is Map &&
      prompt['meaning'] is String &&
      (prompt['meaning'] as String).trim().isNotEmpty;
}
