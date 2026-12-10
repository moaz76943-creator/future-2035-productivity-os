import 'dart:math' as math;

import 'package:future_os/features/focus/application/focus_prefs.dart';
import 'package:future_os/features/focus/presentation/focus_screen.dart';
import 'package:future_os/features/sounds/domain/nature_sound.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a saved colour or nature photo is read back, anything else is the default picture', () {
    final c = focusBgColors.first;
    expect(FocusBg.parse(FocusBg.colorKey(c)), isA<ColorBg>());
    expect(FocusBg.parse(FocusBg.sceneKey(NatureSound.ocean)), isA<SceneBg>());
    expect(FocusBg.parse('default'), isA<DefaultBg>());
    expect(FocusBg.parse(''), isA<DefaultBg>());
    expect(FocusBg.parse('cFF000000'), isA<DefaultBg>()); // not in the palette
    expect(FocusBg.parse('snope'), isA<DefaultBg>());
  });

  test('thunder is never offered as a timer background', () {
    expect(focusBgScenes.contains(NatureSound.storm), isFalse);
    expect(FocusBg.parse(FocusBg.sceneKey(NatureSound.storm)), isA<DefaultBg>());
    // Noise colours have no photo either.
    expect(FocusBg.parse(FocusBg.sceneKey(NatureSound.white)), isA<DefaultBg>());
  });

  test('white text keeps a contrast of 4.5 : 1 on every offered colour', () {
    double lin(int c) {
      final x = c / 255;
      return x <= 0.03928 ? x / 12.92 : math.pow((x + 0.055) / 1.055, 2.4).toDouble();
    }

    for (final v in focusBgColors) {
      final lum =
          0.2126 * lin((v >> 16) & 0xFF) + 0.7152 * lin((v >> 8) & 0xFF) + 0.0722 * lin(v & 0xFF);
      expect(1.05 / (lum + 0.05), greaterThanOrEqualTo(4.5), reason: v.toRadixString(16));
    }
  });

  test('the background choice survives a save and a load', () {
    final p = const FocusPrefs().copyWith(timerBg: FocusBg.colorKey(focusBgColors[2]));
    expect(FocusPrefs.fromJson(p.toJson()).timerBg, p.timerBg);
    expect(FocusPrefs.fromJson(const {}).timerBg, 'default');
  });
}
