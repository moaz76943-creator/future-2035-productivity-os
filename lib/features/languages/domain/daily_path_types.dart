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
    this.verbIds = const [],
  ]);

  final String section;
  final String itemId;
  final int stage;
  final String topic;
  final String facet;

  /// Concept-frequency rank for words and verbs; 0 for unranked sections.
  final int rank;

  /// The verbs this sentence proves, from its validated `verb_links`
  /// (see sentence_verb_links.dart); empty for every other section and
  /// for the majority of sentences, which prove no cell. Absence is the
  /// ordinary case and the planner treats it as absence, never as a
  /// reason to invent a link or to hold the sentence back.
  final List<String> verbIds;

  ContentRef ref(String lang) => ContentRef(lang, section, itemId, facet);
}

class Lesson {
  Lesson(this.dayIndex, this.mode, {this.suggestion});

  final int dayIndex;

  /// normal | reduced | reviews_only | comeback | backlog. The last one
  /// exists only under the review-load fix in pacing_policies.dart, shipped
  /// 'recommended', where a day that would have been reviews-only still
  /// carries a small floor of new material.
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
  /// about which items they mean. Empty only under an explicit 'current',
  /// because nothing is held back then.
  var setAsideLeeches = <ContentRef>[];

  /// The automatic remedial dose: due leech words the planner serves at
  /// the head of today's lesson itself, record whole before anything is
  /// asked, instead of waiting for a manual session. A subset of
  /// [setAsideLeeches] by construction — words only, at most two, a
  /// fifth of the minutes at most — and their seconds and slots come
  /// out of new material, never on top of the day. Empty under an
  /// explicit 'current', on a reviews-only day, and whenever no due
  /// word leech exists, which is most days for most learners.
  var remedial = <ContentRef>[];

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
  /// lesson; always false under an explicit 'current'.
  var loadLimited = false;

  /// New sentences today that prove a verb cell, counted from the final
  /// picks after the trim. A number beside the notes, for the same
  /// reason [loadLimited] is one: a screen or a simulation that wants
  /// to know whether the verb links reached the learner should not
  /// have to parse English or re-derive it from the catalog.
  var linkedNewSentences = 0;

  /// Whether today's new verb is one today's new sentences prove. False
  /// is honest absence — no linked sentence, no verb today, or the
  /// proved verb was already seen or sits outside today's stage — and
  /// never a claim that the verb and the sentences are unrelated in
  /// the language, only that this lesson does not pair them.
  var verbSentenceMatch = false;

  int get seconds =>
      reviews.fold(0, (a, r) => a + DailyPath.costOf(r.section).$2) +
      // Treatment shows the record whole, so it is priced as new
      // material, the same price the dose was capped by.
      remedial.fold<int>(0, (a, r) => a + DailyPath.costOf(r.section).$1) +
      newItems.fold(0, (a, r) => a + DailyPath.costOf(r.section).$1);
}
