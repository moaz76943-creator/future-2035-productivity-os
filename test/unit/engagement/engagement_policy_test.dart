import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/engagement/domain/engagement_policy.dart';

void main() {
  final opened = DateTime(2026, 1, 1, 9);
  final now = opened.add(const Duration(hours: 49));
  final base = EngagementState(firstOpenAt: opened);

  bool ok(EngagementState s, {DateTime? at, int sessions = 3, int cards = 0}) =>
      EngagementPolicy.eligible(
        state: s,
        now: at ?? now,
        focusSessions: sessions,
        cardReviews: cards,
      );

  test('needs 48 hours since first open', () {
    expect(ok(base), isTrue);
    expect(ok(base, at: opened.add(const Duration(hours: 47))), isFalse);
    expect(ok(const EngagementState()), isFalse);
  });

  test('needs 3 focus sessions or 15 cards', () {
    expect(ok(base, sessions: 2), isFalse);
    expect(ok(base, sessions: 2, cards: 15), isTrue);
    expect(ok(base, sessions: 0, cards: 14), isFalse);
  });

  test('never again once completed', () {
    expect(ok(base.copyWith(completed: true)), isFalse);
  });

  test('21 day cooldown and at most two showings', () {
    final once = base.copyWith(shownCount: 1, lastShownAt: now);
    expect(ok(once, at: now.add(const Duration(days: 20))), isFalse);
    expect(ok(once, at: now.add(const Duration(days: 21))), isTrue);
    final twice = once.copyWith(shownCount: 2);
    expect(ok(twice, at: now.add(const Duration(days: 90))), isFalse);
  });

  test('state survives encode and decode', () {
    final s = base.copyWith(completed: true, shownCount: 2, lastShownAt: now);
    final back = EngagementState.decode(s.encode());
    expect(back.completed, isTrue);
    expect(back.shownCount, 2);
    expect(back.firstOpenAt, opened);
    expect(EngagementState.decode('not json').shownCount, 0);
  });
}
