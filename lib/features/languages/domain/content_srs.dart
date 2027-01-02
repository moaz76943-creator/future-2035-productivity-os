// B5 — one spaced-repetition layer over all 13 language sections.
//
// Placement assumed: lib/features/languages/domain/content_srs.dart
// (integration A1 may move it; only the two relative imports change).
//
// The scheduling maths is deliberately NOT reimplemented here. The app
// already ships FSRS-4.5 with learning steps, tested, in
// flashcards/domain/srs_scheduler.dart, and a comeback dose in
// comeback_pacing.dart. This file adds what those lack: a reference to a
// content record instead of a user card, a rating derived from an
// auto-graded answer, and a due queue that mixes sections without letting
// one section swallow the session.
//
// Behaviour mirrors ../python/content_srs.py, which is the tested model
// (no Dart toolchain on the authoring machine). Port the Python tests
// alongside this file before shipping it.

import '../../flashcards/domain/comeback_pacing.dart';
import '../../flashcards/domain/srs_scheduler.dart';
import 'exercise_grading.dart';

/// The language sections, by their content directory names. The thirteen
/// core ones are B5's; stories and goal-track items joined when their
/// questions started scheduling them, and they are exposure for the same
/// reason a graded text is.
abstract final class LanguageSections {
  static const words = 'words';
  static const sentences = 'sentences';
  static const verbs = 'verbs';
  static const conversations = 'conversations';
  static const collocations = 'collocations';
  static const grammar = 'grammar';
  static const gradedTexts = 'graded_texts';
  static const numbersTime = 'numbers_time';
  static const wordFamilies = 'word_families';
  static const synonymsAntonyms = 'synonyms_antonyms';
  static const commonErrors = 'common_errors';
  static const idioms = 'idioms';
  static const prepositions = 'prepositions';
  static const stories = 'stories';
  static const goalTracks = 'goal_tracks';

  static const all = [
    words,
    sentences,
    verbs,
    conversations,
    collocations,
    grammar,
    gradedTexts,
    numbersTime,
    wordFamilies,
    synonymsAntonyms,
    commonErrors,
    idioms,
    prepositions,
  ];

  /// How a record is remembered. This drives session cost and caps, never
  /// the FSRS parameters: no review history exists yet to fit those to.
  static const kind = {
    words: SectionKind.recall,
    collocations: SectionKind.recall,
    idioms: SectionKind.recall,
    prepositions: SectionKind.recall,
    numbersTime: SectionKind.recall,
    synonymsAntonyms: SectionKind.recall,
    wordFamilies: SectionKind.recall,
    commonErrors: SectionKind.recall,
    sentences: SectionKind.production,
    verbs: SectionKind.production,
    conversations: SectionKind.exposure,
    gradedTexts: SectionKind.exposure,
    grammar: SectionKind.exposure,
    stories: SectionKind.exposure,
    goalTracks: SectionKind.exposure,
  };
}

enum SectionKind { recall, production, exposure }

/// Stable address of one schedulable unit.
///
/// [facet] splits a record only where the parts are genuinely learned
/// apart: a verb's tense/person cell, a preposition's sense, a dialogue's
/// key expression. It is empty for the record as a whole, and it comes from
/// the content's own keys, so a content update cannot renumber it.
class ContentRef {
  const ContentRef(this.lang, this.section, this.itemId, [this.facet = ''])
    : assert(lang != ''),
      assert(itemId != '');

  final String lang;
  final String section;
  final String itemId;
  final String facet;

  String get key => '$lang|$section|$itemId|$facet';

  /// Null for a malformed key: absence, never a guessed identity.
  static ContentRef? parse(String key) {
    final parts = key.split('|');
    if (parts.length < 3 || parts[0].isEmpty || parts[2].isEmpty) return null;
    return ContentRef(parts[0], parts[1], parts[2], parts.sublist(3).join('|'));
  }

  @override
  bool operator ==(Object other) => other is ContentRef && other.key == key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() => key;
}

/// FSRS state of one content unit. Stored in its own table, never as a
/// flashcard: user decks stay the user's, and a content update must not be
/// able to cascade into them (see SPEC.md §4).
class ContentState {
  const ContentState(
    this.ref, [
    this.card = const SrsCard(),
    this.suspended = false,
    this.leechAcknowledgedLapses = 0,
  ]);

  final ContentRef ref;
  final SrsCard card;
  final bool suspended;

  /// Lapses the learner has already faced and answered for, beside the
  /// state rather than inside the FSRS card.
  ///
  /// A leech used to be derived from the lapse count alone, and setting one
  /// aside was a planner policy rather than a suspension flag, so a "put it
  /// back on the path" button would have had nothing honest to write: it
  /// could only have erased lapses, which is the learner's history, or
  /// toggled a flag the planner does not read. Treatment that succeeds, and
  /// an explicit return, write the current lapse count here instead. The
  /// item then goes back under watch and is set aside again only if it lapses
  /// [leechRelapseLapses] more times, so old failures cannot re-condemn it
  /// on their own. Nothing here touches stability, difficulty or the due
  /// date, and rows written before schema v14 read as 0, which is exactly
  /// what the old derived rule meant.
  final int leechAcknowledgedLapses;

  static const leechLapses = 8;

  /// New lapses after an acknowledgement before the item is set aside again.
  /// Three rather than one, because one bad morning is not a pattern, and
  /// rather than eight, because an item that needed treatment once should
  /// not have to fail eight more times before anyone offers it again. The
  /// eight itself was tuned on a model, so both numbers wait for real
  /// sessions; the treatment log exists to give them something to be tuned
  /// against.
  static const leechRelapseLapses = 3;
  static const masteredStabilityDays = 21.0;
  static const masteredRepetitions = 3;

  bool get isNew => card.state == CardState.newCard;

  /// Acknowledged lapses, with a damaged row read as no acknowledgement at
  /// all rather than as a licence. A negative value would otherwise make
  /// the gap larger than the lapse count itself.
  int get acknowledgedLapses => leechAcknowledgedLapses < 0 ? 0 : leechAcknowledgedLapses;

  /// Eight lapses at least, and at least three of them since the learner
  /// last answered for this item. With no acknowledgement that is the old
  /// rule unchanged, because eight is already more than three.
  bool get isLeech =>
      card.lapses >= leechLapses && card.lapses - acknowledgedLapses >= leechRelapseLapses;

  /// The same state with its lapses acknowledged. The card is passed
  /// through untouched on purpose.
  ContentState acknowledged() => ContentState(ref, card, suspended, card.lapses);

  /// A reporting convention for progress bars, not an FSRS fact.
  bool get isMastered =>
      card.state == CardState.review &&
      card.stability >= masteredStabilityDays &&
      card.repetitions >= masteredRepetitions;
}

abstract final class ContentSrs {
  /// Map an auto-graded answer to an FSRS rating.
  ///
  /// Answer time is deliberately unused: it measures the phone, the room
  /// and the script as much as the memory. Easy is never inferred either —
  /// only the learner can say an item was trivial.
  static ReviewRating ratingFromAnswer({
    required bool correct,
    int attempts = 1,
    bool hintUsed = false,
    bool selfEasy = false,
  }) {
    if (!correct) return ReviewRating.again;
    if (attempts > 1 || hintUsed) return ReviewRating.hard;
    return selfEasy ? ReviewRating.easy : ReviewRating.good;
  }

  /// The one exception to "wrong means Again", stated here rather than left
  /// to whoever writes the next screen.
  ///
  /// [ratingFromAnswer] judges an answer the app graded. A word order that
  /// differs from the source, or a correction phrased differently, is not
  /// one of those: free word order makes a second correct order common, and
  /// there is no parser here for 77 languages. So
  /// [ExerciseOutcome.notProvenWrong] returns null, and null is already
  /// "no review at all" in the repository. That means no log row, no change
  /// to stability, difficulty or lapses, no step towards the eight lapses
  /// that make an item a leech, and no re-queueing inside the session,
  /// where getting it right minutes after seeing the answer would measure
  /// short-term memory. The item stays exactly as due as it was.
  ///
  /// [ExerciseOutcome.wrong] still reaches Again, because for those kinds
  /// the learner produced it by saying they really did get it wrong. They
  /// proved the mistake; we did not.
  static ReviewRating? ratingFromExercise(ExerciseOutcome outcome) => switch (outcome) {
    ExerciseOutcome.correct => ratingFromAnswer(correct: true),
    ExerciseOutcome.wrong => ratingFromAnswer(correct: false),
    ExerciseOutcome.notProvenWrong => null,
  };

  /// Dialogues, graded texts and grammar cards are scheduled on their
  /// comprehension check, not on having been displayed. Without a check
  /// there is no review at all, so scrolling cannot fake mastery.
  static ReviewRating? ratingFromExposure({
    required int questionsTotal,
    required int questionsCorrect,
    bool selfEasy = false,
  }) {
    if (questionsTotal <= 0) return null;
    final ratio = (questionsCorrect / questionsTotal).clamp(0.0, 1.0);
    if (ratio < 0.5) return ReviewRating.again;
    if (ratio < 1.0) return ReviewRating.hard;
    return selfEasy ? ReviewRating.easy : ReviewRating.good;
  }

  static ContentState applyReview(
    ContentState state,
    ReviewRating? rating,
    DateTime now, {
    SrsScheduler scheduler = const SrsScheduler(),
  }) {
    if (rating == null) return state;
    // A review does not acknowledge anything. Dropping the field here would
    // quietly un-return every item the learner had treated, at its first
    // ordinary review afterwards.
    return ContentState(
      state.ref,
      scheduler.review(state.card, rating, now),
      state.suspended,
      state.leechAcknowledgedLapses,
    );
  }

  /// Everything due now, most-forgotten first, sections interleaved.
  ///
  /// Ordering by retrievability rather than due date matters once sections
  /// mix: a word three days overdue at stability 4 is far more at risk
  /// than a dialogue three days overdue at stability 60. Ties break on the
  /// ref key, so the same state always yields the same queue.
  static List<ContentState> dueQueue(
    Iterable<ContentState> states,
    DateTime now, {
    int? limit,
    int daysAway = 0,
    int maxRun = 3,
    bool includeLeeches = true,
  }) {
    var due = states
        .where((s) => !s.suspended && !s.isNew && s.card.isDue(now))
        .where((s) => includeLeeches || !s.isLeech)
        .toList();
    due.sort((a, b) {
      final byRisk = (a.card.retrievability(now) ?? 0).compareTo(b.card.retrievability(now) ?? 0);
      return byRisk != 0 ? byRisk : a.ref.key.compareTo(b.ref.key);
    });
    if (daysAway > 0) due = ComebackPacing.dose(due, daysAway, isNew: (_) => false);
    due = interleave(due, maxRun: maxRun, key: (s) => s.ref.section);
    return limit == null ? due : due.take(limit < 0 ? 0 : limit).toList();
  }

  /// Reorder as little as possible so no section runs longer than [maxRun].
  /// If everything left would extend the run, the run continues: a long run
  /// beats dropping reviews.
  static List<T> interleave<T>(List<T> items, {int maxRun = 3, required String Function(T) key}) {
    final pool = List<T>.of(items);
    final out = <T>[];
    while (pool.isNotEmpty) {
      var run = 0;
      if (out.isNotEmpty) {
        for (final s in out.reversed) {
          if (key(s) != key(out.last)) break;
          run++;
        }
      }
      var pick = 0;
      if (out.isNotEmpty && run >= maxRun) {
        final other = pool.indexWhere((s) => key(s) != key(out.last));
        if (other >= 0) pick = other;
      }
      out.add(pool.removeAt(pick));
    }
    return out;
  }

  /// Due counts per coming day; index 0 is today, overdue included.
  static List<int> forecast(Iterable<ContentState> states, DateTime now, {int days = 14}) {
    // Calendar fields in UTC, not local midnights: a 23-hour DST day is
    // still one day, and local difference().inDays calls it zero.
    final start = DateTime.utc(now.year, now.month, now.day);
    final counts = List<int>.filled(days < 0 ? 0 : days, 0);
    for (final s in states) {
      final due = s.card.dueAt;
      if (s.suspended || s.isNew || due == null) continue;
      var d = DateTime.utc(due.year, due.month, due.day).difference(start).inDays;
      if (d < 0) d = 0;
      if (d < days) counts[d]++;
    }
    return counts;
  }
}
