import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';

/// Every picture of the glass kit with its exact pixel size, so a box can be
/// sized to the art's own ratio (no stretch, no crop) before the file loads.
/// The pictures carry no text: labels, counters and rings are widgets.
///
/// Keep [width]/[height] equal to the file; `tool/check_assets.py` fails
/// otherwise.
enum GlassArt {
  deckEnglishB1(DeepFocusAssets.deckEnglishB1, 720, 585),
  deckDailyWords(DeepFocusAssets.deckDailyWords, 720, 479),
  deckChemistry(DeepFocusAssets.deckChemistry, 720, 563),
  deckWorldCapitals(DeepFocusAssets.deckWorldCapitals, 720, 609),

  ringTeal(DeepFocusAssets.ringArtTeal, 512, 499),
  ringLavender(DeepFocusAssets.ringArtLavender, 512, 500),
  ringMint(DeepFocusAssets.ringArtMint, 512, 505),

  navHome(DeepFocusAssets.navHomeGlass, 512, 482),
  navSpaces(DeepFocusAssets.navSpacesGlass, 512, 487),
  navFocus(DeepFocusAssets.navFocusGlass, 432, 512),
  navFlashcards(DeepFocusAssets.navFlashcardsGlass, 512, 455),
  navTasks(DeepFocusAssets.navTasksGlass, 510, 512),
  navActiveBg(DeepFocusAssets.navActiveItemBg, 1000, 301),

  lakeBanner(DeepFocusAssets.sceneryLakeBanner, 1600, 533),
  verticalBg(DeepFocusAssets.sceneryVerticalBg, 851, 1847),
  blueSilk(DeepFocusAssets.blueSilkBg, 851, 1848),
  blossomCorner(DeepFocusAssets.decorBlossomCorner, 1100, 650),
  lotusBottom(DeepFocusAssets.decorLotusBottom, 1400, 452),

  tasksBg(DeepFocusAssets.tasksVerticalBg, 1024, 1536),
  tasksJasmine(DeepFocusAssets.tasksJasmineBranch, 703, 292),
  tasksDome(DeepFocusAssets.tasksDomeBook, 1100, 706);

  const GlassArt(this.asset, this.width, this.height);

  final String asset;
  final int width;
  final int height;

  double get aspectRatio => width / height;
}

/// A glass-kit picture drawn at its own ratio. Give [width] or [height] (or
/// both, then it letterboxes with [fit]); the other side follows the ratio.
class GlassArtImage extends StatelessWidget {
  const GlassArtImage(
    this.art, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.mirrorInRtl = false,
    this.semanticLabel,
  });

  final GlassArt art;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Flip the picture in RTL (art with a side motif, e.g. the title bar's gem).
  final bool mirrorInRtl;

  /// Null = decorative (hidden from screen readers).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final w = width ?? (height == null ? null : height! * art.aspectRatio);
    final h = height ?? (width == null ? null : width! / art.aspectRatio);
    // Decode near display size, never above the file: a 512px nav icon
    // shown at 48dp or a 1600px banner on a small phone otherwise holds
    // a full bitmap in the image cache for every live surface.
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // Below dpr 2 the scaled decode visibly softens the art (goldens at
    // dpr 1: tasks 13.47% pixels, focus 2.10%) and the bitmap is already
    // small; the memory win lives on the dpr 2-3 phones that decode the
    // full file today, so only they take the resized decode.
    int? cachePx(double? display, int filePx) =>
        display == null || dpr < 2 ? null : (display * dpr).round().clamp(1, filePx);
    // The decode must cover what the fit actually paints: cover driven
    // by height paints wider than the box (cropped sides), so decoding
    // at box width upscales and blurs (goldens tasks/focus caught it).
    final neededWidth = (w != null && h != null)
        ? (fit == BoxFit.cover
              ? (w > h * art.aspectRatio ? w : h * art.aspectRatio)
              : (w < h * art.aspectRatio ? w : h * art.aspectRatio))
        : w;
    return SizedBox(
      width: w,
      height: h,
      child: Image.asset(
        art.asset,
        fit: fit,
        // One dimension only: setting both stretches the decode to the
        // box ratio and breaks letterboxing when the caller gave a box
        // whose ratio differs from the art (golden tasks/focus caught it).
        cacheWidth: neededWidth == null ? null : cachePx(neededWidth, art.width),
        cacheHeight: neededWidth == null ? cachePx(h, art.height) : null,
        matchTextDirection: mirrorInRtl,
        filterQuality: FilterQuality.high,
        isAntiAlias: true,
        gaplessPlayback: true,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
      ),
    );
  }
}
