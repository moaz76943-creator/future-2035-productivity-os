// B1 — daily learning path, with no placement test (cancelled by Omran,
// 2026-12-18). The learner picks a level, a goal and minutes per day; this
// turns that plus the SRS state into today's lesson, deterministically.
//
// Placement assumed: lib/features/languages/domain/daily_path.dart, beside
// content_srs.dart. Behaviour mirrors ../python/daily_path.py, which is the
// tested model (no Dart toolchain on the authoring machine); port those
// tests before shipping. Nothing here guesses a learner's level: the chosen
// level only sets an entry point into each section's own order, and the
// system may suggest a change from measured accuracy, never apply one.

import 'content_srs.dart';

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
  const CatalogItem(this.section, this.itemId, this.stage,
      [this.topic = '', this.facet = '', this.rank = 0]);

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
  final String mode; // normal | reduced | reviews_only | comeback
  final String? suggestion;
  final reviews = <ContentRef>[];
  var newItems = <ContentRef>[];
  final skippedSections = <String, String>{};
  final notes = <String>[];

  int get seconds =>
      reviews.fold(0, (a, r) => a + DailyPath.costOf(r.section).$2) +
      newItems.fold(0, (a, r) => a + DailyPath.costOf(r.section).$1);
}

abstract final class DailyPath {
  static const levels = ['A1', 'A2', 'B1', 'B2'];
  static const minuteChoices = [5, 10, 15, 20, 30];

  /// Caps tuned against the 90-day simulation in ../python/run_pilot.py:
  /// higher caps pushed a B1/20min learner into reviews-only days.
  static const newCap = {5: 6, 10: 10, 15: 14, 20: 18, 30: 25};

  /// Seconds a unit realistically takes (new, review). Planning estimates,
  /// not measurements; SPEC.md §7 says how to replace them with logged
  /// medians once real sessions exist.
  static const cost = <String, (int, int)>{
    'words': (25, 10), 'sentences': (40, 15), 'verbs': (60, 20),
    'conversations': (240, 60), 'collocations': (30, 12), 'grammar': (150, 45),
    'graded_texts': (300, 90), 'numbers_time': (20, 8), 'word_families': (45, 15),
    'synonyms_antonyms': (30, 12), 'common_errors': (45, 15), 'idioms': (40, 15),
    'prepositions': (45, 15),
    // Additions that a graded answer can schedule. They never enter the
    // rotation below, which is the thirteen core sections B1 simulated;
    // they only come back as reviews, and without a cost here the first
    // story episode a learner finished would have crashed the plan.
    'stories': (300, 90), 'goal_tracks': (180, 60), 'letters': (30, 10),
    'exercises': (40, 15), 'listening': (60, 25),
  };

  /// Cost of a section, with a plain default rather than a crash. A pack
  /// from a later content version may name a section this build has never
  /// heard of, and a lesson is better slightly mis-timed than absent.
  static (int, int) costOf(String section) => cost[section] ?? (60, 20);

  static const core = ['words', 'sentences'];

  /// The other eleven sections rotate over a week, so a learner who never
  /// opens a section by hand still meets all of them.
  static const rotation = [
    ['verbs', 'collocations', 'conversations'],
    ['grammar', 'numbers_time', 'prepositions'],
    ['verbs', 'word_families', 'graded_texts'],
    ['collocations', 'common_errors', 'conversations'],
    ['grammar', 'synonyms_antonyms', 'prepositions'],
    ['verbs', 'idioms', 'graded_texts'],
    ['numbers_time', 'word_families', 'common_errors', 'conversations'],
  ];

  static const goals = <String, List<String>>{
    'general': [],
    'travel': ['travel', 'hotel', 'transport', 'city', 'food'],
    'work': ['work', 'business', 'money', 'technology', 'communication'],
    'study': ['study', 'school', 'science', 'technology', 'language'],
    'daily_life': ['home', 'daily', 'food', 'shopping', 'health', 'family'],
  };

  /// Concept ranks a goal may reorder within (see _take).
  static const goalWindow = 300;
  static const reviewShare = 0.60;
  static const backlogPause = 120;
  static const backlogReduce = 60;

  /// Falling behind must shrink new material, not pile reviews on top of
  /// it — that pile is what makes people quit.
  static (String, double) pacing(int dueCount, {double? accuracy7d, int daysAway = 0}) {
    if (daysAway > 2) return ('comeback', 0.25);
    if (dueCount > backlogPause) return ('reviews_only', 0.0);
    var mult = 1.0;
    var mode = 'normal';
    if (dueCount > backlogReduce) {
      mult = 0.5;
      mode = 'reduced';
    }
    if (accuracy7d != null) {
      if (accuracy7d < 0.70) {
        mult *= 0.5;
        mode = 'reduced';
      } else if (accuracy7d >= 0.90 && mode == 'normal') {
        mult = 1.25;
      }
    }
    return (mode, mult);
  }

  /// Suggest only. The learner chose the level; the app does not overrule.
  static String? levelSuggestion(PathProfile p, double stageIntroducedRatio, {double? accuracy7d}) {
    if (accuracy7d != null && accuracy7d < 0.55 && p.stage > 0) {
      return 'consider_${levels[p.stage - 1]}';
    }
    if (stageIntroducedRatio >= 0.80 &&
        p.stage < 3 &&
        (accuracy7d == null || accuracy7d >= 0.80)) {
      return 'ready_for_${levels[p.stage + 1]}';
    }
    return null;
  }

  /// Stage+1 is allowed because section stages are coarse; stage+2 is not,
  /// which is why an A1 learner is not handed B2 idioms just because idioms
  /// came up in the rotation. Items below the entry point stay reachable as
  /// gaps rather than being assumed known — no test ever proved that.
  static List<CatalogItem> _take(
    List<CatalogItem> items,
    PathProfile p,
    Set<String> seen,
    int count, {
    int gapEvery = 5,
  }) {
    final unseen = items.where((i) => !seen.contains('${i.section}|${i.itemId}')).toList();
    final words = goals[p.goal] ?? const <String>[];
    bool hit(CatalogItem i) => words.any((w) => i.topic.toLowerCase().contains(w));
    List<CatalogItem> order(List<CatalogItem> xs) {
      if (words.isEmpty) return xs;
      // Bias inside a stage only: letting the goal cross stages put "double
      // boiler" in a beginner's first German lesson, because home words
      // match the daily-life goal while greetings do not. Ranked sections
      // need the tighter bound as well: stage alone was safe when the order
      // inside a stage was a hash, but with a real frequency rank it pushes
      // greetings behind the whole kitchen shelf, so the goal may only
      // reorder within goalWindow ranks. Unranked items (rank 0) all fall
      // in window 0 and keep the original stage-wide behaviour.
      int window(CatalogItem i) => i.rank == 0 ? 0 : i.rank ~/ goalWindow;
      final indexed = xs.asMap().entries.toList();
      indexed.sort((a, b) {
        final byStage = a.value.stage.compareTo(b.value.stage);
        if (byStage != 0) return byStage;
        final byWindow = window(a.value).compareTo(window(b.value));
        if (byWindow != 0) return byWindow;
        final byGoal = (hit(a.value) ? 0 : 1).compareTo(hit(b.value) ? 0 : 1);
        return byGoal != 0 ? byGoal : a.key.compareTo(b.key); // keep catalog order
      });
      return [for (final e in indexed) e.value];
    }

    final main = order(unseen.where((i) => i.stage >= p.stage && i.stage <= p.stage + 1).toList());
    final gaps = order(unseen.where((i) => i.stage < p.stage).toList());
    final out = <CatalogItem>[];
    while (out.length < count && (main.isNotEmpty || gaps.isNotEmpty)) {
      final wantGap = gaps.isNotEmpty && (main.isEmpty || (out.length + 1) % gapEvery == 0);
      out.add(wantGap ? gaps.removeAt(0) : main.removeAt(0));
    }
    return out;
  }

  /// Today's lesson. Same inputs, same lesson — there is no randomness in
  /// this file, so a restart mid-day cannot reshuffle the day.
  static Lesson plan(
    PathProfile p,
    Map<String, List<CatalogItem>> catalog,
    List<ContentState> states,
    DateTime now,
    int dayIndex, {
    double? accuracy7d,
    int daysAway = 0,
    int introducedToday = 0,
    double stageIntroducedRatio = 0,
  }) {
    final budget = p.minutes * 60;
    final due = ContentSrs.dueQueue(states, now, daysAway: daysAway);
    final (mode, mult) = pacing(due.length, accuracy7d: accuracy7d, daysAway: daysAway);
    final lesson = Lesson(dayIndex, mode,
        suggestion: levelSuggestion(p, stageIntroducedRatio, accuracy7d: accuracy7d));

    // A reduced day also gives reviews more of the clock; keeping the
    // normal share would let the backlog that triggered it survive it.
    final share = switch (mode) {
      'reviews_only' => 1.0,
      'reduced' || 'comeback' => 0.80,
      _ => reviewShare,
    };
    var spent = 0;
    for (final st in due) {
      final c = costOf(st.ref.section).$2;
      if (spent + c > budget * share && lesson.reviews.isNotEmpty) break;
      lesson.reviews.add(st.ref);
      spent += c;
    }
    if (due.length > lesson.reviews.length) {
      lesson.notes.add('${due.length - lesson.reviews.length} due items carried to tomorrow');
    }

    // minutes is sanitised where the profile is read, but plan() is also
    // called from tests and future screens; an unlisted value takes the
    // nearest smaller cap rather than crashing the learner's morning.
    final capKey = newCap.containsKey(p.minutes)
        ? p.minutes
        : minuteChoices.where((m) => m <= p.minutes).lastOrNull ?? minuteChoices.first;
    var cap = (newCap[capKey]! * mult).toInt();
    if (daysAway > 2 && cap > 5) cap = 5; // same rule as flashcards' comeback
    cap = cap - introducedToday;
    if (cap < 0) cap = 0;
    final remaining = budget - spent;
    if (cap == 0 || remaining <= 0) {
      lesson.notes.add(mode != 'normal' ? 'no new material today' : 'daily new cap reached');
      return lesson;
    }

    final seen = {for (final s in states.where((s) => !s.isNew)) '${s.ref.section}|${s.ref.itemId}'};
    final sections = [...core, ...rotation[dayIndex % 7].where((s) => !core.contains(s))];
    final shares = <String, double>{'words': 0.45, 'sentences': 0.25};
    final rest = sections.where((s) => !shares.containsKey(s)).toList();
    for (final s in rest) {
      shares[s] = 0.30 / (rest.isEmpty ? 1 : rest.length);
    }

    final picked = <CatalogItem>[];
    for (final section in sections) {
      var want = (cap * shares[section]!).round();
      if (want < 1) want = 1;
      // One dialogue plus one text would eat a short session whole.
      if (LanguageSections.kind[section] == SectionKind.exposure) want = 1;
      final got = _take(catalog[section] ?? const [], p, seen, want);
      if (got.isEmpty) lesson.skippedSections[section] = 'nothing at this stage yet';
      picked.addAll(got);
    }
    for (final section in core) {
      if (picked.length >= cap) break;
      final have = {for (final i in picked) '${i.section}|${i.itemId}'};
      picked.addAll(_take(catalog[section] ?? const [], p, {...seen, ...have}, cap - picked.length));
    }

    int total() => picked.fold(0, (a, i) => a + costOf(i.section).$1);
    while (picked.isNotEmpty && (picked.length > cap || total() > remaining)) {
      final counts = {for (final s in sections) s: picked.where((i) => i.section == s).length};
      var biggest = sections.first;
      for (final s in sections) {
        if (counts[s]! > counts[biggest]!) biggest = s;
      }
      if (counts[biggest]! <= 1 && picked.length > 1) {
        // Everything is down to one: drop the most expensive, keep the mix.
        for (final s in sections) {
          if (counts[s]! > 0 && costOf(s).$1 >= costOf(biggest).$1) biggest = s;
        }
      }
      picked.removeAt(picked.lastIndexWhere((i) => i.section == biggest));
    }

    final refs = [for (final i in picked) i.ref(p.lang)];
    final body = refs.where((r) => LanguageSections.kind[r.section] != SectionKind.exposure).toList();
    final closing = refs.where((r) => LanguageSections.kind[r.section] == SectionKind.exposure).toList();
    lesson.newItems = [...ContentSrs.interleave(body, maxRun: 3, key: (r) => r.section), ...closing];
    return lesson;
  }
}
