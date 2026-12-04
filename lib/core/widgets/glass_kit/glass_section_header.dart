import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';

/// Section title bar (language sections etc.): a pearl→glass bar with a gold
/// diamond at the reading start, drawn in code so the title can be any text
/// and any length. [trailing] sits at the reading end (e.g. a count badge).
class GlassSectionHeader extends StatelessWidget {
  const GlassSectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
            colors: [DeepFocusVisuals.pearl, DeepFocusVisuals.glassBlue],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: DeepFocusVisuals.aqua.withValues(alpha: 0.55)),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
          child: Row(
            children: [
              const _GoldDiamond(size: 12),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: DeepFocusVisuals.inkDeep,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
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
    return ExcludeSemantics(
      child: Row(children: [line, const _GoldDiamond(size: 10), line]),
    );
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
