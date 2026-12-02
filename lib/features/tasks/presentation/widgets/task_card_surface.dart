import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/components/surfaces.dart';
import '../../../../core/design_system/tokens.dart';

import '../../../../core/design_system/components/luminous_glass_card.dart';
/// Soft luminous glass surface for task rows in light mode while keeping
/// text contrast high and preserving standard glass on dark/aurora mode.
class TaskCardSurface extends StatelessWidget {
  const TaskCardSurface({
    super.key,
    required this.child,
    required this.onTap,
    required this.accentColor,
    required this.done,
  });

  final Widget child;
  final VoidCallback onTap;
  final Color? accentColor;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    if (lux.isDark) {
      return LuminousGlassCard(
        accentColor: ModuleHue.tasks.a,
        glass: true,
        padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.sm, Space.md, Space.sm),
        onTap: onTap,
        accent: accentColor,
        child: child,
      );
    }

    final tint = accentColor ?? ModuleHue.tasks.a;
    final radius = BorderRadius.circular(Radii.lg);
    final fillAlpha = done ? 0.54 : 0.72;
    final borderAlpha = done ? 0.35 : 0.62;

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
              Colors.white.withValues(alpha: fillAlpha + 0.14),
              lux.surface.withValues(alpha: fillAlpha),
              tint.withValues(alpha: done ? 0.05 : 0.11),
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: borderAlpha),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: tint.withValues(alpha: done ? 0.04 : 0.10),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
            if (accentColor != null)
              BoxShadow(
                color: accentColor!.withValues(alpha: 0.14),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.sm, Space.md, Space.sm),
            child: child,
          ),
        ),
      ),
    );
  }
}
