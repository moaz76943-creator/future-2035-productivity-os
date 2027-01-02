// B1 — daily learning path, with no placement test (cancelled by Omran,
// 2026-12-18). The learner picks a level, a goal and minutes per day; this
// turns that plus the SRS state into today's lesson, deterministically.
//
// Behaviour mirrors the tested Python model, daily_path.py; the pacing
// decisions and the review-load fix live in pacing_policies.dart, shipped
// as 'recommended' since Omran's 2026-12-23 decision. Nothing here guesses a
// learner's level: the chosen level only sets an entry point into each
// section's own order, and the system may suggest a change, never apply one.

import 'content_srs.dart';
import 'leech_treatment.dart';
import 'pacing_policies.dart';

export 'pacing_policies.dart';

part 'daily_path_selection.dart';
part 'daily_path_types.dart';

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
    'graded_texts': (300, 90),
    'numbers_time': (20, 8),
    'word_families': (45, 15),
    'synonyms_antonyms': (30, 12),
    'common_errors': (45, 15),
    'idioms': (40, 15),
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
  static const backlogPause = ReviewLoad.shippedPause;
  static const backlogReduce = ReviewLoad.shippedReduce;

  /// Falling behind must shrink new material, not pile reviews on top of
  /// it — that pile is what makes people quit.
  static (String, double) pacing(
    int dueCount, {
    double? accuracy7d,
    int daysAway = 0,
    int pause = backlogPause,
    int reduce = backlogReduce,
  }) {
    if (daysAway > 2) return ('comeback', 0.25);
    if (dueCount > pause) return ('reviews_only', 0.0);
    var mult = 1.0;
    var mode = 'normal';
    if (dueCount > reduce) {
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
    if (stageIntroducedRatio >= 0.80 && p.stage < 3 && (accuracy7d == null || accuracy7d >= 0.80)) {
      return 'ready_for_${levels[p.stage + 1]}';
    }
    return null;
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
    // A parameter so the tests can price the recommended surface without
    // flipping the constant, exactly as the model's pacing fixes are
    // parameters. The app never passes it.
    String leechPolicy = leechTreatmentPolicy,
    PacingPolicies policies = const PacingPolicies(),
  }) {
    // Before anything is planned: half a fix is refused by name here, not
    // discovered in a learner's queue months later.
    policies.checked(leechPolicy: leechPolicy);
    final loadOn = policies.reviewLoadOn;
    final selectionOn = policies.selectionOn;
    final budget = p.minutes * 60;
    final aside = leechSurfaceOn(leechPolicy);
    final due = ContentSrs.dueQueue(states, now, daysAway: daysAway, includeLeeches: !aside);
    // Pacing reads the queue the learner will actually be given. Counting
    // held-back leeches towards the backlog pause would keep a struggling
    // learner in reviews-only for items nobody was going to show them, which
    // is the trap itself with the items renamed.
    final (pause, reduce, capacity) = ReviewLoad.thresholds(budget, on: loadOn);
    // minutes is sanitised where the profile is read, but plan() is also
    // called from tests and future screens; an unlisted value takes the
    // nearest smaller cap rather than crashing the learner's morning.
    final capKey = newCap.containsKey(p.minutes)
        ? p.minutes
        : minuteChoices.where((m) => m <= p.minutes).lastOrNull ?? minuteChoices.first;
    final (mode, mult) = ReviewLoad.backlogMode(
      pacing(due.length, accuracy7d: accuracy7d, daysAway: daysAway, pause: pause, reduce: reduce),
      on: loadOn,
      minutesKey: capKey,
      accuracy7d: accuracy7d,
    );
    final lesson = Lesson(
      dayIndex,
      mode,
      suggestion: levelSuggestion(p, stageIntroducedRatio, accuracy7d: accuracy7d),
    );
    var remedialSeconds = 0;
    if (aside) {
      lesson.setAsideLeeches = [
        for (final s in dueLeeches(states, now, policy: leechPolicy)) s.ref,
      ];
      if (lesson.setAsideLeeches.isNotEmpty) {
        // Surfaced, never silent: these need a different treatment than
        // another grind, and every one of them stays open by hand.
        lesson.notes.add('${lesson.setAsideLeeches.length} leeches set aside from the daily path');
      }
      // The automatic dose: the neediest due leech words head today's
      // lesson itself, so treatment no longer waits for a manual
      // session the struggling learner is least likely to start. A
      // reviews-only or backlog day is already full — its new-material
      // floor is measured and protected — so it keeps the card and the
      // manual session instead of a dose on top of a full clock.
      if (mode != 'reviews_only' && mode != 'backlog') {
        final dose = remedialDose(
          states,
          now,
          budgetSeconds: budget,
          newCostOf: (s) => costOf(s).$1,
          policy: leechPolicy,
        );
        lesson.remedial = [for (final s in dose.items) s.ref];
        remedialSeconds = dose.plannedSeconds;
        if (lesson.remedial.isNotEmpty) {
          lesson.notes.add('${lesson.remedial.length} remedial words in today\'s lesson');
        }
      }
    }
    // Counted from the states rather than from the queue, because a comeback
    // dose caps the queue and the rest is still due.
    lesson.dueCount = states.where((s) => !s.suspended && !s.isNew && s.card.isDue(now)).length;

    // A reduced day also gives reviews more of the clock; keeping the
    // normal share would let the backlog that triggered it survive it.
    var share = switch (mode) {
      'reviews_only' => 1.0,
      'reduced' || 'comeback' || 'backlog' => 0.80,
      _ => reviewShare,
    };
    // Kept as the model has it, although today's shares already sit at or
    // under the ceiling: the ceiling is the rule, the shares are the table.
    if (loadOn && mode != 'reviews_only' && share > ReviewLoad.ceiling) share = ReviewLoad.ceiling;
    var spent = 0;
    for (final st in due) {
      final c = costOf(st.ref.section).$2;
      if (spent + c > budget * share && lesson.reviews.isNotEmpty) break;
      lesson.reviews.add(st.ref);
      spent += c;
    }
    lesson.carriedDueCount = due.length - lesson.reviews.length;
    if (lesson.carriedDueCount > 0) {
      lesson.notes.add('${lesson.carriedDueCount} due items carried to tomorrow');
    }

    var cap = (newCap[capKey]! * mult).toInt();
    final capped = ReviewLoad.cappedNew(
      cap,
      states,
      on: loadOn,
      aside: aside,
      mode: mode,
      minutesKey: capKey,
      capacity: capacity,
    );
    cap = capped.$1;
    lesson.loadLimited = capped.$2;
    if (lesson.loadLimited) {
      lesson.notes.add('new material at a trickle: reviews already fill the day');
    }
    if (daysAway > 2 && cap > 5) cap = 5; // same rule as flashcards' comeback
    cap = cap - introducedToday;
    // The remedial dose comes out of new material, slots and seconds
    // both: the learner chose these minutes, and treatment that quietly
    // lengthened the day would be the first thing skipped tomorrow.
    cap = cap - lesson.remedial.length;
    if (cap < 0) cap = 0;
    final remaining = budget - spent - remedialSeconds;
    if (cap == 0 || remaining <= 0) {
      lesson.notes.add(mode != 'normal' ? 'no new material today' : 'daily new cap reached');
      return lesson;
    }

    final seen = {
      for (final s in states.where((s) => !s.isNew)) '${s.ref.section}|${s.ref.itemId}',
    };
    var sections = [...core, ...rotation[dayIndex % 7].where((s) => !core.contains(s))];
    // The verb dose, shipped 'recommended': under an explicit 'current' it
    // is dormant (no quota, a gap every five, nothing protected). The
    // linked flag now has shipped per-language links to act on (see
    // VerbDose); it stays false for beginners and under an explicit
    // verbLinks 'current', and either way the plain queue is the lesson.
    final dose = VerbDose.options(on: policies.verbDoseOn, stage: p.stage, minutes: capKey);
    final linkedOn = dose.$2 && policies.verbLinksOn;
    final quota = dose.$1 == null ? 0 : (dose.$1! < cap ? dose.$1! : cap);
    if (quota > 0) {
      // Verbs last, and the quota comes out of the cap rather than on top of
      // it: the learner asked for these minutes, and a dose that quietly
      // lengthens the day is not the option that was measured.
      sections = [...sections.where((s) => s != 'verbs'), 'verbs'];
    }
    final shares = <String, double>{'words': 0.45, 'sentences': 0.25};
    final rest =
        sections.where((s) => !shares.containsKey(s) && !(quota > 0 && s == 'verbs')).toList();
    for (final s in rest) {
      shares[s] = 0.30 / (rest.isEmpty ? 1 : rest.length);
    }
    final baseCap = cap - quota;

    final picked = <CatalogItem>[];
    for (final section in sections) {
      var want = quota > 0 && section == 'verbs'
          ? quota
          : SelectionFix.roundedShare(baseCap * shares[section]!, on: selectionOn);
      if (want < 1) want = 1;
      // One dialogue plus one text would eat a short session whole.
      if (LanguageSections.kind[section] == SectionKind.exposure) want = 1;
      final got = _take(
        catalog[section] ?? const [],
        p,
        seen,
        want,
        gapEvery: section == 'verbs' ? dose.$3 : 5,
        crossDay: selectionOn,
        // Sentences that prove a verb cell first, inside their stage
        // and behind the learner's goal; the verb today's picked
        // sentences prove first, inside its stage. Core sections are
        // picked before the rotation, so by the verb's turn today's
        // sentences are already in [picked] to be matched against.
        prefer: !linkedOn
            ? null
            : section == 'sentences'
            ? (i) => i.verbIds.isNotEmpty
            : section == 'verbs'
            ? (i) => picked.any((x) => x.verbIds.contains(i.itemId))
            : null,
        preferFirst: section == 'verbs',
      );
      if (got.isEmpty) lesson.skippedSections[section] = 'nothing at this stage yet';
      picked.addAll(got);
    }
    for (final section in core) {
      if (picked.length >= cap) break;
      final have = {for (final i in picked) '${i.section}|${i.itemId}'};
      picked.addAll(
        _take(
          catalog[section] ?? const [],
          p,
          {...seen, ...have},
          cap - picked.length,
          crossDay: selectionOn,
          prefer: linkedOn && section == 'sentences'
              ? (i) => i.verbIds.isNotEmpty
              : null,
        ),
      );
    }

    int total() => picked.fold(0, (a, i) => a + costOf(i.section).$1);
    while (picked.isNotEmpty && (picked.length > cap || total() > remaining)) {
      final counts = {for (final s in sections) s: picked.where((i) => i.section == s).length};
      // A daily verb the trim can eat on a busy day is not a dose; it would
      // vanish exactly when reviews pile up, which is how three slots a week
      // became seven verbs a year. Protected, the model trims from the
      // sections that still hold something and keeps the first of a tie, so
      // that is what happens here; unprotected, the shipped trim stands
      // verbatim, tie comparison included.
      final protectedPool = dose.$4 || quota > 0
          ? sections.where((s) => counts[s]! > 0 && s != 'verbs').toList()
          : null;
      final pool = protectedPool == null || protectedPool.isEmpty ? sections : protectedPool;
      var biggest = pool.first;
      for (final s in pool) {
        if (counts[s]! > counts[biggest]!) biggest = s;
      }
      if (counts[biggest]! <= 1 && picked.length > 1) {
        // Everything is down to one: drop the most expensive, keep the mix.
        // A tie is where the two planners parted company — sentences and
        // idioms cost the same 40 seconds, and the shipped comparison
        // dropped the section that comes round once a week.
        for (final s in pool) {
          if (protectedPool != null) {
            int priced(String x) => counts[x]! > 0 ? costOf(x).$1 : 0;
            if (priced(s) > priced(biggest)) biggest = s;
          } else if (counts[s]! > 0 &&
              SelectionFix.dearer(costOf(s).$1, costOf(biggest).$1, on: selectionOn)) {
            biggest = s;
          }
        }
      }
      picked.removeAt(picked.lastIndexWhere((i) => i.section == biggest));
    }

    final refs = [for (final i in picked) i.ref(p.lang)];
    final body = refs
        .where((r) => LanguageSections.kind[r.section] != SectionKind.exposure)
        .toList();
    final closing = refs
        .where((r) => LanguageSections.kind[r.section] == SectionKind.exposure)
        .toList();
    lesson.newItems = [
      ...ContentSrs.interleave(body, key: (r) => r.section),
      ...closing,
    ];
    // Counted from the final picks, after the trim: a linked sentence
    // the trim dropped did not reach the learner, and a match it broke
    // is not a match. Both stay false/zero under honest absence.
    final linkedSentences = picked.where(
      (i) => i.section == 'sentences' && i.verbIds.isNotEmpty,
    );
    lesson.linkedNewSentences = linkedSentences.length;
    final provedVerbs = {for (final i in linkedSentences) ...i.verbIds};
    lesson.verbSentenceMatch = picked.any(
      (i) => i.section == 'verbs' && provedVerbs.contains(i.itemId),
    );
    return lesson;
  }
}
