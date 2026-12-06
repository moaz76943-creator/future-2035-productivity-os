import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/design_system/tokens.dart';
import 'package:future_os/features/settings/data/settings_repository.dart';

void main() {
  test('new installs use the light brand green accent', () {
    expect(const AppSettings().accent, 'green');
    expect(AppAccents.of('green'), isNull); // the tuned default theme
    expect(AppAccents.of('violet'), const Color(0xFF7D70E0));
    expect(Palette.lagoon, const Color(0xFF34B88A));
  });

  test('installs saved with the old teal or deep green move to the brand green', () {
    expect(AppSettings.fromJson({'accent': 'violet'}).accent, 'green');
    expect(AppSettings.fromJson({'design': 2, 'accent': 'teal'}).accent, 'green');
    expect(AppSettings.fromJson({'design': 2, 'accent': 'green'}).accent, 'green');
    expect(AppSettings.fromJson({'accent': 'rose'}).accent, 'rose');
    expect(AppSettings.fromJson({'design': 2, 'accent': 'nonsense'}).accent, 'green');
  });

  test('a violet accent chosen after the change is kept', () {
    final saved = const AppSettings(accent: 'violet').toJson();
    expect(saved['design'], 2);
    expect(AppSettings.fromJson(saved).accent, 'violet');
  });
}
