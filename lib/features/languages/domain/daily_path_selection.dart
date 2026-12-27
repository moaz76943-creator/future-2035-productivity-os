// Which unseen items a section offers today, split out of daily_path.dart
// when the review-load fix arrived and the planner passed the 400-line rule.
// Selection and pacing are different questions anyway: this file never sees
// a due count, and the planner never sorts a catalog.

part of 'daily_path.dart';

/// Stage+1 is allowed because section stages are coarse; stage+2 is not,
/// which is why an A1 learner is not handed B2 idioms just because idioms
/// came up in the rotation. Items below the entry point stay reachable as
/// gaps rather than being assumed known — no test ever proved that.
List<CatalogItem> _take(
  List<CatalogItem> items,
  PathProfile p,
  Set<String> seen,
  int count, {
  int gapEvery = 5,
  bool crossDay = false,
}) {
  final unseen = items.where((i) => !seen.contains('${i.section}|${i.itemId}')).toList();
  final words = DailyPath.goals[p.goal] ?? const <String>[];
  bool hit(CatalogItem i) => words.any((w) => i.topic.toLowerCase().contains(w));
  List<CatalogItem> order(List<CatalogItem> xs) {
    if (words.isEmpty) return xs;
    // Bias inside a stage only: letting the goal cross stages put "double
    // boiler" in a beginner's first German lesson, because home words
    // match the daily-life goal while greetings do not. Ranked sections
    // need the tighter bound as well: stage alone was safe when the order
    // inside a stage was a hash, but with a real frequency rank it pushes
    // greetings behind the whole kitchen shelf, so the goal may only
    // reorder within DailyPath.goalWindow ranks. Unranked items (rank 0) all fall
    // in window 0 and keep the original stage-wide behaviour.
    int window(CatalogItem i) => i.rank == 0 ? 0 : i.rank ~/ DailyPath.goalWindow;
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
  // The counter has to run across days or it does not run at all. Counting
  // from the start of the lesson meant a section that takes one item a day
  // never reached a fifth, so nobody who entered above A1 was ever offered
  // a gap verb or a gap grammar axis; see SelectionFix for the whole story
  // and for why this still ships behind 'current'. The top-up call for the
  // core sections passes today's picks in [seen], so the same offset carries
  // the count through the second call instead of restarting it there too.
  final offset =
      crossDay && items.isNotEmpty ? SelectionFix.presentedIn(seen, items.first.section) : 0;
  final out = <CatalogItem>[];
  while (out.length < count && (main.isNotEmpty || gaps.isNotEmpty)) {
    final n = offset + out.length + 1;
    final wantGap = gaps.isNotEmpty && (main.isEmpty || n % gapEvery == 0);
    out.add(wantGap ? gaps.removeAt(0) : main.removeAt(0));
  }
  return out;
}
