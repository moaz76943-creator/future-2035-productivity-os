import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';
import 'glass_surface.dart';

/// Section title as a compact pill: snowy glass with the lightest aqua touch,
/// only as wide as its text. [trailing] sits after the title (e.g. a count).
/// [GlassTitleBar] aligns it at the reading start.
class GlassSectionHeader extends StatelessWidget {
  const GlassSectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: GlassSurface(
        radius: DeepFocusVisuals.pillRadius,
        aquaTouch: true,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 7, 16, 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: DeepFocusVisuals.inkDeep, fontWeight: FontWeight.w700),
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 10), trailing!],
          ],
        ),
      ),
    );
  }
}

/// Thin aqua rule with a gold diamond in the middle.
class GlassDivider extends StatelessWidget {
  const GlassDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              DeepFocusVisuals.aqua.withValues(alpha: 0),
              DeepFocusVisuals.aqua,
              DeepFocusVisuals.aqua.withValues(alpha: 0),
            ],
          ),
        ),
        child: const SizedBox(height: 1.5),
      ),
    );
    return ExcludeSemantics(child: Row(children: [line, const _GoldDiamond(size: 10), line]));
  }
}

class _GoldDiamond extends StatelessWidget {
  const _GoldDiamond({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Transform.rotate(
        angle: 0.785398,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: DeepFocusVisuals.gold,
            borderRadius: BorderRadius.circular(2),
            boxShadow: [
              BoxShadow(color: DeepFocusVisuals.gold.withValues(alpha: 0.6), blurRadius: 6),
            ],
          ),
          child: SizedBox.square(dimension: size * 0.7),
        ),
      ),
    );
  }
}
