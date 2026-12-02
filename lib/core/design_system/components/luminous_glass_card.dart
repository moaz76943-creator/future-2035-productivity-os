import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../tokens.dart';
import 'surfaces.dart';

export 'luminous_choice_chip.dart';

/// Unified luminous glass card for light mode so rows, actions, and
/// selection states feel cohesive while preserving dark/aurora rendering.
///
/// Drop-in replacement for [LuxCard]: it accepts the same optional
/// parameters ([accent], [radius], [elevated], [color], [glass],
/// [semanticLabel], [onLongPress]) so screens can adopt it unchanged.
class LuminousGlassCard extends StatelessWidget {
  const LuminousGlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.accentColor,
    this.accent,
    this.padding = const EdgeInsetsDirectional.all(Space.md),
    this.radius = Radii.lg,
    this.muted = false,
    this.selected = false,
    this.elevated = true,
    this.glass = true,
    this.color,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? accentColor;

  /// Alias of [accentColor] (the [LuxCard] spelling).
  final Color? accent;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool muted;
  final bool selected;
  final bool elevated;

  /// Kept for [LuxCard] compatibility; light mode is always luminous glass.
  final bool glass;

  /// Optional solid tint blended into the glass.
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    final tintOrNull = accentColor ?? accent;
    if (lux.isDark) {
      return LuxCard(
        glass: glass,
        padding: padding,
        onTap: onTap,
        onLongPress: onLongPress,
        accent: tintOrNull,
        radius: radius,
        elevated: elevated,
        color: color,
        semanticLabel: semanticLabel,
        child: child,
      );
    }

    final tint = tintOrNull ?? ModuleHue.focus.a;
    final br = BorderRadius.circular(radius);
    final base = color ?? lux.surface;
    final interactive = onTap != null || onLongPress != null;
    final pearl = muted ? 0.82 : 0.94;
    const slate = Color(0xFF1F4A55);

    final card = Material(
      color: Colors.transparent,
      borderRadius: br,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: br,
          // Pearlescent white with only a whisper of accent in one corner.
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              Color.alphaBlend(tint.withValues(alpha: selected ? 0.10 : 0.06), base)
                  .withValues(alpha: pearl),
              Colors.white.withValues(alpha: pearl),
            ],
          ),
          border: Border.all(
            color: selected
                ? tint.withValues(alpha: 0.60)
                : Color.alphaBlend(tint.withValues(alpha: 0.10), Colors.white)
                    .withValues(alpha: 0.85),
            width: selected ? 1.5 : 1,
          ),
          boxShadow: elevated
              ? [
                  BoxShadow(
                    color: slate.withValues(alpha: 0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: slate.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: interactive
            ? InkWell(
                borderRadius: br,
                onTap: onTap,
                onLongPress: onLongPress,
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );
    if (semanticLabel == null) return card;
    return Semantics(label: semanticLabel, button: onTap != null, container: true, child: card);
  }
}
