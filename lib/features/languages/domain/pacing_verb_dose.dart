// The verb dose, split out when pacing_policies.dart passed the 400-line
// rule; the constant and its guard stay there, beside their siblings.

part of 'pacing_policies.dart';

/// The verb dose, ported from `verb_dose_options` in the model rather than
/// from the staging Dart, which carried the constant and a comment but no
/// implementation at all. Measured there, the trim ate the rotation verb as
/// a matter of course: a 5-minute A1 learner met 7 verbs in a year and talk
/// arrived on day 297 at 15 minutes and never at 5 or 10.
///
/// Sentence links stay out on purpose. The model prefers a verb today's own
/// sentences use, but its links are concept-level, matched on English text
/// and explicitly in need of a per-language check before the app may claim a
/// sentence uses a verb, so this planner takes the queue — exactly what the
/// model does when passed no links, which is the combination the parity run
/// compares. [options] still carries the linked flag, because dropping it
/// would lose the model's finding that beginners keep the plain queue.
abstract final class VerbDose {
  /// (daily quota, linked, gap every, protect in the trim).
  ///
  /// A daily verb is 60 of a 5-minute day's 300 seconds, and measured it
  /// collapsed that learner's sentences from 156 to 40 a year, so short days
  /// keep the rotation with the verb actually delivered. [minutes] is the
  /// planner's sanitised minute choice, as in [ReviewLoad.cappedNew].
  static (int?, bool, int, bool) options({
    required bool on,
    required int stage,
    required int minutes,
  }) {
    if (!on) return (null, false, 5, false);
    final above = stage > 0;
    return (minutes >= 15 ? 1 : null, above, above ? 2 : 5, true);
  }
}
