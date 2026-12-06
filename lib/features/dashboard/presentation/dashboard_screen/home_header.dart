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
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    ),
];

/// Sunrise-over-the-mountains picture across the full width and up under the
/// status bar (never boxed or cropped to a card), fading softly into the page.
/// Three glass circles sit on it: the leaf logo (the apps menu) at the reading
/// start, search and customise at the end.
class _MountainHeader extends StatelessWidget {
  const _MountainHeader();

  /// The picture is 1200x675: shown whole at the full width (nothing cut off at the
  /// sides or the bottom), and never shorter than the status bar plus the buttons.
  static const _ratio = 675 / 1200;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    final width = MediaQuery.sizeOf(context).width;
    final height = math.max(width * _ratio, top + 150);
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                // Eased: the forest line stays whole, only the last fifth melts into the page.
                colors: [Colors.white, Colors.white, Color(0x99FFFFFF), Color(0x00FFFFFF)],
                stops: [0, 0.78, 0.92, 1],
              ).createShader(r),
              child: Image.asset(
                DeepFocusAssets.homeHeaderBg,
                filterQuality: FilterQuality.high,
                isAntiAlias: true,
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
                errorBuilder: (_, _, _) =>
                    CustomPaint(painter: LandscapePainter(dark: context.lux.isDark)),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(Space.sm, top + Space.xs, Space.sm, 0),
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Row(
                children: [
                  PopupMenuButton<String>(
                    key: const Key('dashApps'),
                    tooltip: l10n.actionMore,
                    onSelected: (r) => openRoute(context, r),
                    itemBuilder: (_) => _appsMenu(l10n),
                    child: GlassCircleFace(
                      icon: Image.asset(
                        DeepFocusAssets.appLeafMark,
                        width: 28,
                        height: 28,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const BackupShieldButton(),
                  GlassCircleButton(
                    semanticLabel: l10n.moduleSearch,
                    icon: const Icon(Icons.search_rounded),
                    onPressed: () => context.push(Routes.search),
                  ),
                  GlassCircleButton(
                    semanticLabel: l10n.actionCustomize,
                    icon: const Icon(Icons.tune_rounded),
                    onPressed: () => showAppSheet<void>(
                      context: context,
                      showDragHandle: true,
                      isScrollControlled: true,
                      builder: (_) => const DashboardCustomizeSheet(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
