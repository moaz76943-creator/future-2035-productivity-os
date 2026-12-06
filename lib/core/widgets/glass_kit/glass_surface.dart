import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';

/// The one calm background of every box on a glass page: snowy white glass,
/// the same look as the header card and the daily-round card. Drawn in code
/// (no stretched pictures), so nothing bends or crosses the text; the only
/// colour on top of it comes from the 3D icons, covers, rings and badges.
abstract final class SnowGlass {
  /// White at 86% fading to a frosted blue-white at 74%.
  static const Color top = Color.fromRGBO(255, 255, 255, 0.86);
  static const Color bottom = Color.fromRGBO(245, 251, 255, 0.74);

  /// Thin pearl-white rim.
  static const Color rim = Color.fromRGBO(255, 255, 255, 0.95);
  static const double rimWidth = 1.2;

  /// Pale aqua-grey light shadow (never dark).
  static const Color shadowColor = Color.fromRGBO(127, 184, 214, 0.20);

  static const double radius = 22;

  /// [aquaTouch] adds a very light aqua wash at the end of the gradient (title
  /// bars); [shadow] turns the soft lift off for small inline surfaces.
  static BoxDecoration decoration({
    double radius = SnowGlass.radius,
    bool aquaTouch = false,
    bool shadow = true,
  }) {
    final end = aquaTouch
        ? Color.alphaBlend(DeepFocusVisuals.aqua.withValues(alpha: 0.16), bottom)
        : bottom;
    return BoxDecoration(
      gradient: LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [top, end],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: rim, width: rimWidth),
      boxShadow: shadow
          ? const [BoxShadow(color: shadowColor, blurRadius: 18, offset: Offset(0, 6))]
          : null,
    );
  }
}

/// A snowy glass box around [child]. It fills tight constraints (so two tiles
/// in a stretched row share one height) and otherwise wraps its content.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.radius = SnowGlass.radius,
    this.aquaTouch = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool aquaTouch;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: SnowGlass.decoration(radius: radius, aquaTouch: aquaTouch),
      child: Padding(padding: padding, child: child),
    );
  }
}
