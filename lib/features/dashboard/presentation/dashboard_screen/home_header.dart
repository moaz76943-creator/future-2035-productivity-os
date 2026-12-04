part of '../dashboard_screen.dart';

/// Apps menu entries (flashcards, notes, ... settings).
List<PopupMenuEntry<String>> _appsMenu(AppLocalizations l10n) => [
  for (final (icon, label, route) in [
    (Icons.style_outlined, l10n.moduleFlashcards, Routes.flashcards),
    (Icons.sticky_note_2_outlined, l10n.moduleNotes, Routes.notes),
    (Icons.event_repeat_rounded, l10n.moduleHabits, Routes.habits),
    (Icons.flag_outlined, l10n.moduleGoals, Routes.goals),
    (Icons.graphic_eq_rounded, l10n.soundsTitle, Routes.sounds),
    (Icons.insights_rounded, l10n.moduleAnalytics, Routes.insights),
    (Icons.settings_outlined, l10n.moduleSettings, Routes.settings),
  ])
    PopupMenuItem(
      value: route,
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: Space.sm),
          Text(label),
        ],
      ),
    ),
];

/// header_mountains.png (563x154) already paints the filter and search
/// buttons and the leaf logo, so nothing is drawn on top of them: invisible
/// touch targets sit exactly over the art. Positions are physical (the art
/// does not mirror).
class _MountainHeader extends StatelessWidget {
  const _MountainHeader();

  static const _w = 563.0;
  static const _h = 154.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(Space.sm, Space.xs, Space.sm, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.xl),
        child: Material(
          type: MaterialType.transparency,
          child: AspectRatio(
          aspectRatio: _w / _h,
          child: LayoutBuilder(
            builder: (context, box) {
              final s = box.maxWidth / _w;
              Widget at(double cx, double cy, double size, Widget child) => Positioned(
                left: cx * s - size / 2,
                top: cy * s - size / 2,
                width: size,
                height: size,
                child: child,
              );
              Widget tap(String label, VoidCallback onTap) => Semantics(
                button: true,
                label: label,
                excludeSemantics: true,
                child: InkResponse(onTap: onTap, radius: 28, child: const SizedBox.expand()),
              );
              return Stack(
                fit: StackFit.expand,
                children: [
                  ExcludeSemantics(
                    child: Image.asset(
                      DeepFocusAssets.homeHeaderMountains,
                      filterQuality: FilterQuality.high,
                      isAntiAlias: true,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          CustomPaint(painter: LandscapePainter(dark: context.lux.isDark)),
                    ),
                  ),
                  at(
                    67,
                    55,
                    kMinTouchTarget,
                    tap(
                      l10n.actionCustomize,
                      () => showAppSheet<void>(
                        context: context,
                        showDragHandle: true,
                        isScrollControlled: true,
                        builder: (_) => const DashboardCustomizeSheet(),
                      ),
                    ),
                  ),
                  at(
                    135,
                    55,
                    kMinTouchTarget,
                    tap(l10n.moduleSearch, () => context.push(Routes.search)),
                  ),
                  at(
                    492,
                    55,
                    64,
                    PopupMenuButton<String>(
                      key: const Key('dashApps'),
                      tooltip: l10n.actionMore,
                      onSelected: (r) => openRoute(context, r),
                      itemBuilder: (_) => _appsMenu(l10n),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        ),
      ),
    );
  }
}
