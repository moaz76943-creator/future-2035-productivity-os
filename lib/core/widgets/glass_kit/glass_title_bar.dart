import 'package:material_ui/material_ui.dart';

import 'glass_art.dart';
import 'glass_section_header.dart';

/// Language-section title: a compact snowy-glass pill ([GlassSectionHeader])
/// at the reading start, then the thin gold rule running on across the rest of
/// the width. RTL mirrors by itself (the pill at the right, the rule fading
/// out to the left).
class GlassTitleBar extends StatelessWidget {
  const GlassTitleBar({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: GlassSectionHeader(title: title, trailing: trailing),
        ),
        const SizedBox(width: 8),
        const Expanded(child: GlassArtRule()),
      ],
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

/// The gold divider's line half (the diamond left out) stretched to any
/// width: a thin gold rule that fades out at the reading end.
class GlassArtRule extends StatelessWidget {
  const GlassArtRule({super.key, this.height = 12});

  final double height;

  /// Share of the picture's width kept: the line beyond the diamond.
  static const double _kept = 0.42;

  @override
  Widget build(BuildContext context) {
    const art = GlassArt.goldDivider;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: FittedBox(
          fit: BoxFit.fill,
          child: ClipRect(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              widthFactor: _kept,
              child: GlassArtImage(
                art,
                width: art.width.toDouble(),
                fit: BoxFit.fill,
                mirrorInRtl: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
