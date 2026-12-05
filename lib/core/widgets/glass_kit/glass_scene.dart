import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';
import 'glass_art.dart';

/// Soft scenery behind a glass page: the vertical light landscape, anchored to
/// the top and cover-fitted (cropped, never stretched).
class GlassSceneBackdrop extends StatelessWidget {
  const GlassSceneBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: DeepFocusVisuals.pearl),
        Image.asset(
          GlassArt.verticalBg.asset,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.high,
          isAntiAlias: true,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const ColoredBox(color: DeepFocusVisuals.pearl),
        ),
        child,
      ],
    );
  }
}

/// Top of a scrolling glass page: the lake banner (soft at its lower edge) and
/// the blossom branch in the reading-start corner, with [child] (the header
/// card) laid over them. Scrolls away with the page.
class GlassSceneTop extends StatelessWidget {
  const GlassSceneTop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final banner = w / GlassArt.lakeBanner.aspectRatio;
        return Stack(
          children: [
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (rect) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.white, Colors.white, Color(0x00FFFFFF)],
                      stops: [0, 0.72, 1],
                    ).createShader(rect),
                    child: GlassArtImage(
                      GlassArt.lakeBanner,
                      width: w,
                      fit: BoxFit.cover,
                      mirrorInRtl: true,
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: 0,
              start: 0,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: GlassArtImage(GlassArt.blossomCorner, width: w * 0.36, mirrorInRtl: true),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: banner + top),
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, top + 10, 20, 8),
                child: child,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Bottom decoration for a floating action button: the lotus and stones sit
/// behind [child] and let touches through. Use it as the page's floating
/// button with `FloatingActionButtonLocation.centerFloat`.
class GlassSceneBottom extends StatelessWidget {
  const GlassSceneBottom({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return SizedBox(
      width: w,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          IgnorePointer(
            child: ExcludeSemantics(
              child: GlassArtImage(GlassArt.lotusBottom, width: w, mirrorInRtl: true),
            ),
          ),
          Padding(padding: const EdgeInsets.only(bottom: 16), child: child),
        ],
      ),
    );
  }
}
