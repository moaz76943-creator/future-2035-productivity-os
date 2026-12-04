import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/design_system/tokens.dart';

void main() {
  test('Palette.swatches are all unique colours', () {
    final values = Palette.swatches.map((c) => c.toARGB32()).toList();
    expect(values.toSet().length, values.length, reason: 'duplicate swatch in $values');
    expect(values.length, equals(12));
  });

  test('Palette.swatches are fully opaque', () {
    for (final c in Palette.swatches) {
      expect(c.a, 1.0);
    }
  });

  test('legacy saved colours map to a swatch, exact ones to themselves', () {
    for (var i = 0; i < Palette.swatches.length; i++) {
      expect(Palette.swatchIndexFor(Palette.swatches[i].toARGB32()), i);
    }
    // Old default teal -> nearest new teal; old coral -> a red/orange swatch.
    expect(Palette.swatchIndexFor(0xFF0D7A7E), 4);
    expect(Palette.swatchIndexFor(0xFFFF6B5E), inInclusiveRange(0, 1));
  });
}
