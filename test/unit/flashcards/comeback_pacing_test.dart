import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/comeback_pacing.dart';

void main() {
  // Positive numbers are due cards, negative ones are new cards.
  bool isNew(int c) => c < 0;
  final queue = [for (var i = 1; i <= 60; i++) i, for (var i = 1; i <= 10; i++) -i];

  test('a short break leaves the queue untouched', () {
    expect(ComebackPacing.dose(queue, 0, isNew: isNew), queue);
    expect(ComebackPacing.dose(queue, 2, isNew: isNew), queue);
  });
  test('a few days away caps due cards at 50 and new at 5, keeping order', () {
    final out = ComebackPacing.dose(queue, 4, isNew: isNew);
    expect(out.where((c) => !isNew(c)), [for (var i = 1; i <= 50; i++) i]);
    expect(out.where(isNew), [-1, -2, -3, -4, -5]);
  });
  test('the dose shrinks with longer absence', () {
    expect(ComebackPacing.dueCap(8), 35);
    expect(ComebackPacing.dueCap(20), 25);
  });
  test('a small backlog is never cut', () {
    final small = [1, 2, 3, -1];
    expect(ComebackPacing.dose(small, 30, isNew: isNew), small);
  });
}
