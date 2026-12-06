import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';
import '../../design_system/components/surfaces.dart';
import '../../design_system/app_theme.dart';
import '../../design_system/tokens.dart';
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

/// The soft blue silk backdrop of Home, Focus, Spaces and Cards: one tall
/// picture, cover-fitted and anchored to the top (never stretched). The dark
/// theme keeps the plain aurora wash.
class SilkBackdrop extends StatelessWidget {
  const SilkBackdrop({super.key, required this.child, this.hue = ModuleHue.focus});

  final Widget child;
  final ModuleHue hue;

  static const _base = Color(0xFFE6F0FC);

  @override
  Widget build(BuildContext context) {
    if (context.lux.isDark) return AuroraBackground(hue: hue, intensity: 0.6, child: child);
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: _base),
        Image.asset(
          GlassArt.blueSilk.asset,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.high,
          isAntiAlias: true,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const ColoredBox(color: _base),
        ),
        child,
      ],
    );
  }
}

/// Top of a scrolling glass page: the lake banner (soft at its lower edge) and
/// the blossom branch in the reading-start corner, with [child] (the header
/// card) laid over them. Scrolls away with the page. The scene fills the
/// width; the header keeps [gutter] at its sides and is centred within
/// [maxContentWidth] (gutters included) on wide screens.
class GlassSceneTop extends StatelessWidget {
  const GlassSceneTop({
    super.key,
    required this.child,
    this.gutter = 20,
    this.maxContentWidth = double.infinity,
    this.sky = 40,
    this.bannerScale = 0.95,
    this.blossom = true,
  });

  /// Free sky above the header card, under the status bar.
  final double sky;

  /// Height of the lake picture as a share of its own ratio at full width (a taller
  /// value shows more of the scene).
  final double bannerScale;

  /// The blossom branch over the reading-start corner.
  final bool blossom;

  final Widget child;
  final double gutter;
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        // The lake and mountains stay visible above the header: it starts
        // [sky] below the status bar instead of covering the scenery.
        final banner = w / GlassArt.lakeBanner.aspectRatio * bannerScale;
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
                    child: blossom
                        ? GlassArtImage(
                            GlassArt.lakeBanner,
                            width: w,
                            height: banner + top,
                            fit: BoxFit.cover,
                            mirrorInRtl: true,
                          )
                        : _bareLake(w, banner + top),
                  ),
                ),
              ),
            ),
            if (blossom)
              PositionedDirectional(
                top: 0,
                start: 0,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: GlassArtImage(
                      GlassArt.blossomCorner,
                      width: w * 0.36,
                      mirrorInRtl: true,
                    ),
                  ),
                ),
              ),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: banner + top + sky.clamp(0, 40) / 2),
              child: Padding(
                padding: EdgeInsets.fromLTRB(gutter, top + sky, gutter, 10),
                child: Align(
                  alignment: AlignmentDirectional.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxContentWidth - 2 * gutter),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The lake picture without its blossom branch: the picture is shown larger and its
/// branch side (the reading start) falls outside the clip, so only lake, mountains
/// and sun remain.
Widget _bareLake(double w, double h) {
  const visible = 0.6;
  return ClipRect(
    child: SizedBox(
      width: w,
      height: h,
      child: OverflowBox(
        alignment: AlignmentDirectional.centerEnd,
        minWidth: w / visible,
        maxWidth: w / visible,
        minHeight: h,
        maxHeight: h,
        child: GlassArtImage(
          GlassArt.lakeBanner,
          width: w / visible,
          height: h,
          fit: BoxFit.cover,
          mirrorInRtl: true,
        ),
      ),
    ),
  );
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
