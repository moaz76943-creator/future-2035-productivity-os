import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/design_system/app_theme.dart';
import 'package:future_os/features/engagement/presentation/pride_card_image.dart';
import 'package:future_os/features/flashcards/presentation/game_share_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('both theme variants stay light and have distinct surfaces', () {
    final themes = [
      for (final soft in [false, true])
        AppTheme.build(brightness: Brightness.light, locale: const Locale('ar'), soft: soft),
    ];
    for (final theme in themes) {
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor.computeLuminance(), greaterThan(0.75));
    }
    expect(themes.first.scaffoldBackgroundColor, isNot(themes.last.scaffoldBackgroundColor));
  });

  test('share cards encode as PNG in either text direction', () async {
    const accent = Color(0xFF087A71);
    final cards = [
      await GameShareCard.render(title: 'Review', score: '10', detail: '10/10', accent: accent),
      await PrideCardImage.render(value: 'هدف', accent: accent, direction: TextDirection.rtl),
    ];
    for (final bytes in cards) {
      expect(bytes.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
    }
  });
}
