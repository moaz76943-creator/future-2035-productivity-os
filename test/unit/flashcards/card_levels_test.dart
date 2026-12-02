import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/card_levels.dart';

void main() {
  test('the level is read from a card tag, nothing is guessed', () {
    expect(CardLevels.of('A1'), 'A1');
    expect(CardLevels.of('food, n5'), 'N5');
    expect(CardLevels.of('HSK3 travel'), 'HSK3');
    expect(CardLevels.of('food'), isNull);
    expect(CardLevels.of(''), isNull);
    expect(CardLevels.of('A10'), isNull);
  });

  test('present levels come in teaching order; none means no choice is shown', () {
    expect(CardLevels.present(['B1', 'A2', 'A2', 'x']), ['A2', 'B1']);
    expect(CardLevels.present(['', 'travel']), isEmpty);
  });
}
