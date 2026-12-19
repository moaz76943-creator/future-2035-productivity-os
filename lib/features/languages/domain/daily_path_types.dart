// The planner's own types: who the learner said they are, one catalog entry,
// and the lesson that comes out. Split from daily_path.dart when the
// review-load fix arrived, because a file at the 400-line rule leaves the
// next owner nowhere to stand.

part of 'daily_path.dart';

class PathProfile {
  const PathProfile({
    required this.lang,
    this.level = 'A1',
    this.goal = 'general',
    this.minutes = 15,
  });

  final String lang;
  final String level;
  final String goal;
  final int minutes;

  /// An unrecognised level (a later version's choice, a damaged row) is
  /// the first stage, never -1: stage -1 would let _take hand out stage 0
  /// and 1 as "gaps" and levelSuggestion index past the list.
  int get stage {
    final i = DailyPath.levels.indexOf(level);
    return i < 0 ? 0 : i;
  }
}

/// One catalog entry: an id, its sequencing stage, and its topic.
/// Stage derivation per section is in SPEC.md §3. Words and verbs are ranked
/// from our own corpus (frequency/data/concept_frequency.jsonl and
/// ../data/verb_order.jsonl): the catalog builder must supply both the stage
/// and [rank], hold back word cards that would show the identical value
/// twice in this language, and leave verb topics empty, because verb
/// branches are authoring shelves that goal matching hits spuriously.
/// Production tier must never set a verb's stage again — it put
/// conceptualize in stage 0 and fenced talk into stage 3.
class CatalogItem {
  const CatalogItem(
    this.section,
    this.itemId,
    this.stage, [
    this.topic = '',
    this.facet = '',
    this.rank = 0,
  ]);

  final String section;
  final String itemId;
  final int stage;
  final String topic;
  final String facet;

  /// Concept-frequency rank for words and verbs; 0 for unranked sections.
  final int rank;

  ContentRef ref(String lang) => ContentRef(lang, section, itemId, facet);
}

class Lesson {
  Lesson(this.dayIndex, this.mode, {this.suggestion});

  final int dayIndex;

  /// normal | reduced | reviews_only | comeback | backlog. The last one
  /// exists only under the review-load fix in pacing_policies.dart, where a
  /// day that would have been reviews-only still carries a small floor of
  /// new material; under 'current' this planner never produces it.
  final String mode;
  final String? suggestion;
  final reviews = <ContentRef>[];
  var newItems = <ContentRef>[];
  final skippedSections = <String, String>{};

  /// English sentences for a log and for tests, never for a screen. Nothing
  /// may parse these: the counts below are the same facts as numbers, which
  /// is the whole reason they exist.
  final notes = <String>[];

  /// Leeches held back from today's queue, by identity rather than by count
  /// alone, so the card on the path and the list behind it cannot disagree
  /// about which items they mean. Empty under the shipped policy, because
  /// nothing is held back then.
  var setAsideLeeches = <ContentRef>[];

  /// Due items that did not fit today's minutes and stay due tomorrow.
  var carriedDueCount = 0;

  /// Everything that was due before the minutes were spent, leeches held
  /// back included. A screen that showed only what fitted would let a
  /// backlog look like a finished day.
  var dueCount = 0;

  /// The long exposure item closing today, if there is one: 'conversations',
  /// 'graded_texts', or null.
  ///
  /// This says what is in the lesson, not that a cadence made today a reading
  /// day. That cadence is the exposure fix, also measured and also unported,
  /// so naming this `exposureDay` would claim a decision nobody has taken.
  /// When the fix arrives it can set the stronger fact beside this one.
  String? get closingExposure {
    for (final r in newItems.reversed) {
      if (r.section == 'conversations' || r.section == 'graded_texts') return r.section;
    }
    return null;
  }

  bool get hasSetAsideLeeches => setAsideLeeches.isNotEmpty;

  /// New material was cut to a trickle because the stock's own expected
  /// reviews already fill the chosen minutes. A number-shaped fact beside
  /// the note, so a screen never has to parse English to explain a short
  /// lesson; always false under 'current'.
  var loadLimited = false;

  int get seconds =>
      reviews.fold(0, (a, r) => a + DailyPath.costOf(r.section).$2) +
      newItems.fold(0, (a, r) => a + DailyPath.costOf(r.section).$1);
}
