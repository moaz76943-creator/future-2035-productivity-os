// Items that need a different approach, and what that approach is.
//
// PACING_FIXES.md measured the trap a struggling learner falls into and
// refused to call setting leeches aside a fix on its own: 1,099 of 1,587
// items set aside in the model, mastery unmoved, and nothing in the app that
// would ever show them again is abandonment with a polite name. This file is
// the surface's logic — which items are on the list, in what order, how each
// section is treated differently from another grind through the queue, and
// how big a session may be. The widgets only render what is decided here.
//
// Nothing here tests the learner. A placement test was cancelled by Omran
// and does not return under another name: every list below reads progress in
// material the learner already chose, nothing gates content, and every item
// stays open by hand in its own section whatever this file says about it.

import '../../flashcards/domain/srs_scheduler.dart';
import 'content_srs.dart';

/// The whole surface, behind one constant, shipped as 'recommended'.
///
/// 'current' is the planner exactly as it was: leeches stay in the due queue
/// and no card appears anywhere. 'recommended' sets them aside from the daily
/// path and shows the list, the session and the way back. The two halves are
/// one decision on purpose. Setting items aside without a surface is the
/// silent abandonment the measurement warned about, and a surface over a
/// queue that still grinds the same items every morning would be a second
/// place to fail the same word rather than a different treatment for it.
///
/// Omran took that decision on 2026-12-23, together with the review-load
/// fix this was measured with; the screen's strings already exist in ARB, so
/// no new string ships with the flip, and the guard in pacing_policies.dart
/// still refuses the load fix without this surface.
const leechTreatmentPolicy = 'recommended';

bool leechSurfaceOn([String policy = leechTreatmentPolicy]) {
  if (policy == 'current') return false;
  if (policy != 'recommended') {
    throw ArgumentError.value(policy, 'policy', 'unknown leech treatment policy');
  }
  return true;
}

/// How a section is treated, as step codes rather than as words.
///
/// The point of the session is that it is not the queue again. A word that
/// has failed eight times as a prompt and an answer will fail a ninth the
/// same way, so the record comes back whole first and the check comes after
/// it — the opposite order from a review, deliberately, because this is
/// re-learning and not a measurement. Codes rather than sentences because
/// the screen's text belongs in ARB with every other string, and a domain
/// file that carried English would be how hard-coded text gets in.
enum TreatmentStep {
  fullRecord,
  exampleSentence,
  collocationIfAny,
  recognition,
  production,
  conjugationTable,
  stuckCell,
  witnessSentence,
  axisCard,
  commonError,
  wordBreakdown,
  keyPhrasesFirst,
  comprehensionCheck,
  sectionCheck,
}

/// The steps for one item, by its section.
///
/// A verb without a facet has no stuck cell to isolate, so it gets the whole
/// table and its check rather than a step the screen would have to skip in
/// silence. Conversations, graded texts and stories start from their key
/// phrases, because re-reading a whole text from the first line is the most
/// expensive way to meet the three expressions that were actually lost, and
/// their check stays the comprehension questions: scrolling still cannot
/// make mastery. Sections the specification did not name — collocations,
/// idioms, prepositions and the rest — get their own record whole and then
/// their own check, which is the honest general case rather than an invented
/// method per section.
List<TreatmentStep> treatmentSteps(ContentRef ref) => switch (ref.section) {
  'words' => const [
    TreatmentStep.fullRecord,
    TreatmentStep.exampleSentence,
    TreatmentStep.collocationIfAny,
    TreatmentStep.recognition,
    TreatmentStep.production,
  ],
  'verbs' => [
    TreatmentStep.conjugationTable,
    if (ref.facet.isNotEmpty) TreatmentStep.stuckCell,
    TreatmentStep.witnessSentence,
    TreatmentStep.sectionCheck,
  ],
  'grammar' => const [
    TreatmentStep.axisCard,
    TreatmentStep.commonError,
    TreatmentStep.sectionCheck,
  ],
  'sentences' => const [
    TreatmentStep.fullRecord,
    TreatmentStep.wordBreakdown,
    TreatmentStep.sectionCheck,
  ],
  'conversations' || 'graded_texts' || 'stories' || 'goal_tracks' => const [
    TreatmentStep.keyPhrasesFirst,
    TreatmentStep.fullRecord,
    TreatmentStep.comprehensionCheck,
  ],
  _ => const [TreatmentStep.fullRecord, TreatmentStep.sectionCheck],
};

/// Whether the record is shown before anything is asked.
///
/// Always, today. It is a function rather than a comment because the lesson
/// player decides this from `review`, and a treatment session that passed
/// `review: true` out of habit would ask first and be the queue again with a
/// kinder title.
bool treatmentShowsRecordFirst(ContentRef ref) => true;

int _byNeed(ContentState a, ContentState b) {
  final byLapses = b.card.lapses.compareTo(a.card.lapses);
  if (byLapses != 0) return byLapses;
  // Most recently failed first among equals. A missing date sorts last
  // rather than pretending to be the epoch or today.
  final x = a.card.lastReviewAt, y = b.card.lastReviewAt;
  if (x == null && y != null) return 1;
  if (y == null && x != null) return -1;
  if (x != null && y != null) {
    final byDate = y.compareTo(x);
    if (byDate != 0) return byDate;
  }
  return a.ref.key.compareTo(b.ref.key);
}

/// Every leech the learner has not put aside, due or not.
///
/// Not only today's, because the list answers "what keeps not sticking" and
/// a list that changed with the due dates would hide an item the learner saw
/// yesterday and came back for. The daily path's card is the narrower thing:
/// see [dueLeeches].
List<ContentState> leechList(Iterable<ContentState> states) =>
    states.where((s) => !s.suspended && !s.isNew && s.isLeech).toList()..sort(_byNeed);

/// Leeches grouped by section, sections in the order their neediest item
/// earns, items neediest first inside each group.
Map<String, List<ContentState>> leechesBySection(Iterable<ContentState> states) {
  final out = <String, List<ContentState>>{};
  for (final s in leechList(states)) {
    out.putIfAbsent(s.ref.section, () => []).add(s);
  }
  return out;
}

/// Items the learner put aside themselves, so the decision stays visible and
/// reversible. Only leeches: a suspended item that never struggled is not
/// this screen's business, and listing it here would say something untrue
/// about it.
List<ContentState> suspendedLeeches(Iterable<ContentState> states) =>
    states.where((s) => s.suspended && !s.isNew && s.isLeech).toList()..sort(_byNeed);

/// The leeches the planner is holding back today.
///
/// This is what the quiet card on the daily path counts, and it is empty
/// under 'current' because nothing is being held back then. A card that
/// appeared while the queue still served the items would be nagging about a
/// problem the app was actively recreating every morning.
List<ContentState> dueLeeches(
  Iterable<ContentState> states,
  DateTime now, {
  String policy = leechTreatmentPolicy,
}) {
  if (!leechSurfaceOn(policy)) return const [];
  return leechList(states).where((s) => s.card.isDue(now)).toList();
}

/// One optional session: at most five items, and no longer than the minutes
/// the learner chose, whichever runs out first.
class TreatmentSession {
  const TreatmentSession(this.items, this.plannedSeconds, this.budgetSeconds);

  final List<ContentState> items;

  /// Planning estimates, the same ones the daily path uses, and no more
  /// measured here than there. A graded text's comprehension check is priced
  /// at ninety seconds in that table and nobody has timed a real one, so this
  /// number sizes a session and must never be shown as a promise.
  final int plannedSeconds;
  final int budgetSeconds;

  bool get isEmpty => items.isEmpty;
}

const treatmentMaxItems = 5;

/// Builds a session from the neediest items that fit.
///
/// [newCostOf] is the daily path's cost for meeting an item, not for
/// reviewing it, because treatment shows the record whole and asks
/// afterwards; pricing it as a ten-second review would put five texts in a
/// five-minute session on paper. An item that does not fit what is left is
/// passed over for a cheaper one behind it, except that a session never
/// comes back empty while the list is not: a five-minute learner whose only
/// leech is a graded text gets that text, alone, rather than a screen that
/// says there is nothing to do.
///
/// The session does not eat the day's new material, and it does not need a
/// rule to achieve that. Today's new dose is counted from review log rows
/// whose item was new, and a leech by definition is not new, so treating five
/// of them cannot spend a single slot of the cap. It also does not replace
/// today's lesson unless the learner asks for that in so many words, which
/// is a choice the screen offers and this function never makes.
TreatmentSession planTreatment(
  Iterable<ContentState> states, {
  required int minutes,
  required int Function(String section) newCostOf,
  int maxItems = treatmentMaxItems,
  Iterable<ContentRef>? only,
}) {
  final budget = minutes * 60;
  var pool = leechList(states);
  if (only != null) {
    final wanted = {for (final r in only) r.key};
    pool = pool.where((s) => wanted.contains(s.ref.key)).toList();
  }
  final items = <ContentState>[];
  var spent = 0;
  for (final s in pool) {
    if (items.length >= maxItems) break;
    final cost = newCostOf(s.ref.section);
    if (items.isNotEmpty && spent + cost > budget) continue;
    items.add(s);
    spent += cost;
  }
  return TreatmentSession(items, spent, budget);
}

/// What a finished item means for its acknowledgement.
///
/// [rating] is B5's, from the answer or the comprehension check, and null is
/// a real outcome: an item with no check the data can support was read, not
/// answered, and reading does not acknowledge anything. Easy is never
/// inferred here either — the only door to it is the learner saying they
/// know the item, which is [knowThisRating] and nothing else.
bool treatmentSucceeded(ReviewRating? rating) => rating != null && rating != ReviewRating.again;

/// The learner's own word that they know this one.
///
/// Separate from every graded path so that no screen can reach Easy by
/// passing a flag it computed. If someone says they know a word they have
/// failed eight times, that is theirs to say, and the item goes back under
/// watch like any other: three new lapses bring it back to the list, so
/// being wrong about yourself costs a few weeks and not the item.
ReviewRating knowThisRating() => ReviewRating.easy;

/// Results the treatment log may hold. Text in the database, like every other
/// state there, so a later result needs no migration.
abstract final class TreatmentResult {
  static const started = 'started';
  static const succeeded = 'succeeded';
  static const failed = 'failed';
  static const noCheck = 'no_check';
  static const skipped = 'skipped';
  static const returned = 'returned';
  static const known = 'known';
  static const suspended = 'suspended';

  static String ofRating(ReviewRating? rating) => rating == null
      ? noCheck
      : treatmentSucceeded(rating)
      ? succeeded
      : failed;
}

/// The automatic remedial dose inside today's lesson.
///
/// Treatment used to wait for the learner to open the card and start a
/// session by hand, which means the words that fail most were also the
/// words easiest to keep postponing. The planner now serves a small
/// dose itself: the neediest due leech *words* — the section this
/// treatment was asked for — at the head of the lesson, record whole
/// before anything is asked, exactly as a manual session plays them.
/// Other sections keep the card and the manual session; widening the
/// automatic dose to texts and dialogues would spend a short day on one
/// long record, which is the trap the set-aside exists to avoid.
///
/// The dose cannot break the day. At most [remedialMaxItems] words, and
/// their planned seconds may not pass a fifth of the chosen minutes, so
/// a five-minute learner meets at most two words for fifty planned
/// seconds and keeps the rest of the day. The planner takes those
/// seconds and slots out of new material rather than adding them on
/// top, and nothing here touches stability, difficulty, lapses or the
/// due date: the graded answer inside the lesson is the one review,
/// recorded by the same body a manual session uses, and a success
/// acknowledges the lapses through the same repository.
const remedialMaxItems = 2;

/// One day's automatic dose: the words, and what they are planned to cost.
typedef RemedialDose = ({List<ContentState> items, int plannedSeconds});

/// The dose for [now], neediest first, inside [budgetSeconds].
///
/// Only due leeches count, for the same reason the card counts only
/// due ones: a word treated yesterday and scheduled for next week is
/// not today's problem, and serving it early would spend the dose on
/// the word that just succeeded. Suspended words stay suspended — the
/// learner put them aside themselves, and automatic must never mean
/// overriding that. [newCostOf] prices a word at the daily path's
/// new-material cost, because treatment shows the record whole.
RemedialDose remedialDose(
  Iterable<ContentState> states,
  DateTime now, {
  required int budgetSeconds,
  required int Function(String section) newCostOf,
  String policy = leechTreatmentPolicy,
}) {
  if (!leechSurfaceOn(policy) || budgetSeconds <= 0) {
    return (items: const [], plannedSeconds: 0);
  }
  final ceiling = budgetSeconds ~/ 5;
  final items = <ContentState>[];
  var spent = 0;
  for (final s in leechList(states)) {
    if (items.length >= remedialMaxItems) break;
    if (s.ref.section != 'words' || !s.card.isDue(now)) continue;
    final cost = newCostOf(s.ref.section);
    if (spent + cost > ceiling) continue;
    items.add(s);
    spent += cost;
  }
  return (items: items, plannedSeconds: spent);
}
