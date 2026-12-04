import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/session_again_scheduler.dart';

void main() {
  const s = SessionAgainScheduler();

  test('inserts after the default gap of 3 cards', () {
    expect(s.nextInsertIndex(currentIndex: 2, remainingCount: 10), 6);
  });
  test('clamps to the end of the remaining cards', () {
    expect(s.nextInsertIndex(currentIndex: 2, remainingCount: 1), 4);
  });
  test('no remaining cards keeps the current index', () {
    expect(s.nextInsertIndex(currentIndex: 5, remainingCount: 0), 5);
  });
  test('zero gap inserts right after the current card', () {
    const z = SessionAgainScheduler(gap: 0);
    expect(z.nextInsertIndex(currentIndex: 1, remainingCount: 4), 2);
  });
}
