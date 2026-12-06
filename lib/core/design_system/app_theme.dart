import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/deep_focus_visuals.dart';
import 'tokens.dart';

part 'app_theme/language_fonts.g.dart';
part 'app_theme/lux_colors.dart';

abstract final class AppTheme {
  static ThemeData build({required Brightness brightness, required Locale locale, Color? accent}) {
    final primary = accent ?? Palette.lagoon;
    // Small text and thin icons in the accent need a deeper shade than the fills.
    final primaryInk = accent == null
        ? Palette.lagoonInk
        : Color.lerp(primary, Palette.navy, 0.32)!;
    final dark = brightness == Brightness.dark;
    final lux = brightness == Brightness.dark ? LuxColors.dark : LuxColors.light;
    final family = AppFonts.primaryFor(locale);
    final fallback = AppFonts.fallbackFor(locale);
    final lh = AppFonts.lineHeightFactor(locale);
    final tracking = AppFonts.allowsTracking(locale);

    TextStyle s(double size, FontWeight w, double height, {double ls = 0, Color? c}) => TextStyle(
      fontFamily: family,
      fontFamilyFallback: fallback,
      fontSize: size,
      fontWeight: w,
      height: height * lh,
      letterSpacing: tracking ? ls : 0,
      color: c ?? lux.ink,
      leadingDistribution: TextLeadingDistribution.even,
    );

    final textTheme = TextTheme(
      displayLarge: s(56, FontWeight.w300, 1.08, ls: -1.5),
      displayMedium: s(44, FontWeight.w300, 1.1, ls: -1),
      displaySmall: s(34, FontWeight.w400, 1.15, ls: -0.5),
      headlineLarge: s(30, FontWeight.w600, 1.2, ls: -0.5),
      headlineMedium: s(26, FontWeight.w600, 1.22, ls: -0.3),
      headlineSmall: s(22, FontWeight.w600, 1.25, ls: -0.2),
      titleLarge: s(19, FontWeight.w600, 1.3, ls: -0.1),
      titleMedium: s(16, FontWeight.w600, 1.35),
      titleSmall: s(14, FontWeight.w600, 1.35),
      bodyLarge: s(16, FontWeight.w400, 1.5),
      bodyMedium: s(14, FontWeight.w400, 1.5, c: lux.ink2),
      bodySmall: s(12.5, FontWeight.w400, 1.45, c: lux.ink3),
      labelLarge: s(14, FontWeight.w600, 1.3, ls: 0.1),
      labelMedium: s(12.5, FontWeight.w600, 1.3, ls: 0.2, c: lux.ink2),
      labelSmall: s(11, FontWeight.w600, 1.3, ls: 0.6, c: lux.ink3),
    );

    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: Palette.white,
      primaryContainer: accent == null
          ? (dark ? const Color(0xFF123B3D) : const Color(0xFFDDF3EA))
          : Color.alphaBlend(
              primary.withValues(alpha: dark ? 0.32 : 0.12),
              dark ? Palette.dusk : Palette.white,
            ),
      onPrimaryContainer: dark
          ? Palette.moon
          : (accent == null ? const Color(0xFF0F5C44) : Color.lerp(primary, Palette.navy, 0.5)!),
      secondary: Palette.seafoam,
      onSecondary: Palette.white,
      secondaryContainer: dark ? const Color(0xFF123B3D) : const Color(0xFFDCEFEE),
      onSecondaryContainer: dark ? Palette.moon : const Color(0xFF0F5C44),
      tertiary: Palette.turquoise,
      tertiaryContainer: dark ? const Color(0xFF0F3F40) : const Color(0xFFD5F3EF),
      onTertiaryContainer: dark ? Palette.moon : const Color(0xFF0F5C44),
      surfaceTint: Colors.transparent,
      inversePrimary: DeepFocusVisuals.tealBright,
      onTertiary: Palette.white,
      error: lux.danger,
      onError: Palette.white,
      surface: lux.surface,
      onSurface: lux.ink,
      onSurfaceVariant: lux.ink2,
      surfaceContainerLowest: lux.surface,
      surfaceContainerLow: lux.background,
      surfaceContainer: lux.recessed,
      surfaceContainerHigh: lux.recessed,
      surfaceContainerHighest: lux.hairline,
      outline: lux.silverOr(brightness),
      outlineVariant: lux.hairline,
      shadow: lux.shadow,
    );

    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: lux.background,
      canvasColor: lux.background,
      textTheme: textTheme,
      fontFamily: family,
      fontFamilyFallback: fallback,
      extensions: [lux],
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: lux.ink,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent)
            : SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
      ),
      cardTheme: CardThemeData(
        color: lux.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
          side: BorderSide(color: lux.hairline),
        ),
      ),
      dividerTheme: DividerThemeData(color: lux.hairline, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: lux.ink2, size: 22),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        // Light: clean white fields with a soft green rim (the glass look of the
        // Review cards); the focus ring is the brand green.
        fillColor: lux.isDark ? lux.recessed : Palette.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: textTheme.bodyLarge!.copyWith(color: lux.ink3),
        labelStyle: textTheme.bodyMedium,
        floatingLabelStyle: textTheme.labelMedium!.copyWith(color: primaryInk),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          borderSide: BorderSide(
            color: lux.isDark ? lux.hairline : Color.lerp(primary, Palette.white, 0.72)!,
            width: lux.isDark ? 1 : 1.3,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          borderSide: BorderSide(color: primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          borderSide: BorderSide(color: lux.danger),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, kMinTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: shape,
          textStyle: textTheme.labelLarge,
          backgroundColor: primary,
          foregroundColor: Palette.white,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, kMinTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: shape,
          side: BorderSide(color: lux.hairline),
          foregroundColor: lux.ink,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, kMinTouchTarget),
          shape: shape,
          foregroundColor: primaryInk,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(kMinTouchTarget, kMinTouchTarget),
          foregroundColor: lux.ink2,
        ),
      ),
      chipTheme: ChipThemeData(
        // Clear contrast in both states: a tinted pill with a visible border
        // when idle, a solid primary pill with white text when selected.
        backgroundColor: lux.ink.withValues(alpha: 0.06),
        selectedColor: primary,
        surfaceTintColor: Colors.transparent,
        checkmarkColor: Palette.white,
        side: BorderSide(color: lux.ink3.withValues(alpha: 0.55)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.pill)),
        labelStyle: textTheme.labelMedium!.copyWith(color: lux.ink),
        secondaryLabelStyle: textTheme.labelMedium!.copyWith(color: Palette.white),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        showCheckmark: false,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: lux.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: lux.silverOr(brightness),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: lux.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.xl)),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        // Light mode: a bright brand-green bar with white text, never a dark one.
        backgroundColor: brightness == Brightness.dark
            ? Palette.moon
            : Color.lerp(primary, Palette.navy, 0.1)!,
        contentTextStyle: textTheme.bodyMedium!.copyWith(
          color: brightness == Brightness.dark ? Palette.navy : Palette.white,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: brightness == Brightness.dark ? primary : Palette.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Palette.white : lux.ink3,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? primary : lux.recessed,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.transparent : lux.hairline,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: BorderSide(color: lux.ink3, width: 1.6),
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? primary : Colors.transparent,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        inactiveTrackColor: lux.recessed,
        thumbColor: primary,
        overlayColor: primary.withValues(alpha: 0.12),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: lux.recessed,
        circularTrackColor: lux.recessed,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: lux.ink2,
        textColor: lux.ink,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodySmall,
        minVerticalPadding: 10,
        contentPadding: const EdgeInsets.symmetric(horizontal: Space.md),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
          side: WidgetStatePropertyAll(BorderSide(color: lux.hairline)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.primaryContainer : lux.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.onPrimaryContainer : lux.ink2,
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelMedium),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Palette.white,
        elevation: 0,
        highlightElevation: 0,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: brightness == Brightness.dark ? Palette.moon : Palette.navy,
          borderRadius: BorderRadius.circular(Radii.sm),
        ),
        textStyle: textTheme.labelMedium!.copyWith(
          color: brightness == Brightness.dark ? Palette.navy : Palette.white,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
