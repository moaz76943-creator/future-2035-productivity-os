import 'dart:convert';
import 'dart:ui' show Color;

import 'contrast.dart';

/// Reading fonts: bundled families plus the phone's own serif and sans.
enum ReadingFont { auto, readex, manrope, serif, sans }

enum ReadingAlign { auto, center, justify }

/// Calm light page colours (never dark).
const readingBackgrounds = <int>[
  0xFFFFFFFF, // ceramic white
  0xFFFAF6EE, // quiet ivory
  0xFFF4F7FA, // icy grey
  0xFFF2F7F4, // pale mint
  0xFFF6F1E7, // paper sand
  0xFFF1F6FC, // light sky
];

/// Dark but never black ink colours.
const readingInks = <int>[
  0xFF1B2A4A, // deep navy
  0xFF2F3B4C, // slate
  0xFF3E2C23, // espresso
  0xFF1F3D2B, // forest
];

/// Soft pastel highlight pills.
const readingHighlights = <int>[
  0xFFFFE9A8, // butter
  0xFFCDEFD9, // mint
  0xFFCFE6FB, // sky
  0xFFF9D5DC, // rose
  0xFFE0D8F7, // lavender
];

/// How the text looks. Everything has a safe default and a clamp, so an old or
/// damaged saved value can never make the page unreadable.
class ReadingStyle {
  const ReadingStyle({
    this.font = ReadingFont.auto,
    this.fontSize = 22,
    this.weight = 400,
    this.lineHeight = 1.7,
    this.letterSpacing = 0,
    this.wordSpacing = 0,
    this.hPadding = 22,
    this.align = ReadingAlign.auto,
    this.background = 0xFFFAF6EE,
    this.ink = 0xFF1B2A4A,
    this.highlight = 0xFFFFE9A8,
    this.focusDim = true,
  });

  final ReadingFont font;
  final double fontSize;
  final int weight; // 400, 500, 600, 700
  final double lineHeight;
  final double letterSpacing;
  final double wordSpacing;
  final double hPadding;
  final ReadingAlign align;
  final int background;
  final int ink;
  final int highlight;
  final bool focusDim;

  Color get backgroundColor => Color(background);
  Color get inkColor => Color(ink);
  Color get highlightColor => Color(highlight);

  /// True when the ink can be read on the background.
  bool get readable => Contrast.readable(inkColor, backgroundColor);

  ReadingStyle copyWith({
    ReadingFont? font,
    double? fontSize,
    int? weight,
    double? lineHeight,
    double? letterSpacing,
    double? wordSpacing,
    double? hPadding,
    ReadingAlign? align,
    int? background,
    int? ink,
    int? highlight,
    bool? focusDim,
  }) => ReadingStyle(
    font: font ?? this.font,
    fontSize: fontSize ?? this.fontSize,
    weight: weight ?? this.weight,
    lineHeight: lineHeight ?? this.lineHeight,
    letterSpacing: letterSpacing ?? this.letterSpacing,
    wordSpacing: wordSpacing ?? this.wordSpacing,
    hPadding: hPadding ?? this.hPadding,
    align: align ?? this.align,
    background: background ?? this.background,
    ink: ink ?? this.ink,
    highlight: highlight ?? this.highlight,
    focusDim: focusDim ?? this.focusDim,
  );

  /// Applies a background (forced to a light tint) and, when the current ink
  /// would no longer be readable, the nearest readable ink.
  ReadingStyle withBackground(Color c) {
    final bg = Contrast.lightTint(c).toARGB32();
    final next = copyWith(background: bg);
    return next.readable ? next : next.copyWith(ink: _bestInk(Color(bg)));
  }

  /// Applies an ink colour only when it can be read on the background; the
  /// second value tells the caller whether it was accepted (Contrast Guard).
  (ReadingStyle, bool) withInk(Color c) {
    if (!Contrast.readable(c, backgroundColor)) return (this, false);
    return (copyWith(ink: c.toARGB32()), true);
  }

  static int _bestInk(Color bg) {
    var best = readingInks.first;
    var score = 0.0;
    for (final i in readingInks) {
      final r = Contrast.ratio(Color(i), bg);
      if (r > score) {
        score = r;
        best = i;
      }
    }
    return best;
  }

  Map<String, Object?> toJson() => {
    'font': font.name,
    'size': fontSize,
    'weight': weight,
    'lh': lineHeight,
    'ls': letterSpacing,
    'ws': wordSpacing,
    'pad': hPadding,
    'align': align.name,
    'bg': background,
    'ink': ink,
    'hl': highlight,
    'dim': focusDim,
  };

  String encode() => jsonEncode(toJson());

  static double _d(Object? v, double def, double lo, double hi) =>
      v is num ? v.toDouble().clamp(lo, hi) : def;

  static ReadingStyle decode(String? raw) {
    if (raw == null) return const ReadingStyle();
    try {
      final m = jsonDecode(raw);
      if (m is! Map) return const ReadingStyle();
      const d = ReadingStyle();
      final weight = m['weight'] is int ? m['weight'] as int : 400;
      final s = ReadingStyle(
        font: ReadingFont.values.asNameMap()[m['font']] ?? d.font,
        fontSize: _d(m['size'], d.fontSize, 14, 44),
        weight: const [400, 500, 600, 700].contains(weight) ? weight : 400,
        lineHeight: _d(m['lh'], d.lineHeight, 1.2, 2.6),
        letterSpacing: _d(m['ls'], d.letterSpacing, -0.5, 4),
        wordSpacing: _d(m['ws'], d.wordSpacing, 0, 12),
        hPadding: _d(m['pad'], d.hPadding, 8, 56),
        align: ReadingAlign.values.asNameMap()[m['align']] ?? d.align,
        background: m['bg'] is int ? Contrast.lightTint(Color(m['bg'] as int)).toARGB32() : d.background,
        ink: m['ink'] is int ? m['ink'] as int : d.ink,
        highlight: m['hl'] is int ? m['hl'] as int : d.highlight,
        focusDim: m['dim'] is bool ? m['dim'] as bool : d.focusDim,
      );
      return s.readable ? s : s.copyWith(ink: _bestInk(s.backgroundColor));
    } on Object {
      return const ReadingStyle();
    }
  }
}
