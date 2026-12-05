import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components/surfaces.dart';
import '../../core/design_system/tokens.dart';
import '../../core/theme/deep_focus_visuals.dart';
import '../../core/widgets/deep_focus_glass.dart';
import '../../core/widgets/glass_kit/glass_art.dart';
import '../localization/app_format.dart';
import 'nav_icons.dart';
import '../../core/ads/bottom_banner_ad_widget.dart';

/// Root frame with the five primary destinations. The navigation bar is the
/// one persistent glass surface in the app.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destinations = [
      (NavGlyphKind.home, l10n.navHome, GlassArt.navHome),
      (NavGlyphKind.tasks, l10n.navTasks, GlassArt.navTasks),
      (NavGlyphKind.cards, l10n.navCards, GlassArt.navFlashcards),
      (NavGlyphKind.focus, l10n.navFocus, GlassArt.navFocus),
      (NavGlyphKind.spaces, l10n.navSpaces, GlassArt.navSpaces),
    ];
    return DeepFocusMeshScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: ShellScope(child: shell),
        bottomNavigationBar: DecoratedBox(
          // Fade the content out behind the floating bar so it never shows through.
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                DeepFocusVisuals.canvasLight.withValues(alpha: 0),
                DeepFocusVisuals.canvasLight.withValues(alpha: 0.96),
              ],
              stops: const [0, 0.22],
            ),
          ),
          child: SafeArea(
            minimum: const EdgeInsets.fromLTRB(Space.sm, Space.xs, Space.sm, Space.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RepaintBoundary(
                  child: GlassPanel(
                    child: NavigationBarTheme(
                      data: NavigationBarThemeData(
                        labelPadding: EdgeInsets.zero,
                        labelTextStyle: WidgetStateProperty.resolveWith(
                          (states) => TextStyle(
                            fontSize: 10.5,
                            fontWeight: states.contains(WidgetState.selected)
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: states.contains(WidgetState.selected)
                                ? DeepFocusVisuals.tealPrimary
                                : DeepFocusVisuals.textMuted,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Space.xs),
                        child: NavigationBar(
                          height: 68,
                          backgroundColor: Colors.transparent,
                          surfaceTintColor: Colors.transparent,
                          elevation: 0,
                          // The active capsule is drawn by `_capsule` (slimmer than the default).
                          indicatorColor: Colors.transparent,
                          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                          selectedIndex: shell.currentIndex,
                          onDestinationSelected: (i) =>
                              shell.goBranch(i, initialLocation: i == shell.currentIndex),
                          destinations: [
                            for (final d in destinations)
                              NavigationDestination(
                                icon: _navIcon(d.$1, d.$3, selected: false),
                                selectedIcon: _navIcon(d.$1, d.$3, selected: true),
                                label: d.$2,
                                tooltip: d.$2,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const BottomBannerAdWidget(useProductionUnit: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Glass nav art: one picture per destination (the vector glyph is only the
/// fallback if a file fails to load). The icons carry no direction, so RTL/LTR
/// only changes the order of the tabs, which `NavigationBar` handles.
Widget _navIcon(NavGlyphKind kind, GlassArt art, {required bool selected}) {
  final fallback = NavGlyph(
    kind,
    color: selected ? DeepFocusVisuals.tealPrimary : DeepFocusVisuals.textMuted,
    selected: selected,
  );
  return _capsule(
    ExcludeSemantics(
      child: Image.asset(
        art.asset,
        filterQuality: FilterQuality.high,
        isAntiAlias: true,
        width: 28,
        height: 28,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
      ),
    ),
    selected,
  );
}

/// Icon holder; the selected one sits on the soft glass of the active-item art
/// with a thin aqua rim and a faint aqua glow. Only the flat inside of the art
/// is used (its own rim and sparkles are cropped away, never stretched), so no
/// edge of the picture shows as a hard cut.
Widget _capsule(Widget child, bool selected) => SizedBox(
  width: 56,
  height: 32,
  child: Stack(
    alignment: Alignment.center,
    children: [
      if (selected)
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DeepFocusVisuals.pillRadius),
              border: Border.all(color: DeepFocusVisuals.aqua.withValues(alpha: 0.5)),
              boxShadow: [
                BoxShadow(color: DeepFocusVisuals.aqua.withValues(alpha: 0.28), blurRadius: 8),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(DeepFocusVisuals.pillRadius),
              // A white veil softens the art so a teal icon (Flashcards) stays clear.
              child: Stack(
                fit: StackFit.expand,
                children: [
                  FittedBox(
                    fit: BoxFit.cover,
                    child: ClipRect(
                      child: Align(
                        // The middle 32% x 60% of the picture: the calm glass.
                        widthFactor: 0.32,
                        heightFactor: 0.6,
                        child: GlassArtImage(
                          GlassArt.navActiveBg,
                          width: GlassArt.navActiveBg.width.toDouble(),
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                  ),
                  const ColoredBox(color: Color(0x99FFFFFF)),
                ],
              ),
            ),
          ),
        ),
      child,
    ],
  ),
);

/// Marks pages hosted inside the shell, whose body runs under the floating
/// navigation bar. Floating buttons there must sit above the bar.
class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required super.child});

  /// Height of the floating navigation bar including its outer margin.
  static const navHeight = 68.0 + Space.sm + 50.0; // navigation + standard banner slot

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellScope>() != null;

  @override
  bool updateShouldNotify(ShellScope oldWidget) => false;
}

/// Wraps a floating action button so it never hides behind the shell's
/// navigation bar. Outside the shell it is returned unchanged.
class NavClearFab extends StatelessWidget {
  const NavClearFab({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!ShellScope.of(context)) return child;
    final bottom = ShellScope.navHeight + MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom + Space.md),
      child: child,
    );
  }
}
