import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/design_system/tokens.dart';

void main() {
  test('colour swatches are strictly unique', () {
    final values = Palette.swatches.map((c) => c.toARGB32()).toList();
    expect(values.toSet().length, values.length);
  });
}
