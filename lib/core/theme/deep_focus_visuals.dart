import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// المسارات الرسمية الموحدة لأصول الهوية البصرية.
abstract final class DeepFocusAssets {
  static const String tuningConfig = 'assets/config/ui_tuning.json';
  static const String homeHeaderBg = 'assets/images/ui/home_header_sunrise.webp';
  static const String timerCircleBg = 'assets/images/ui/focus_timer_orb.webp';
  static const String quickFocusPlant = 'assets/images/ui/quick_focus_plant_banner.webp';
  static const String appMeshBg = 'assets/images/ui/app_bg_silk.webp';
  static const String tasksBg = 'assets/images/ui/tasks_bg_leaf.webp';
  static const String appLeafMark = 'assets/images/ui/app_logo_mark.webp';
  static const String focusFullscreenBg = 'assets/images/ui/focus_fullscreen_bg.webp';

  static const String quickTask = 'assets/images/home_cards/tasks.png';
  static const String quickNote = 'assets/images/home_cards/notes.png';
  static const String quickEvent = 'assets/images/home_cards/calendar.png';
  static const String quickGoal = 'assets/images/home_cards/goals.png';
  static const String homeHeaderMountains = 'assets/images/home_header/header_mountains.png';
  static const String bannerCalendar = 'assets/images/home_banners/calendar.png';
  static const String bannerGoals = 'assets/images/home_banners/goals.png';
  static const String bannerNotes = 'assets/images/home_banners/notes.png';
  static const String bannerHabits = 'assets/images/home_banners/habits.png';
  static const String bannerSounds = 'assets/images/home_banners/sounds.png';
  static const String quickFocus = 'assets/images/actions/action_focus.webp';
  static const String startMyDay = 'assets/images/actions/action_start_day.webp';

  // --- Glass kit (transparent WebP, trimmed; sizes live in `GlassArt`).
  // Deck covers.
  static const String deckEnglishB1 = 'assets/images/decks/deck_english_b1.webp';
  static const String deckDailyWords = 'assets/images/decks/deck_daily_english_words.webp';
  static const String deckChemistry = 'assets/images/decks/deck_chemistry.webp';
  static const String deckWorldCapitals = 'assets/images/decks/deck_world_capitals.webp';

  // Header icon, daily round and glass controls.
  static const String headerFlashcards = 'assets/images/glass/header_flashcards_icon.webp';
  static const String dailyLightning = 'assets/images/glass/daily_challenge_lightning.webp';
  static const String dailyCalendar = 'assets/images/glass/daily_calendar_icon.webp';
  static const String startNowButton = 'assets/images/glass/start_now_button.webp';
  static const String newGroupButton = 'assets/images/glass/new_group_button.webp';
  static const String readyDecksIcon = 'assets/images/glass/ready_decks_icon.webp';
  static const String learnLanguagesIcon = 'assets/images/glass/learn_languages_icon.webp';
  static const String glassCardFrame = 'assets/images/glass/glass_card_frame.webp';
  static const String playButtonGlow = 'assets/images/glass/play_button_glow.webp';
  static const String optionsButtonGlass = 'assets/images/glass/options_button_glass.webp';

  // Language sections, quick-card backgrounds and badges (text is always code).
  static const String languageTitleBar = 'assets/images/glass/language_title_bar.webp';
  static const String goldDivider = 'assets/images/glass/gold_divider.webp';
  static const String quickCardLanguagesBg = 'assets/images/glass/quick_card_languages_bg.webp';
  static const String quickCardReadyDecksBg = 'assets/images/glass/quick_card_ready_decks_bg.webp';
  static const String badgeCountPill = 'assets/images/glass/badge_count_pill.webp';
  static const String badgeNewPill = 'assets/images/glass/badge_new_pill.webp';

  // Static ring art (arc baked at about half): decoration only. Real progress
  // is `GlassProgressRing`, drawn in code.
  static const String ringArtTeal = 'assets/images/glass/ring_art_teal.webp';
  static const String ringArtLavender = 'assets/images/glass/ring_art_lavender.webp';
  static const String ringArtMint = 'assets/images/glass/ring_art_mint.webp';

  // Bottom-nav glass set (AppShell): five icons and the active-item backdrop.
  // The bar itself is a code-drawn GlassPanel (no stretched art).
  static const String navHomeGlass = 'assets/images/home_nav/nav_home_icon.webp';
  static const String navSpacesGlass = 'assets/images/home_nav/nav_spaces_icon.webp';
  static const String navFocusGlass = 'assets/images/home_nav/nav_focus_icon.webp';
  static const String navFlashcardsGlass = 'assets/images/home_nav/nav_flashcards_icon.webp';
  static const String navTasksGlass = 'assets/images/home_nav/nav_tasks_icon.webp';
  static const String navActiveItemBg = 'assets/images/home_nav/nav_active_item_bg.webp';

  // Scenery and ornaments.
  static const String sceneryLakeBanner = 'assets/images/scenery/scenery_lake_banner.webp';
  static const String sceneryVerticalBg = 'assets/images/scenery/scenery_vertical_bg.webp';
  static const String decorBlossomCorner = 'assets/images/scenery/decor_blossom_corner.webp';
  static const String decorLotusBottom = 'assets/images/scenery/decor_lotus_bottom.webp';

  // Tasks screen: tall light landscape, white jasmine branch (transparent) and the
  // glass dome over an open book (transparent) shown when the list is empty.
  static const String tasksVerticalBg = 'assets/images/scenery/tasks_vertical_bg.webp';
  static const String tasksJasmineBranch = 'assets/images/scenery/tasks_jasmine_branch.webp';
  static const String tasksDomeBook = 'assets/images/empty/tasks_dome_book.webp';

  static const String emptyTasks = 'assets/images/empty/empty_tasks.webp';
  static const String emptyFlashcards = 'assets/images/empty/empty_flashcards.webp';
  static const String emptyFocusHistory = 'assets/images/empty/empty_focus_history.webp';

  static const String spaceProjects = 'assets/images/spaces/space_projects.webp';
  static const String spaceFlashcards = 'assets/images/spaces/space_flashcards.webp';
  static const String spaceSounds = 'assets/images/spaces/space_sounds.webp';
  static const String spaceNotes = 'assets/images/spaces/space_notes.webp';
  static const String spaceGoals = 'assets/images/spaces/space_goals.webp';
  static const String spaceHabits = 'assets/images/spaces/space_habits.webp';
  static const String spaceInsights = 'assets/images/spaces/space_insights.webp';
  static const String spaceSearch = 'assets/images/spaces/space_search.webp';
  static const String spaceAssistant = 'assets/images/spaces/space_assistant.webp';
  static const String spaceSettings = 'assets/images/spaces/space_settings.webp';
  static const String spaceTrash = 'assets/images/spaces/space_trash.webp';
  static const String spaceHelp = 'assets/images/spaces/space_help.webp';
}

/// ثوابت الألوان والبطاقات الزجاجية (Future 2035 Organic Glass)
abstract final class DeepFocusVisuals {
  static const Color tealPrimary = Color(0xFF0D7A7E);
  static const Color tealBright = Color(0xFF14B8A6);
  static const Color aquaGlow = Color(0xFF14B8A6);
  static const Color emeraldAccent = Color(0xFF14B8A6);
  static const Color canvasLight = Color(0xFFF4F8FD);
  static const Color canvasSoft = Color(0xFFDFEBF8);
  // Approved palette board (pearl / glass / aqua / emerald / lavender / mint / gold / ink).
  static const Color pearl = Color(0xFFF4FAFF);
  static const Color glassBlue = Color(0xFFDFF2FE);
  static const Color aqua = Color(0xFF82DCE0);
  static const Color emerald = Color(0xFF087F80);
  static const Color lavender = Color(0xFFE9E3FF);
  static const Color mint = Color(0xFFBFEEDC);
  static const Color gold = Color(0xFFE9C36D);
  static const Color inkDeep = Color(0xFF173A43);
  static const double glassFillOpacity = 0.78;
  static const double glassBorderOpacity = 0.92;
  static const double glassBorderWidth = 1.2;
  static const Color textDark = Color(0xFF132A33);
  static const Color textMuted = Color(0xFF5A737E);

  static const double cardRadius = 22.0;
  static const double pillRadius = 999.0;

  /// Loads the shared design tuning document for tooling and runtime audits.
  static Future<Map<String, dynamic>> loadTuningConfig() async {
    final source = await rootBundle.loadString(DeepFocusAssets.tuningConfig);
    return jsonDecode(source) as Map<String, dynamic>;
  }

  static BoxDecoration glassCard({double radius = cardRadius}) {
    return BoxDecoration(
      color: Colors.white.withValues(alpha: glassFillOpacity),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: Colors.white.withValues(alpha: glassBorderOpacity),
        width: glassBorderWidth,
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x140D7A7E),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    );
  }

  /// Soft aqua edge light for selected/active elements only (never text).
  static List<BoxShadow> edgeGlow({double strength = 1}) => [
    BoxShadow(
      color: aquaGlow.withValues(alpha: 0.38 * strength),
      blurRadius: 14 * strength,
      spreadRadius: 0.5,
    ),
    BoxShadow(
      color: tealBright.withValues(alpha: 0.22 * strength),
      blurRadius: 5 * strength,
    ),
  ];

  /// Aqua glow border + subtle outer glow for a selected/active element.
  static BoxDecoration glowBorder({
    bool circle = false,
    double radius = 14,
    Color? fill,
    double strength = 1,
  }) => BoxDecoration(
    shape: circle ? BoxShape.circle : BoxShape.rectangle,
    borderRadius: circle ? null : BorderRadius.circular(radius),
    color: fill,
    border: Border.all(color: aquaGlow.withValues(alpha: 0.9), width: 1.4),
    boxShadow: edgeGlow(strength: strength),
  );

  static BoxDecoration activePill() {
    return BoxDecoration(
      gradient: const LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [tealPrimary, tealBright],
      ),
      borderRadius: BorderRadius.circular(pillRadius),
      boxShadow: [
        ...edgeGlow(strength: 0.8),
        const BoxShadow(color: Color(0x2E0D7A7E), blurRadius: 12, offset: Offset(0, 4)),
      ],
    );
  }
}
