import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/design_system/tokens.dart';

void main() {
  test('Palette.swatches are all unique colours', () {
    final values = Palette.swatches.map((c) => c.toARGB32()).toList();
    expect(values.toSet().length, values.length, reason: 'duplicate swatch in $values');
    expect(values.length, greaterThanOrEqualTo(10));
  });

  test('Palette.swatches are fully opaque', () {
    for (final c in Palette.swatches) {
      expect(c.a, 1.0);
    }
  });
}
