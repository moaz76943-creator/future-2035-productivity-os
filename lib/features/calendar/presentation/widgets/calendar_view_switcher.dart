import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/tokens.dart';
import '../../application/calendar_layout.dart';
import 'calendar_glass.dart';

/// Frosted container holding the four view tabs. The active tab is a glossy
/// teal pill with white bold text; the others are frosted white pills.
class CalendarViewSwitcher extends StatelessWidget {
  const CalendarViewSwitcher({super.key, required this.view, required this.onView});

  final CalendarView view;
  final ValueChanged<CalendarView> onView;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = [
      (CalendarView.month, l10n.calendarMonth),
      (CalendarView.week, l10n.calendarWeek),
      (CalendarView.day, l10n.calendarDay),
      (CalendarView.agenda, l10n.calendarAgenda),
    ];
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.pill),
        color: Colors.white.withValues(alpha: 0.55),
        border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: CalendarColors.tealDeep.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          for (final (i, (v, label)) in tabs.indexed) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: _Tab(
                key: Key('calendarView-${v.name}'),
                label: label,
                selected: v == view,
                onTap: () => onView(v),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Labels stay on one line; long translations shrink instead of wrapping.
    final text = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        style: context.text.labelLarge?.copyWith(
          color: selected ? Colors.white : CalendarColors.ink,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
          letterSpacing: 0,
        ),
      ),
    );
    const pad = EdgeInsets.symmetric(horizontal: Space.xs);
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: label,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTouchTarget - 4),
        child: selected
            ? GlossyTeal(height: kMinTouchTarget - 4, padding: pad, child: text)
            : FrostedPill(
                onTap: onTap,
                minHeight: kMinTouchTarget - 4,
                minWidth: 0,
                padding: pad,
                alpha: 0.82,
                child: text,
              ),
      ),
    );
  }
}
