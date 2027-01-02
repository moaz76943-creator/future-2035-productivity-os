// The verb dose, split out when pacing_policies.dart passed the 400-line
// rule; the constant and its guard stay there, beside their siblings.

part of 'pacing_policies.dart';

/// The verb dose, ported from `verb_dose_options` in the model rather than
/// from the staging Dart, which carried the constant and a comment but no
/// implementation at all. Measured there, the trim ate the rotation verb as
/// a matter of course: a 5-minute A1 learner met 7 verbs in a year and talk
/// arrived on day 297 at 15 minutes and never at 5 or 10.
///
/// The model's linked preference stayed out while its links were
/// concept-level, matched on English text and in need of a per-language
/// check before the app could claim a sentence uses a verb. That check
/// now exists and ships: the content-v2 packs carry a validated
/// `verb_links` field on 57,517 of their 405,000 sentences (59,933
/// links, measured on the live packs 2026-12-27), each span proved
/// again on the phone by sentence_verb_links.dart. So above A1 the
/// planner now does what the model does with links — today's sentences
/// that prove a cell come first inside their stage, and the day's verb
/// is one of those cells' verbs when the stage and gap rules allow —
/// and beginners keep the plain queue, which is the model's finding
/// the linked flag has carried all along. Where no sentence proves a
/// cell the lesson is the old lesson, unchanged: absence is data, not
/// a gap to fill with a guess. See [verbLinkPolicy].
/// The verb-link preference above, shipped 'recommended' by Omran's
/// 2026-12-27 decision to exploit the shipped links in the daily dose.
/// 'current' prices the planner that ignored them, which is how the
/// dose simulation measures what the links actually reach.
const verbLinkPolicy = 'recommended';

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
