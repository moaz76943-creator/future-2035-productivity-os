// The selection fix, split out when pacing_policies.dart passed the
// 400-line rule; the policy constant and its guard stay there.

part of 'pacing_policies.dart';

/// The three ways this planner's selection had drifted from the model, found
/// by running 162 shared cases through both planners rather than by reading
/// either one. They are not three of a kind, and the difference matters.
///
/// The gap counter is a defect, and the serious one. `_take` makes every
/// fifth item a gap from below the entry point, but it counted from the
/// start of each lesson, while a rotating section takes one item a day at
/// most lengths and never more than three. The fifth item of a lesson that
/// picks one does not exist, so an A2, B1 or B2 entrant was offered no gap
/// at all in any rotating section until its main pool ran dry — verbs and
/// grammar included — and none in conversations or graded texts at any
/// length, because exposure is capped at one item by design. Nothing tested
/// the entrant, so those gaps were the only thing standing in for what they
/// had not been shown, and the planner was silently assuming it all known.
///
/// The cost tie in the trim is a defect too, a smaller one. When everything
/// is down to one item the planner drops the most expensive, and `>=` made
/// a tie go to the last section in the day's order. Sentences and idioms
/// both cost 40 seconds, so the tie dropped the idioms, which come round
/// once a week, and kept the sentences, which are back tomorrow.
///
/// Rounding is neither. Dart rounds a half away from zero and Python rounds
/// it to even, and no learner is better served by one than the other; the
/// defect was leaving a product number to whichever language happened to be
/// running. A cap of 25 gives a rotating section 2.5, so the app took three
/// where every simulation that priced these policies took two, and the trim
/// then took the difference out of the words. Half to even is not truer, it
/// is simply the mix that was measured, and a model that does not describe
/// the app is how the next decision gets priced on the wrong planner.
abstract final class SelectionFix {
  /// Items already presented in [section]: the cross-day gap counter.
  ///
  /// No new state, and nothing stored. The count comes from the review
  /// states the planner already holds, exactly as the model derives it, so
  /// it survives a restart, a restore and a device change, and it only
  /// advances for items the learner was actually given. A gap the trim
  /// dropped on a busy day therefore comes round again on the section's
  /// next day instead of being spent on a lesson nobody saw. Suspended and
  /// hand-opened items count, because the learner has met them either way,
  /// and facets of one item count once, because [seen] is keyed by item.
  static int presentedIn(Set<String> seen, String section) =>
      seen.where((k) => k.startsWith('$section|')).length;

  /// A section's share of the cap, rounded the measured way when [on].
  ///
  /// Written out rather than reached for through a library, because the
  /// boundary is the whole point: 0.30/3 is a hair under a tenth in binary,
  /// so a cap of five gives 0.49999999999999994 and both planners must call
  /// that zero, while a cap of 25 gives exactly 2.5 and they must agree it
  /// is two. Comparing the fraction to a half does both, where adding a
  /// half and flooring would round the first one up.
  static int roundedShare(double share, {required bool on}) {
    if (!on) return share.round();
    final floor = share.floor();
    final fraction = share - floor;
    if (fraction < 0.5) return floor;
    if (fraction > 0.5) return floor + 1;
    return floor.isEven ? floor : floor + 1;
  }

  /// Whether a tied cost in the trim should replace the section already
  /// chosen to lose an item.
  ///
  /// Sections arrive core first and rotation after, so refusing the tie
  /// keeps the loss on the section that returns soonest. The shipped `>=`
  /// is kept verbatim under 'current', because a fingerprint of lessons
  /// learners are being given today is only worth having if 'current' is
  /// the old code and not a tidied version of it.
  static bool dearer(int cost, int chosen, {required bool on}) =>
      on ? cost > chosen : cost >= chosen;
}

