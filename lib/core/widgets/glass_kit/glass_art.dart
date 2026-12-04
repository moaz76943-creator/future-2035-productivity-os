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

  headerFlashcards(DeepFocusAssets.headerFlashcards, 720, 591),
  dailyLightning(DeepFocusAssets.dailyLightning, 512, 497),
  dailyCalendar(DeepFocusAssets.dailyCalendar, 478, 512),
  startPill(DeepFocusAssets.startNowButton, 900, 274),
  playButton(DeepFocusAssets.playButtonGlass, 512, 507),
  newGroupPill(DeepFocusAssets.newGroupButton, 1000, 290),
  readyDecks(DeepFocusAssets.readyDecksIcon, 512, 509),
  learnLanguages(DeepFocusAssets.learnLanguagesIcon, 512, 459),
  cardFrame(DeepFocusAssets.glassCardFrame, 640, 624),

  navFocus(DeepFocusAssets.navFocusGlass, 432, 512),
  navFlashcards(DeepFocusAssets.navFlashcardsGlass, 512, 455),
  navTasks(DeepFocusAssets.navTasksGlass, 510, 512),

  lakeBanner(DeepFocusAssets.sceneryLakeBanner, 1600, 533),
  verticalBg(DeepFocusAssets.sceneryVerticalBg, 851, 1847),
  blossomCorner(DeepFocusAssets.decorBlossomCorner, 1100, 650),
  lotusBottom(DeepFocusAssets.decorLotusBottom, 1400, 452);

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
    this.semanticLabel,
  });

  final GlassArt art;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Null = decorative (hidden from screen readers).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final w = width ?? (height == null ? null : height! * art.aspectRatio);
    final h = height ?? (width == null ? null : width! / art.aspectRatio);
    return SizedBox(
      width: w,
      height: h,
      child: Image.asset(
        art.asset,
        fit: fit,
        filterQuality: FilterQuality.high,
        isAntiAlias: true,
        gaplessPlayback: true,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
      ),
    );
  }
}
