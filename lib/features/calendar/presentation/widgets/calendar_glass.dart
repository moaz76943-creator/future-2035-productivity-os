import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/tokens.dart';

/// Fixed bright palette of the luminous Calendar (never dark, never black).
abstract final class CalendarColors {
  static const backdropTop = Color(0xFFDFF3FB);
  static const backdropBottom = Color(0xFFECF8FD);
  static const tealDeep = Color(0xFF0F766E);
  static const tealLight = Color(0xFF14B8A6);
  static const ink = Color(0xFF164E63);
  static const aquaStrip = Color(0xFFDDF1F8);

  /// Page backdrop: flat pale aqua under the header, so the header artwork
  /// fades into it without a visible seam, then a slow lift to the lighter tone.
  static const backdrop = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backdropTop, backdropTop, backdropBottom],
    stops: [0, 0.34, 1],
  );
}

/// Glossy 3D teal surface: deep-to-light gradient, a soft top specular
/// highlight, a thin light rim and a teal glow. Used for the active view tab,
/// the selected day and the primary call to action.
class GlossyTeal extends StatelessWidget {
  const GlossyTeal({
    super.key,
    required this.child,
    this.circle = false,
    this.radius = Radii.pill,
    this.glow = 1,
    this.padding = EdgeInsets.zero,
    this.alignment = Alignment.center,
    this.width,
    this.height,
  });

  final Widget child;
  final bool circle;
  final double radius;
  final double glow;
  final EdgeInsetsGeometry padding;
  final AlignmentGeometry alignment;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final shape = circle ? BoxShape.circle : BoxShape.rectangle;
    final br = circle ? null : BorderRadius.circular(radius);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: br,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [CalendarColors.tealLight, CalendarColors.tealDeep],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 1),
        boxShadow: [
          BoxShadow(
            color: CalendarColors.tealLight.withValues(alpha: 0.45 * glow),
            blurRadius: 16 * glow,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: CalendarColors.tealDeep.withValues(alpha: 0.22 * glow),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        shape: shape,
        borderRadius: br,
        // Specular highlight on the upper half only.
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [Colors.white.withValues(alpha: 0.38), Colors.white.withValues(alpha: 0)],
        ),
      ),
      alignment: alignment,
      padding: padding,
      child: child,
    );
  }
}

/// Frosted luminous pill: translucent white, bright rim, soft aqua shadow.
class FrostedPill extends StatelessWidget {
  const FrostedPill({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: Space.md),
    this.minHeight = kMinTouchTarget,
    this.minWidth = kMinTouchTarget,
    this.alpha = 0.78,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double minHeight;
  final double minWidth;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(Radii.pill);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: br,
        color: Colors.white.withValues(alpha: alpha),
        border: Border.all(color: Colors.white.withValues(alpha: 0.95), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: CalendarColors.tealDeep.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: br,
        child: InkWell(
          onTap: onTap,
          borderRadius: br,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight, minWidth: minWidth),
            child: Padding(
              padding: padding,
              child: Center(widthFactor: 1, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
