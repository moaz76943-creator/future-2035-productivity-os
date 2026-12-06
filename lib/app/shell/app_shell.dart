import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components/surfaces.dart';
import '../../core/design_system/tokens.dart';
import '../../core/theme/deep_focus_visuals.dart';
import '../../core/widgets/deep_focus_glass.dart';
import '../localization/app_format.dart';
import 'banner_slot.dart';
import 'nav_icons.dart';
import 'nav_tile.dart';
import '../../core/ads/bottom_banner_ad_widget.dart';

/// Root frame with the five primary destinations. The navigation bar is the
/// one persistent glass surface in the app.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  /// True while an ad is on screen under the bar; pages size their bottom space by it.
  final _adShown = ValueNotifier<bool>(false);

  StatefulNavigationShell get shell => widget.shell;

  @override
  void dispose() {
    _adShown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destinations = [
      (NavGlyphKind.home, l10n.navHome),
      (NavGlyphKind.tasks, l10n.navTasks),
      (NavGlyphKind.cards, l10n.navCards),
      (NavGlyphKind.focus, l10n.navFocus),
      (NavGlyphKind.spaces, l10n.navSpaces),
    ];
    return DeepFocusMeshScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: ShellScope(notifier: _adShown, child: shell),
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
                                ? Palette.lagoonInk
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
                                icon: NavTile(kind: d.$1, selected: false),
                                selectedIcon: NavTile(kind: d.$1, selected: true),
                                label: d.$2,
                                tooltip: d.$2,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                BannerSlot(
                  onShownChanged: (shown) => _adShown.value = shown,
                  child: const BottomBannerAdWidget(useProductionUnit: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Marks pages hosted inside the shell, whose body runs under the floating
/// navigation bar. Floating buttons there must sit above the bar. Pages that
/// read [navHeightOf] rebuild when an ad appears or goes away.
class ShellScope extends InheritedNotifier<ValueListenable<bool>> {
  const ShellScope({super.key, super.notifier, required super.child});

  /// The floating bar with its outer margin, without any banner.
  static const barHeight = 68.0 + Space.xs + Space.sm;

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellScope>() != null;

  /// What the bottom of the shell takes right now: the bar, plus the banner slot only
  /// while an ad is shown. Zero outside the shell, so pages reserve exactly this much.
  static double navHeightOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ShellScope>();
    if (scope == null) return 0;
    return barHeight + ((scope.notifier?.value ?? false) ? BannerSlot.height : 0);
  }
}

/// Wraps a floating action button so it never hides behind the shell's
/// navigation bar. Outside the shell it is returned unchanged.
class NavClearFab extends StatelessWidget {
  const NavClearFab({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!ShellScope.of(context)) return child;
    final bottom = ShellScope.navHeightOf(context) + MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom + Space.md),
      child: child,
    );
  }
}
