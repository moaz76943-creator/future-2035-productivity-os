import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/tokens.dart';
import 'calendar_glass.dart';

/// `<` Title `>` navigation; [switchLabel] (the other calendar's month) adds
/// the small Gregorian / Hijri switch pill under the title.
class CalendarNavRow extends StatelessWidget {
  const CalendarNavRow({
    super.key,
    required this.title,
    required this.onStep,
    this.switchLabel,
    this.onSwitch,
  });

  final String title;
  final ValueChanged<int> onStep;
  final String? switchLabel;
  final VoidCallback? onSwitch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = switchLabel;
    return Row(
      children: [
        IconButton(
          tooltip: l10n.calendarPrevious,
          icon: const Icon(Icons.chevron_left_rounded, color: CalendarColors.ink),
          onPressed: () => onStep(-1),
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                liveRegion: true,
                header: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: context.text.titleLarge?.copyWith(
                          color: CalendarColors.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.xs),
                    const ExcludeSemantics(
                      child: Icon(
                        Icons.calendar_today_rounded,
                        size: 20,
                        color: CalendarColors.tealDeep,
                      ),
                    ),
                  ],
                ),
              ),
              if (label != null && onSwitch != null) _SwitchPill(label: label, onTap: onSwitch!),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.calendarNext,
          icon: const Icon(Icons.chevron_right_rounded, color: CalendarColors.ink),
          onPressed: () => onStep(1),
        ),
      ],
    );
  }
}

/// Names the other calendar; tapping it switches Gregorian / Hijri.
class _SwitchPill extends StatelessWidget {
  const _SwitchPill({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: FrostedPill(
        onTap: onTap,
        minWidth: 0,
        alpha: 0.6,
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.swap_horiz_rounded, size: 16, color: CalendarColors.tealDeep),
            const SizedBox(width: Space.xxs),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium?.copyWith(color: CalendarColors.tealDeep),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
