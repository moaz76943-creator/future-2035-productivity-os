// The pacing decisions in one place, the review-load fix, and the
// selection fix the parity run against the model exposed.
//
// PACING_FIXES.md and PACING_STARVED_SECTIONS.md measured four defects in the
// Python model and left every trade-off to Omran. On 2026-12-23 he took the
// ported bundle, so reviewLoad, selectionParity, verbDose and the leech
// treatment ship as 'recommended' together, the only combination the guards
// below accept; 'current' stays as the old planner the tests can still price.
// They live together because the alternative is already on record: copies of
// this logic in a staging tree drifted across 27 files, and constants nobody
// can see side by side are how a future operator flips half a fix blind.
//
// The review-load fix, the selection fix and the verb dose are ported here.
// Grammar cadence, exposure cadence and the near previous stage are named,
// guarded, and honestly not implemented in Dart yet; setting any of them to
// 'recommended' throws by name rather than quietly doing nothing, because a
// constant that looks flipped and changes no lesson is worse than one that
// refuses. Whoever ports one removes its refusal in the same change.
//
// There is no levelSuggestionPolicy here, and that absence is a decision,
// not a debt. Omran cancelled the placement test on 2026-12-18 and the
// learner picks their own level; the staging constant's recommended form
// (core_level_suggestion in the model) proposes ready_for_B1 or consider_A1
// from 7/28-day accuracy and FSRS mastery, which is a measurement of the
// learner's ability wearing a card's clothes, however gently its comments
// denied testing anyone. It was not ported, and nobody should revive it as
// unfinished work. What remains shipped is the older DailyPath.
// levelSuggestion card, which reads the same accuracy; removing a surface
// learners can see is Omran's call, named in the program's report rather
// than smuggled into a pacing port. Everything below only changes how a
// day the learner chose is divided, nothing gates content, and no FSRS card
// is touched.

import 'content_srs.dart';
import 'leech_treatment.dart';

part 'pacing_verb_dose.dart';

/// One grammar axis per 45 presented items, reserved before reviews are
/// budgeted. Measured in the model, not yet ported to this planner.
const grammarRotationPolicy = 'current';

/// The review-load fix ported below, shipped 'recommended' by Omran's
/// 2026-12-23 decision: prevention first, scaled thresholds, a small floor
/// of new material on backlog days, leeches set aside with their surface.
const reviewLoadPolicy = 'recommended';

/// A conversation per 60 presented items and a graded text per 120. Measured
/// in the model, not yet ported, and never to be flipped on its own — see the
/// guard in [PacingPolicies.checked] for the number that earned that rule.
const exposureRotationPolicy = 'current';

/// The word stage just behind stays in the main queue for a promoted learner.
/// Measured in the model, not yet ported; it needs the catalog passed whole.
const previousStagePolicy = 'current';

/// The gap counter runs across days, shares round the way the measured model
/// rounds them, and a cost tie in the trim drops the section that returns
/// tomorrow rather than the one that returns next week. See [SelectionFix].
///
/// This one is a defect fix rather than a product trade-off. It ships as
/// 'recommended' by Omran's 2026-12-23 decision, taken with the price in
/// front of him, and the verb dose below may not ship without it.
const selectionParityPolicy = 'recommended';

/// The verb dose from VERB_DOSE.md, shipped 'recommended' by Omran's
/// 2026-12-23 decision. It protects the rotation verb from the trim, gives
/// 15 minutes and up one new verb a day inside the same cap and minutes, and
/// takes every second verb as a gap above A1. See [VerbDose].
const verbDosePolicy = 'recommended';

/// The policies as one value, so tests can price a combination without
/// flipping a shipped constant and the app never passes anything at all.
class PacingPolicies {
  const PacingPolicies({
    this.grammar = grammarRotationPolicy,
    this.reviewLoad = reviewLoadPolicy,
    this.exposure = exposureRotationPolicy,
    this.previousStage = previousStagePolicy,
    this.selection = selectionParityPolicy,
    this.verbDose = verbDosePolicy,
  });

  final String grammar;
  final String reviewLoad;
  final String exposure;
  final String previousStage;
  final String selection;
  final String verbDose;

  static bool _on(String policy, String name) {
    if (policy == 'current') return false;
    if (policy != 'recommended') {
      throw ArgumentError.value(policy, name, 'unknown pacing policy');
    }
    return true;
  }

  bool get reviewLoadOn => _on(reviewLoad, 'reviewLoadPolicy');

  bool get selectionOn => _on(selection, 'selectionParityPolicy');

  bool get verbDoseOn => _on(verbDose, 'verbDosePolicy');

  /// The conditions the measurements attached to flipping, as code.
  ///
  /// A written rule protects nobody a year later, when the person flipping a
  /// constant has the constant in front of them and not the report. Each
  /// refusal therefore carries its name and the measured reason, and the
  /// planner calls this before it plans anything.
  void checked({required String leechPolicy}) {
    final exposureOn = _on(exposure, 'exposureRotationPolicy');
    final loadOn = reviewLoadOn;
    // Validated, deliberately not guarded. A gap item replaces a main item
    // of the same section, so the day carries the same number of items at
    // the same cost, and the selection fix neither needs the review-load
    // fix nor weakens it. It may flip on its own or in the same flip; what
    // it may not do is excuse either refusal below, and it does not.
    final selectionIsOn = selectionOn;
    if (verbDoseOn && !selectionIsOn) {
      // The model's gap counter always ran across days, so the dose was
      // never measured without it. Under the shipped per-lesson counter a
      // one-verb quota is always item one, never item two, so the gap half
      // of the dose could not fire at all for the entrants it exists for.
      throw StateError(
        'verb_dose_without_selection_parity: the verb dose may only flip '
        'with the cross-day gap counter, because a one-verb quota never '
        'reaches a second item inside one lesson',
      );
    }
    if (exposureOn && !loadOn) {
      // The explicit condition in PACING_STARVED_SECTIONS.md. Exposure items
      // return at 60-90 seconds a review, about three times their own
      // presentation time over two years, and without the review-load fix
      // that recurring load is not paid but carried: a 10-minute learner's
      // reviews-only days went from 104 to 243, and even the rarer cadence
      // took them to 213. Half this fix is worse than none of it.
      throw StateError(
        'exposure_without_review_load: the exposure cadence may only flip '
        'with or after the review-load fix, because on its own it took a '
        '10-minute learner from 104 to 243 reviews-only days in the model',
      );
    }
    if (loadOn && !leechSurfaceOn(leechPolicy)) {
      // The fix was measured as four parts together, and one of them is
      // setting leeches aside. Without their treatment surface that is the
      // silent abandonment PACING_FIXES.md made a condition rather than a
      // footnote: 1,099 of 1,587 items set aside in the model and nothing in
      // the app that would ever show them again.
      throw StateError(
        'review_load_without_leech_surface: the review-load fix sets leeches '
        'aside, so it may only flip together with the surface that shows '
        'them and offers the way back',
      );
    }
    if (_on(grammar, 'grammarRotationPolicy')) {
      throw UnsupportedError(
        'grammar_rotation_not_ported: measured in the Python model, not yet '
        'in this planner, so flipping it would change no lesson',
      );
    }
    if (exposureOn) {
      throw UnsupportedError(
        'exposure_rotation_not_ported: measured in the Python model, not yet '
        'in this planner, so flipping it would change no lesson',
      );
    }
    if (_on(previousStage, 'previousStagePolicy')) {
      throw UnsupportedError(
        'previous_stage_not_ported: measured in the Python model, not yet in '
        'this planner, so flipping it would change no lesson',
      );
    }
  }
}

/// The review-load fix, ported from `daily_path.py` in the model rather than
/// from any staging copy of it. Every number below is that model's, tuned on
/// a simulation whose costs are planning estimates; no real session has been
/// timed yet, so none of them is a measurement of a person.
///
/// The simulation's hard lesson shapes the whole thing. A review cap on its
/// own looked successful in the item count while hiding debt — due items
/// reached 1,439 and expected retrievability fell from 0.852 to 0.780 — so
/// the fix is prevention first: new material drops to a trickle once the
/// stock's own expected reviews a day reach what the chosen minutes can
/// review, which is a number the due count only reveals weeks later. The
/// forecast, the leech triage share and the leech-stock limit stay out,
/// because the model priced all three and recommended none of them.
abstract final class ReviewLoad {
  /// Reviews may take at most this much of a day that still carries new
  /// material. A true reviews-only day keeps the whole day, because accuracy
  /// has already refused the floor there and capping reviews would simply
  /// send the learner home with a fifth of the session unused.
  static const ceiling = 0.80;

  /// Expected reviews a day, as a share of what the chosen minutes can
  /// review, at which new material drops to a trickle.
  static const target = 1.0;

  /// New items a day while the stock already fills the day with reviews. A
  /// trickle rather than a stop, because the load falls again as intervals
  /// grow and a hard stop is the trap this fix exists to remove.
  static const trickle = {5: 1, 10: 1, 15: 1, 20: 2, 30: 2};

  /// New items a backlog day still carries, by chosen minutes.
  static const backlogNewFloor = {5: 1, 10: 2, 15: 2, 20: 3, 30: 3};

  /// Seconds one nominal review takes: 14.8 observed in the simulations,
  /// rounded in the model and kept as the model has it.
  static const nominalReviewSeconds = 15;

  /// Below this seven-day accuracy there is no new-material floor at all,
  /// which is also where the app already offers the step-down card. Inline
  /// in the model; named here so nobody has to find it twice.
  static const floorAccuracy = 0.55;

  /// The new-material multiplier of a backlog day, before the floor.
  static const backlogMultiplier = 0.25;

  /// The shipped absolute thresholds, kept here beside the scaled ones so
  /// the planner and this file cannot each carry a copy of 120 and 60.
  static const shippedPause = 120;
  static const shippedReduce = 60;

  /// (pause, reduce, capacity) for a day of [budget] seconds.
  ///
  /// 60/120 are exactly one and two days of reviews at 15 minutes. As
  /// absolutes they meant six days of debt before a 5-minute learner's new
  /// material paused, and one day's debt pausing a 30-minute learner
  /// outright — the 30-minute learner gained the most of anyone in the model
  /// from scaling alone, having been throttled by a threshold written for
  /// half their time.
  static (int, int, int) thresholds(int budget, {required bool on}) {
    final capacity = budget ~/ nominalReviewSeconds;
    if (!on) return (shippedPause, shippedReduce, capacity);
    return (2 * capacity, capacity, capacity);
  }

  /// A reviews-only day becomes a backlog day, unless accuracy refuses it.
  ///
  /// An unbounded reviews-only is a trap rather than a pause: measured, the
  /// debt of a 65%-accuracy learner grows while they review at full
  /// capacity, so the mode never lifts on its own and the longest stretch
  /// without anything new was 312 days. A small floor keeps the path moving
  /// while reviews still get four fifths of the day.
  static (String, double) backlogMode(
    (String, double) paced, {
    required bool on,
    required int minutesKey,
    double? accuracy7d,
  }) {
    if (!on || paced.$1 != 'reviews_only') return paced;
    if ((backlogNewFloor[minutesKey] ?? 0) == 0) return paced;
    if (accuracy7d != null && accuracy7d < floorAccuracy) return paced;
    return ('backlog', backlogMultiplier);
  }

  /// The stock's own expected reviews a day: one over each FSRS interval,
  /// summed over everything introduced and not put aside.
  ///
  /// Measured, a struggling learner's load passed a whole day's capacity by
  /// day 30 while the due count still looked like an ordinary reduced day,
  /// and a realistic learner's never passed it in two years. Nothing new is
  /// stored for this: the interval is already on every review-state row, a
  /// card still in its learning steps carries interval 0 and counts as one a
  /// day exactly as the model counts it, and set-aside leeches are excluded
  /// because counting items nobody will be shown would keep the trickle on
  /// for good. Items are counted, not seconds; the model priced weighting by
  /// review cost and it did not clearly win.
  static double expectedPerDay(Iterable<ContentState> states, {required bool aside}) {
    // Compensated, not a plain loop, and the parity run is why. A stock
    // whose true load is exactly a day's capacity — 400 items at four days
    // and 60 at three, against a 30-minute capacity of 120 — sums to
    // 119.99999999999972 the plain way, so the trickle would not engage on
    // the very boundary the model measured it at. The model's own sum() has
    // compensated since Python 3.12; this is the same Neumaier correction,
    // which keeps the two planners agreeing about where the line is.
    var load = 0.0;
    var lost = 0.0;
    for (final s in states) {
      if (s.isNew || s.suspended) continue;
      if (aside && s.isLeech) continue;
      final interval = s.card.intervalDays < 1 ? 1 : s.card.intervalDays;
      final term = 1 / interval;
      final next = load + term;
      lost += load.abs() >= term.abs() ? (load - next) + term : (term - next) + load;
      load = next;
    }
    return load + lost;
  }

  /// (cap, loadLimited): the backlog floor first, then the trickle.
  ///
  /// The order is the model's and it matters on the day both apply, because
  /// the trickle is the smaller number and prevention outranks the floor.
  /// [minutesKey] is the planner's sanitised minute choice rather than the
  /// raw profile value, which is the one deliberate difference from the
  /// model: its profile refuses an unlisted length outright, while the app
  /// reads profiles from rows a later version may have written.
  static (int, bool) cappedNew(
    int cap,
    Iterable<ContentState> states, {
    required bool on,
    required bool aside,
    required String mode,
    required int minutesKey,
    required int capacity,
  }) {
    if (!on) return (cap, false);
    var out = cap;
    if (mode == 'backlog') {
      final floor = backlogNewFloor[minutesKey] ?? 0;
      if (out < floor) out = floor;
    }
    if (out <= 0) return (out, false);
    if (expectedPerDay(states, aside: aside) < target * capacity) return (out, false);
    final small = trickle[minutesKey] ?? out;
    return (out < small ? out : small, true);
  }
}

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

