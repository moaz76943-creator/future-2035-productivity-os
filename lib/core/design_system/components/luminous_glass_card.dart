import 'package:flutter/material.dart';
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
    this.accentColor,
    this.padding = const EdgeInsetsDirectional.all(Space.md),
    this.muted = false,
    this.selected = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? accentColor;
  final EdgeInsetsGeometry padding;
  final bool muted;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    if (lux.isDark) {
      return LuxCard(
        glass: true,
        padding: padding,
        onTap: onTap,
        accent: accentColor,
        child: child,
      );
    }

    final tint = accentColor ?? ModuleHue.home.a;
    final radius = BorderRadius.circular(Radii.lg);
    final baseAlpha = muted ? 0.56 : (selected ? 0.84 : 0.74);
    final borderAlpha = selected ? 0.90 : (muted ? 0.40 : 0.68);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: radius,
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
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                borderRadius: radius,
                onTap: onTap,
                child: Padding(padding: padding, child: child),
              ),
      ),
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
  });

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
