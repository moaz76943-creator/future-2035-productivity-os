import 'dart:math' as math;
import 'dart:ui' show Color;

/// WCAG contrast helpers for the reading studio's colour guard.
abstract final class Contrast {
  static double _lin(double c) => c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

  static double luminance(Color c) =>
      0.2126 * _lin(c.r) + 0.7152 * _lin(c.g) + 0.0722 * _lin(c.b);

  /// Contrast ratio 1..21 between two colours.
  static double ratio(Color a, Color b) {
    final la = luminance(a);
    final lb = luminance(b);
    final hi = la > lb ? la : lb;
    final lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }

  /// Minimum for comfortable reading of body text (WCAG AA).
  static const minimum = 4.5;

  static bool readable(Color text, Color background) => ratio(text, background) >= minimum;

  /// Forces a custom background to a calm light tint: lightness at least 0.90,
  /// colour strength limited, so it can never become dark or loud.
  static Color lightTint(Color c) {
    final hsl = _toHsl(c);
    final l = hsl.$3 < 0.90 ? 0.90 : hsl.$3;
    final s = hsl.$2 > 0.45 ? 0.45 : hsl.$2;
    return _fromHsl(hsl.$1, s, l > 1 ? 1 : l);
  }

  static (double, double, double) _toHsl(Color c) {
    final r = c.r, g = c.g, b = c.b;
    final mx = [r, g, b].reduce((a, x) => a > x ? a : x);
    final mn = [r, g, b].reduce((a, x) => a < x ? a : x);
    final l = (mx + mn) / 2;
    if (mx == mn) return (0, 0, l);
    final d = mx - mn;
    final s = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn);
    double h;
    if (mx == r) {
      h = (g - b) / d + (g < b ? 6 : 0);
    } else if (mx == g) {
      h = (b - r) / d + 2;
    } else {
      h = (r - g) / d + 4;
    }
    return (h * 60, s, l);
  }

  static Color _fromHsl(double h, double s, double l) {
    final c = (1 - (2 * l - 1).abs()) * s;
    final hp = (h % 360) / 60;
    final x = c * (1 - (hp % 2 - 1).abs());
    final (r1, g1, b1) = switch (hp.floor()) {
      0 => (c, x, 0.0),
      1 => (x, c, 0.0),
      2 => (0.0, c, x),
      3 => (0.0, x, c),
      4 => (x, 0.0, c),
      _ => (c, 0.0, x),
    };
    final m = l - c / 2;
    return Color.from(alpha: 1, red: r1 + m, green: g1 + m, blue: b1 + m);
  }
}
