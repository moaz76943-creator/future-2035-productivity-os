// The four pacing decisions in one place, and the review-load fix itself.
//
// PACING_FIXES.md and PACING_STARVED_SECTIONS.md measured four defects in the
// Python model and left every trade-off to Omran, so all four constants ship
// as 'current' and a fingerprint of 238 lessons proves 'current' still plans
// exactly what it planned before any of this existed. They live together
// because the alternative is already on record: copies of this logic in a
// staging tree drifted across 27 files, and constants nobody can see side by
// side are how a future operator flips half a fix without knowing it.
//
// Only the review-load fix is ported here. Grammar cadence, exposure cadence
// and the near previous stage are named, guarded, and honestly not
// implemented in Dart yet; setting any of them to 'recommended' throws by
// name rather than quietly doing nothing, because a constant that looks
// flipped and changes no lesson is worse than one that refuses. Whoever
// ports one of them removes its refusal in the same change.
//
// Nothing here tests the learner. A placement test was cancelled by Omran
// and does not return under another name: these policies only change how a
// day the learner chose is divided, nothing gates content, and no FSRS card
// is touched. A deferred review keeps its stability, difficulty and due
// date, so FSRS reads the true elapsed time whenever it is finally shown.

import 'content_srs.dart';
import 'leech_treatment.dart';

/// One grammar axis per 45 presented items, reserved before reviews are
/// budgeted. Measured in the model, not yet ported to this planner.
const grammarRotationPolicy = 'current';

/// The review-load fix ported below: prevention first, scaled thresholds, a
/// small new-material floor on backlog days, and leeches set aside with their
/// treatment surface rather than eating most of every session.
const reviewLoadPolicy = 'current';

/// A conversation per 60 presented items and a graded text per 120. Measured
/// in the model, not yet ported, and never to be flipped on its own — see the
/// guard in [PacingPolicies.checked] for the number that earned that rule.
const exposureRotationPolicy = 'current';

/// The word stage just behind stays in the main queue for a promoted learner.
/// Measured in the model, not yet ported; it needs the catalog passed whole.
const previousStagePolicy = 'current';

/// The four policies as one value, so tests can price a combination without
/// flipping a shipped constant and the app never passes anything at all.
class PacingPolicies {
  const PacingPolicies({
    this.grammar = grammarRotationPolicy,
    this.reviewLoad = reviewLoadPolicy,
    this.exposure = exposureRotationPolicy,
    this.previousStage = previousStagePolicy,
  });

  final String grammar;
  final String reviewLoad;
  final String exposure;
  final String previousStage;

  static bool _on(String policy, String name) {
    if (policy == 'current') return false;
    if (policy != 'recommended') {
      throw ArgumentError.value(policy, name, 'unknown pacing policy');
    }
    return true;
  }

  bool get reviewLoadOn => _on(reviewLoad, 'reviewLoadPolicy');

  /// The conditions the measurements attached to flipping, as code.
  ///
  /// A written rule protects nobody a year later, when the person flipping a
  /// constant has the constant in front of them and not the report. Each
  /// refusal therefore carries its name and the measured reason, and the
  /// planner calls this before it plans anything.
  void checked({required String leechPolicy}) {
    final exposureOn = _on(exposure, 'exposureRotationPolicy');
    final loadOn = reviewLoadOn;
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
