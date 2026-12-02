import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../tokens.dart';
import 'surfaces.dart';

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
    final baseAlpha = muted ? 0.56 : (selected ? 0.84 : 0.74);
    final borderAlpha = selected ? 0.90 : (muted ? 0.40 : 0.68);
    final base = color ?? lux.surface;
    final interactive = onTap != null || onLongPress != null;

    final card = Material(
      color: Colors.transparent,
      borderRadius: br,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: br,
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              Colors.white.withValues(alpha: (baseAlpha + 0.14).clamp(0.0, 0.96)),
              base.withValues(alpha: baseAlpha.clamp(0.0, 0.92)),
              tint.withValues(alpha: selected ? 0.16 : (muted ? 0.05 : 0.10)),
            ],
          ),
          border: Border.all(
            color: selected
                ? tint.withValues(alpha: 0.72)
                : Colors.white.withValues(alpha: borderAlpha),
            width: selected ? 1.5 : 1.2,
          ),
          boxShadow: elevated
              ? [
                  BoxShadow(
                    color: tint.withValues(alpha: selected ? 0.16 : (muted ? 0.04 : 0.09)),
                    blurRadius: selected ? 18 : 14,
                    offset: const Offset(0, 6),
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

/// Luminous glass choice chip for interactive tabs, filters, and presets.
class LuminousChoiceChip extends StatelessWidget {
  const LuminousChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.accentColor,
    this.tooltip,
    this.avatar,
    this.showCheckmark = false,
    this.selectedColor,
  });

  final Widget label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Color? accentColor;
  final String? tooltip;
  final Widget? avatar;
  final bool showCheckmark;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final tint = accentColor ?? Theme.of(context).colorScheme.primary;
    final activeBg =
        selectedColor ??
        Color.alphaBlend(tint.withValues(alpha: 0.16), Colors.white.withValues(alpha: 0.88));
    return ChoiceChip(
      label: label,
      avatar: avatar,
      tooltip: tooltip,
      selected: selected,
      onSelected: onSelected,
      showCheckmark: showCheckmark,
      selectedColor: activeBg,
      backgroundColor: Colors.white.withValues(alpha: 0.56),
      side: BorderSide(
        color: selected ? tint.withValues(alpha: 0.72) : Colors.white.withValues(alpha: 0.75),
        width: selected ? 1.4 : 1.0,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.pill)),
    );
  }
}
