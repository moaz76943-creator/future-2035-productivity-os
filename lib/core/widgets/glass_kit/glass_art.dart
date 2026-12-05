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
  newGroupPill(DeepFocusAssets.newGroupButton, 1000, 290),
  readyDecks(DeepFocusAssets.readyDecksIcon, 512, 509),
  learnLanguages(DeepFocusAssets.learnLanguagesIcon, 512, 498),
  cardFrame(DeepFocusAssets.glassCardFrame, 640, 624),
  playGlow(DeepFocusAssets.playButtonGlow, 512, 492),
  optionsButton(DeepFocusAssets.optionsButtonGlass, 364, 640),

  languageTitleBar(DeepFocusAssets.languageTitleBar, 1000, 213),
  goldDivider(DeepFocusAssets.goldDivider, 1000, 141),
  quickCardLanguages(DeepFocusAssets.quickCardLanguagesBg, 1000, 267),
  quickCardReadyDecks(DeepFocusAssets.quickCardReadyDecksBg, 1000, 302),
  badgeCount(DeepFocusAssets.badgeCountPill, 640, 224),
  badgeNew(DeepFocusAssets.badgeNewPill, 640, 204),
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
    return SizedBox(
      width: w,
      height: h,
      child: Image.asset(
        art.asset,
        fit: fit,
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
