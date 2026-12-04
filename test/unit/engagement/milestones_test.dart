import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/engagement/domain/milestones.dart';

void main() {
  List<Milestone> reached({int streak = 0, int focus = 0, int reviews = 0}) =>
      Milestones.reached(streak: streak, focusMinutes: focus, reviews: reviews);

  test('nothing before the first real milestone', () {
    expect(reached(streak: 2, focus: 299, reviews: 99), isEmpty);
  });

  test('streak steps 3, 7, 14, 30 and badges', () {
    expect(reached(streak: 7).map((m) => m.id), ['streak3', 'streak7']);
    expect(reached(focus: 300, reviews: 100).map((m) => m.id), ['focusHours5', 'cards100']);
  });

  test('shows the longest unseen streak once and retires the shorter ones', () {
    final r = reached(streak: 14);
    final m = Milestones.pending(r, {})!;
    expect(m.id, 'streak14');
    final seen = Milestones.retire(m, r);
    expect(seen, containsAll(['streak3', 'streak7', 'streak14']));
    expect(Milestones.pending(r, seen), isNull);
  });

  test('seen set survives encode and decode', () {
    expect(Milestones.decode(Milestones.encode({'streak3', 'cards100'})), {'streak3', 'cards100'});
    expect(Milestones.decode('broken'), isEmpty);
  });
}
