/// A gentle dose for the first session after days away, instead of the whole
/// backlog at once. The oldest due cards come first; the rest stay due and
/// are met in the next sessions.
abstract final class ComebackPacing {
  /// Away this many days or fewer: the normal queue, no cap.
  static const freeDays = 2;

  /// Most due cards in one comeback session; null = no cap.
  static int? dueCap(int daysAway) {
    if (daysAway <= freeDays) return null;
    if (daysAway < 7) return 50;
    if (daysAway < 14) return 35;
    return 25;
  }

  /// Most new cards in a comeback session: few, so old cards come first.
  static int? newCap(int daysAway) => daysAway <= freeDays ? null : 5;

  /// [queue] is due cards first, then new ones (as the repository builds it).
  /// Keeps its order and cuts each group to the cap for [daysAway].
  static List<T> dose<T>(List<T> queue, int daysAway, {required bool Function(T) isNew}) {
    final dueMax = dueCap(daysAway);
    final newMax = newCap(daysAway);
    if (dueMax == null && newMax == null) return queue;
    var due = 0;
    var fresh = 0;
    final out = <T>[];
    for (final c in queue) {
      if (isNew(c)) {
        if (newMax == null || fresh < newMax) {
          out.add(c);
          fresh++;
        }
      } else if (dueMax == null || due < dueMax) {
        out.add(c);
        due++;
      }
    }
    return out;
  }
}
