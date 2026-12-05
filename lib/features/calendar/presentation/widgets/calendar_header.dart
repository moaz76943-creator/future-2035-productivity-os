import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/tokens.dart';
import '../../application/calendar_layout.dart';
import 'calendar_glass.dart';
import 'calendar_view_switcher.dart';

/// Asset paths of the Calendar artwork.
abstract final class CalendarAssets {
  static const headerBg = 'assets/images/calendar/calendar_header_bg.webp';
  static const emptyState = 'assets/images/calendar/calendar_empty_state.webp';
}

/// Top of the Calendar: scenic artwork fading into the pale aqua backdrop,
/// the title bar (icon badge + title on the start side, `+` and Today pills
/// on the end side) and the view switcher.
class CalendarHeader extends StatelessWidget {
  const CalendarHeader({
    super.key,
    required this.title,
    required this.view,
    required this.onView,
    required this.onNew,
    required this.onToday,
    this.onBack,
  });

  final String title;
  final CalendarView view;
  final ValueChanged<CalendarView> onView;
  final VoidCallback onNew;

  /// Null while today is already shown (the pill is dimmed, never a dead tap).
  final VoidCallback? onToday;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Directionality(
    // Widget tests may pump this without a Directionality ancestor.
    textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
    child: Builder(builder: _content),
  );

  Widget _content(BuildContext context) {
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    const bar = 56.0;
    const switcher = 60.0;
    final height = top + bar + switcher + Space.md + 22;
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            CalendarAssets.headerBg,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const ColoredBox(color: CalendarColors.backdropTop),
          ),
          // Smooth fade of the artwork's lower part into the page backdrop.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x00DFF3FB),
                  Color(0x00DFF3FB),
                  Color(0xB3DFF3FB),
                  CalendarColors.backdropTop,
                ],
                stops: [0, 0.5, 0.82, 1],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(top: top, start: Space.page, end: Space.page),
            child: Column(
              children: [
                SizedBox(
                  height: bar,
                  child: Row(
                    children: [
                      if (onBack != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: Space.xs),
                          child: FrostedPill(
                            onTap: onBack,
                            padding: EdgeInsets.zero,
                            child: const BackButtonIcon(),
                          ),
                        ),
                      const _IconBadge(),
                      const SizedBox(width: Space.sm),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.headlineMedium?.copyWith(
                              color: CalendarColors.tealDeep,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: Space.xs),
                      Tooltip(
                        message: l10n.eventNew,
                        child: FrostedPill(
                          key: const Key('calendarNewEvent'),
                          onTap: onNew,
                          padding: EdgeInsets.zero,
                          child: const Icon(Icons.add_rounded, size: 28, color: CalendarColors.ink),
                        ),
                      ),
                      const SizedBox(width: Space.xs),
                      // Capped width: a long "Today" translation at large text sizes
                      // shrinks inside the pill instead of overflowing the bar.
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 112),
                        child: FrostedPill(
                          onTap: onToday,
                          padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              l10n.calendarToday,
                              maxLines: 1,
                              style: context.text.labelLarge?.copyWith(
                                color: onToday == null
                                    ? CalendarColors.ink.withValues(alpha: 0.62)
                                    : CalendarColors.ink,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Space.xxs),
                CalendarViewSwitcher(view: view, onView: onView),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Glowing 3D-style rounded teal badge with the calendar glyph.
class _IconBadge extends StatelessWidget {
  const _IconBadge();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: GlossyTeal(
        width: 48,
        height: 48,
        radius: 16,
        child: Icon(Icons.calendar_month_rounded, size: 28, color: Colors.white),
      ),
    );
  }
}
