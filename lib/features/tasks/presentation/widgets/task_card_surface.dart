import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/components/surfaces.dart';
import '../../../../core/design_system/tokens.dart';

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

  /// Review-section look: a bright tone gradient, pearl rim, soft sheen and a
  /// tinted shadow. Text on it is white (the tile switches its palette).
  Widget _toneCard(Color tone) {
    final radius = BorderRadius.circular(Radii.lg);
    final washed = done ? 0.35 : 0.0;
    final top = Color.lerp(Color.lerp(tone, Colors.white, 0.22), Colors.white, washed)!;
    final bottom = Color.lerp(tone, Colors.white, washed)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: tone.withValues(alpha: done ? 0.14 : 0.28),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [top, bottom],
                  ),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 1.2),
                ),
              ),
            ),
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: Alignment.topCenter,
                heightFactor: 0.5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.26),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    Space.xs,
                    Space.sm,
                    Space.md,
                    Space.sm,
                  ),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
