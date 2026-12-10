import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/app_theme.dart' show AppFonts;
import '../domain/reading_style.dart';

/// Locale of a BCP-47 [tag] ('zh-Hant' keeps its script).
Locale readingLocale(String tag) {
  final parts = tag.split(RegExp('[-_]'));
  String? script;
  for (final p in parts.skip(1)) {
    if (p.length == 4) script = '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}';
  }
  return Locale.fromSubtags(languageCode: parts.first.toLowerCase(), scriptCode: script);
}

/// Text style of the page for language [tag]: the chosen font (or, on
/// "automatic", the bundled font that suits the writing system), size,
/// weight and spacing. Letter spacing is skipped for joined scripts.
TextStyle readingTextStyle(ReadingStyle s, String tag) {
  final locale = readingLocale(tag);
  final primary = AppFonts.primaryFor(locale);
  final fallback = AppFonts.fallbackFor(locale);
  final (family, fall) = switch (s.font) {
    ReadingFont.auto => (primary, fallback),
    ReadingFont.readex => (AppFonts.arabic, fallback),
    ReadingFont.manrope => (AppFonts.latin, fallback),
    ReadingFont.serif => ('serif', fallback),
    ReadingFont.sans => ('sans-serif', fallback),
  };
  return TextStyle(
    fontFamily: family,
    fontFamilyFallback: fall,
    fontSize: s.fontSize,
    fontWeight: FontWeight.values[((s.weight ~/ 100) - 1).clamp(0, 8)],
    height: s.lineHeight * AppFonts.lineHeightFactor(locale),
    letterSpacing: AppFonts.allowsTracking(locale) ? s.letterSpacing : 0,
    wordSpacing: s.wordSpacing,
    color: s.inkColor,
  );
}
