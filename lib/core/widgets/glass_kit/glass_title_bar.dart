import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';
import 'glass_art.dart';

/// Language-section title bar: the glass bar art (gem at the reading start,
/// mirrored in RTL) with the title and an optional [trailing] widget on top.
/// [GlassSectionHeader] is the code-drawn variant for places without art.
class GlassTitleBar extends StatelessWidget {
  const GlassTitleBar({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    const art = GlassArt.languageTitleBar;
    return Semantics(
      header: true,
      child: AspectRatio(
        aspectRatio: art.aspectRatio,
        child: LayoutBuilder(
          builder: (context, box) {
            final h = box.maxHeight;
            return Stack(
              fit: StackFit.expand,
              children: [
                const GlassArtImage(art, fit: BoxFit.fill, mirrorInRtl: true),
                Padding(
                  // Clear the gem on the start side, the arrow tip on the end.
                  padding: EdgeInsetsDirectional.fromSTEB(h * 0.62, 0, h * 0.5, 0),
                  child: Row(
                    children: [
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
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Ornamental gold divider (picture); [GlassDivider] is the code-drawn rule.
class GlassArtDivider extends StatelessWidget {
  const GlassArtDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 1000 / 141,
        child: GlassArtImage(GlassArt.goldDivider, fit: BoxFit.fill),
      ),
    );
  }
}

/// Count badge on glass art ([GlassArt.badgeCount] or [GlassArt.badgeNew]).
/// Ratio-locked by [height]; the label (formatted by the caller) shrinks to fit.
class GlassArtBadge extends StatelessWidget {
  const GlassArtBadge({
    super.key,
    required this.label,
    this.art = GlassArt.badgeCount,
    this.height = 28,
  });

  final String label;
  final GlassArt art;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: height * art.aspectRatio,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GlassArtImage(art, fit: BoxFit.fill),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: height * 0.55),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Text(
                    label,
                    key: ValueKey(label),
                    maxLines: 1,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: DeepFocusVisuals.inkDeep,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
