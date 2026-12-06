import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/components/surfaces.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/widgets/glass_kit/glass_tone_surface.dart';

/// Soft luminous glass surface for task rows in light mode while keeping
/// text contrast high and preserving standard glass on dark/aurora mode.
class TaskCardSurface extends StatelessWidget {
  const TaskCardSurface({
    super.key,
    required this.child,
    required this.onTap,
    required this.accentColor,
    required this.done,
    this.tone,
  });

  final Widget child;
  final VoidCallback onTap;
  final Color? accentColor;
  final bool done;

  /// The card colour the user picked; null = the plain white card.
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    if (tone != null && !lux.isDark) return _toneCard(tone!);
    if (lux.isDark) {
      return LuxCard(
        glass: true,
        padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.sm, Space.md, Space.sm),
        onTap: onTap,
        accent: accentColor,
        child: child,
      );
    }

    final tint = accentColor ?? ModuleHue.tasks.a;
    final radius = BorderRadius.circular(Radii.lg);
    // The plain card is clean white like the flashcard rows; only a priority
    // adds a faint tint.
    final fillAlpha = done ? 0.7 : 1.0;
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
              Colors.white.withValues(alpha: done ? 0.84 : 1.0),
              lux.surface.withValues(alpha: fillAlpha),
              accentColor == null
                  ? lux.surface.withValues(alpha: fillAlpha)
                  : Color.alphaBlend(
                      tint.withValues(alpha: done ? 0.05 : 0.11),
                      lux.surface.withValues(alpha: fillAlpha),
                    ),
            ],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: borderAlpha), width: 1.2),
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
        child: Semantics(
          button: true,
          enabled: true,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.sm, Space.md, Space.sm),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  Widget _toneCard(Color tone) => GlassToneSurface(
    tone: tone,
    done: done,
    onTap: onTap,
    padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.sm, Space.md, Space.sm),
    child: child,
  );
}
