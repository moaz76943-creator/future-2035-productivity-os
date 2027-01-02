import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/srs_scheduler.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';
import 'package:future_os/features/languages/domain/daily_path.dart';

/// The daily dose, simulated for a year and measured, because no real
/// learner exists yet to live it. This extends the journey simulation
/// from one sentence-verb walk to the whole day: the shipped planner
/// plans, a seeded learner answers through the real FSRS scheduler,
/// and the dose constants answer for what they produce — new items,
/// reviews, seconds against the chosen minutes, completion, backlog
/// days, and how many verb-proving sentences actually reach the
/// learner with and without the link preference.
///
/// The catalog is the live German content-v2 pack's shape, measured
/// 2026-12-27: section sizes and stage counts as `stageOf` reads
/// them, sentences 5,000 with 683 proving a verb cell (215/185/179/104
/// by stage), verbs 1,485. Two stated approximations: word stages
/// come from levels.jsonl clamped to 0-3, because the concept stage
/// file is not in the pack, and linked sentences are spread evenly
/// through their stage with their proved verbs drawn top-heavy from
/// stage 0, as the real links are (637 of 712 German links prove a
/// stage-0 verb). The learner is an assumption, not a measurement:
/// 80% on new material, retrievability-priced on reviews, item times
/// scattered around the planner's costs. What this cannot prove is
/// that a human learns or returns; that stays UNKNOWN, and no number
/// printed here is retention. There is no placement test anywhere in
/// it: the profile level is the learner's own choice, as shipped.
void main() {
  // Stage counts per section, de content-v2, 2026-12-27.
  const stages = <String, List<int>>{
    'words': [750, 1050, 1699, 11109],
    'sentences': [1452, 1548, 1250, 750],
    'verbs': [135, 147, 214, 989],
    'conversations': [60, 72, 60, 48],
    'collocations': [200, 300, 300, 200],
    'grammar': [27, 38, 46, 9],
    'graded_texts': [24, 24, 20, 12],
    'numbers_time': [397, 263, 0, 0],
    'word_families': [400, 0, 0, 0],
    'synonyms_antonyms': [262, 327, 0, 0],
    'common_errors': [83, 102, 59, 6],
    'idioms': [0, 34, 266, 200],
    'prepositions': [19, 7, 19, 35],
  };
  const linkedByStage = [215, 185, 179, 104];

  List<String> provedVerbs(int k) {
    // 637/48/25/2 of the 712 German links by the verb's stage.
    final r = k % 712;
    final stage = r < 637 ? 0 : r < 685 ? 1 : r < 710 ? 2 : 3;
    const pool = [101, 30, 20, 2];
    final u = (k * 2654435761 % 1000) / 1000;
    final idx = (pool[stage] * u * u).floor();
    return ['verbs-$stage-$idx'];
  }

  Map<String, List<CatalogItem>> catalog() {
    var k = 0;
    return {
      for (final e in stages.entries)
        e.key: [
          for (var stage = 0; stage < 4; stage++)
            for (var i = 0; i < e.value[stage]; i++)
              CatalogItem(
                e.key,
                '${e.key}-$stage-$i',
                stage,
                '',
                '',
                e.key == 'words' || e.key == 'verbs' ? i : 0,
                e.key == 'sentences' &&
                        ((i + 1) * linkedByStage[stage]) ~/ e.value[stage] >
                            (i * linkedByStage[stage]) ~/ e.value[stage]
                    ? provedVerbs(k++)
                    : const [],
              ),
        ],
    };
  }

  final cat = catalog();

  /// One simulated year. Returns the measured row; asserts nothing.
  Map<String, num> year(
    String level,
    int minutes, {
    PacingPolicies policies = const PacingPolicies(),
    int days = 365,
  }) {
    var seed = 0x2f6e2b1;
    double rand() {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      return seed / 0x7fffffff;
    }

    final profile = PathProfile(lang: 'de', level: level, minutes: minutes);
    final states = <String, ContentState>{};
    final week = <(int, int)>[];
    var newTotal = 0, reviewTotal = 0, secondsTotal = 0, completed = 0;
    var linkedTotal = 0, matchedDays = 0, verbTotal = 0, sentenceTotal = 0;
    var correctTotal = 0, answeredTotal = 0, carriedEnd = 0;
    final modes = <String, int>{};
    final start = DateTime(2026, 1, 5, 9);
    for (var day = 0; day < days; day++) {
      final now = start.add(Duration(days: day));
      final wCorrect = week.fold(0, (a, w) => a + w.$1);
      final wTotal = week.fold(0, (a, w) => a + w.$2);
      final lesson = DailyPath.plan(
        profile,
        cat,
        states.values.toList(),
        now,
        day,
        accuracy7d: wTotal == 0 ? null : wCorrect / wTotal,
        policies: policies,
      );
      modes[lesson.mode] = (modes[lesson.mode] ?? 0) + 1;
      newTotal += lesson.newItems.length;
      reviewTotal += lesson.reviews.length;
      secondsTotal += lesson.seconds;
      linkedTotal += lesson.linkedNewSentences;
      if (lesson.verbSentenceMatch) matchedDays++;
      verbTotal += lesson.newItems.where((r) => r.section == 'verbs').length;
      sentenceTotal += lesson.newItems
          .where((r) => r.section == 'sentences')
          .length;
      carriedEnd = lesson.carriedDueCount;
      // The planner's own invariant, priced every day: the planned
      // lesson fits the minutes the learner chose.
      expect(
        lesson.seconds,
        lessThanOrEqualTo(minutes * 60),
        reason: '$level/${minutes}min day $day planned over budget',
      );
      var actual = 0.0, correct = 0, answered = 0;
      void answer(ContentRef ref, bool isNew) {
        final state = states[ref.key] ?? ContentState(ref);
        final r = state.card.retrievability(now);
        final p = isNew ? 0.8 : (r ?? 0.85).clamp(0.45, 0.97);
        final ok = rand() < p;
        states[ref.key] = ContentSrs.applyReview(
          state,
          ok ? ReviewRating.good : ReviewRating.again,
          now,
        );
        final cost = DailyPath.costOf(ref.section);
        actual += (isNew ? cost.$1 : cost.$2) * (0.75 + 0.6 * rand());
        answered++;
        if (ok) correct++;
      }

      for (final ref in lesson.reviews) {
        answer(ref, false);
      }
      for (final ref in lesson.newItems) {
        answer(ref, true);
      }
      if (actual <= minutes * 60 * 1.15) completed++;
      correctTotal += correct;
      answeredTotal += answered;
      week.add((correct, answered));
      if (week.length > 7) week.removeAt(0);
    }
    return {
      'newPerDay': newTotal / days,
      'reviewsPerDay': reviewTotal / days,
      'secondsPerDay': secondsTotal / days,
      'budgetShare': secondsTotal / days / (minutes * 60),
      'completed': completed / days,
      'accuracy': answeredTotal == 0 ? 0 : correctTotal / answeredTotal,
      'linkedSentences': linkedTotal,
      'matchedDays': matchedDays,
      'verbs': verbTotal,
      'sentences': sentenceTotal,
      'carriedEnd': carriedEnd,
      'backlogDays': (modes['backlog'] ?? 0) + (modes['reviews_only'] ?? 0),
      'reducedDays': modes['reduced'] ?? 0,
    };
  }

  String row(String label, Map<String, num> m) =>
      '${label.padRight(14)} new/d ${m['newPerDay']!.toStringAsFixed(1)} '
      'rev/d ${m['reviewsPerDay']!.toStringAsFixed(1)} '
      'sec/d ${m['secondsPerDay']!.toStringAsFixed(0)} '
      'share ${m['budgetShare']!.toStringAsFixed(2)} '
      'done ${(m['completed']! * 100).toStringAsFixed(0)}% '
      'acc ${(m['accuracy']! * 100).toStringAsFixed(0)}% '
      'linked ${m['linkedSentences']} matched ${m['matchedDays']}d '
      'verbs ${m['verbs']} sent ${m['sentences']} '
      'backlog ${m['backlogDays']}d reduced ${m['reducedDays']}d '
      'carried ${m['carriedEnd']}';

  test('a simulated year of the shipped dose, by profile', () {
    final rows = <String>[];
    for (final (level, minutes) in [
      ('A1', 5),
      ('A1', 15),
      ('A2', 10),
      ('A2', 15),
      ('B1', 15),
      ('B1', 30),
    ]) {
      final m = year(level, minutes);
      rows.add(row('$level ${minutes}min', m));
      // The dose delivers new material all year and the learner
      // finishes most days inside the minutes they chose; a constant
      // change that breaks either has to answer to this.
      expect(m['newPerDay'], greaterThan(1), reason: '$level $minutes');
      expect(m['completed'], greaterThan(0.5), reason: '$level $minutes');
      expect(m['budgetShare'], lessThanOrEqualTo(1.0));
    }
    // ignore: avoid_print
    print('dose simulation, 365 days, de-shaped catalog\n${rows.join('\n')}');
  });

  test('the links reach the learner: before and after, same year', () {
    final rows = <String>[];
    for (final (level, minutes) in [('A1', 15), ('A2', 15), ('B1', 15)]) {
      final before = year(
        level,
        minutes,
        policies: const PacingPolicies(verbLinks: 'current'),
      );
      final after = year(level, minutes);
      rows.add(row('$level before', before));
      rows.add(row('$level after', after));
      if (level == 'A1') {
        // Beginners keep the plain queue: identical reach, by design.
        expect(after['linkedSentences'], before['linkedSentences']);
        expect(after['matchedDays'], before['matchedDays']);
      } else {
        expect(
          after['linkedSentences'],
          greaterThan(before['linkedSentences']!),
          reason: '$level linked sentences must reach the learner',
        );
        expect(
          after['matchedDays'],
          greaterThan(before['matchedDays']!),
          reason: '$level verb-sentence matches must rise',
        );
      }
      // Preference reorders the dose; it must not inflate it.
      expect(
        (after['newPerDay']! - before['newPerDay']!).abs(),
        lessThan(1.0),
        reason: '$level dose size held',
      );
    }
    // ignore: avoid_print
    print('verb links before/after, 365 days\n${rows.join('\n')}');
  });
}
