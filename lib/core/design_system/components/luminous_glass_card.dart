import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../tokens.dart';
import 'surfaces.dart';

/// Unified luminous glass card for light mode so rows, actions, and
/// selection states feel cohesive while preserving dark/aurora rendering.
class LuminousGlassCard extends StatelessWidget {
  const LuminousGlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.accentColor,
    this.accent,
    this.padding = const EdgeInsets.all(Space.md),
    this.radius = Radii.lg,
    this.elevated = true,
    this.semanticLabel,
    this.color,
    this.glass = true,
    this.muted = false,
    this.selected = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? accentColor;

  /// Legacy alias of [accentColor] (LuxCard naming).
  final Color? accent;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool elevated;
  final String? semanticLabel;

  /// Explicit fill; when set the plain LuxCard surface is used.
  final Color? color;
  final bool glass;
  final bool muted;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    final hue = accent ?? accentColor;
    if (lux.isDark || color != null) {
      return LuxCard(
        glass: glass,
        padding: padding,
        onTap: onTap,
        onLongPress: onLongPress,
        accent: hue,
        radius: radius,
        elevated: elevated,
        semanticLabel: semanticLabel,
        color: color,
        child: child,
      );
    }

    final tint = hue ?? ModuleHue.focus.a;
    final br = BorderRadius.circular(radius);
    final baseAlpha = muted ? 0.56 : (selected ? 0.84 : 0.74);
    final borderAlpha = selected ? 0.90 : (muted ? 0.40 : 0.68);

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
              lux.surface.withValues(alpha: baseAlpha.clamp(0.0, 0.92)),
              tint.withValues(alpha: selected ? 0.16 : (muted ? 0.05 : 0.10)),
            ],
          ),
          border: Border.all(
            color: selected
                ? tint.withValues(alpha: 0.72)
                : Colors.white.withValues(alpha: borderAlpha),
            width: selected ? 1.5 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: tint.withValues(alpha: selected ? 0.16 : (muted ? 0.04 : 0.09)),
              blurRadius: selected ? 18 : 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: onTap == null && onLongPress == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                borderRadius: br,
                onTap: onTap,
                onLongPress: onLongPress,
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
    if (semanticLabel == null) return card;
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      child: card,
    );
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
  });

  final Widget? avatar;
  final Widget label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final Color? accentColor;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final tint = accentColor ?? Theme.of(context).colorScheme.primary;
    final activeBg = Color.alphaBlend(
      tint.withValues(alpha: 0.16),
      Colors.white.withValues(alpha: 0.88),
    );
    return ChoiceChip(
      avatar: avatar,
      label: label,
      tooltip: tooltip,
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
      selectedColor: activeBg,
      backgroundColor: Colors.white.withValues(alpha: 0.56),
      side: BorderSide(
        color: selected
            ? tint.withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.75),
        width: selected ? 1.4 : 1.0,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
    );
  }
}
