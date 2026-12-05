import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/card_levels.dart';
import 'package:future_os/features/flashcards/presentation/widgets/deck_level_icon.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('a deck level comes from its category or its "Language · LEVEL" name only', () {
    expect(deckLevelOf(category: 'B2', name: 'Anything'), 'B2');
    expect(deckLevelOf(category: '', name: 'English · A1'), 'A1');
    expect(deckLevelOf(category: '', name: 'العربية · N4'), 'N4');
    expect(deckLevelOf(category: 'Medicine', name: 'English'), isNull);
    expect(
      deckLevelOf(category: '', name: 'A1 vocabulary'),
      isNull,
      reason: 'no guessing',
    );
  });

  test('every level of a scale has its own step and colour', () {
    for (final scale in [
      ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'],
      ['N5', 'N4', 'N3', 'N2', 'N1'],
      ['HSK1', 'HSK2', 'HSK3', 'HSK4', 'HSK5', 'HSK6'],
      ['TOPIK1', 'TOPIK2', 'TOPIK3', 'TOPIK4', 'TOPIK5', 'TOPIK6'],
    ]) {
      expect([for (final l in scale) levelStep(l)], [for (var i = 0; i < scale.length; i++) i]);
      expect({for (final l in scale) DeckLevelIcon.toneOf(l)}, hasLength(scale.length));
    }
    for (final level in CardLevels.order) {
      expect(levelStep(level), inInclusiveRange(0, 5), reason: level);
    }
  });

  test('A1 to C2 each have their own picture; other scales are drawn', () {
    final arts = [
      for (final l in ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']) levelArt(l),
    ];
    expect(arts.contains(null), isFalse);
    expect(arts.toSet(), hasLength(6));
    expect(levelArt('N5'), isNull);
    expect(levelArt('HSK2'), isNull);
  });

  testWidgets('the icon shows its level and no dark colour', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: Center(child: DeckLevelIcon(level: 'HSK3')),
      ),
    );
    expect(find.text('HSK3'), findsOneWidget, reason: 'non-CEFR scales are drawn with a label');
    for (final tone in DeckLevelIcon.tones) {
      expect(HSLColor.fromColor(tone).lightness, greaterThan(0.45));
    }
    expect(tester.takeException(), isNull);
  });
}
