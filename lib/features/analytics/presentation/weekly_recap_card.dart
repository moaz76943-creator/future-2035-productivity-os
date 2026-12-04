import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/luminous_glass_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../engagement/presentation/engagement_share.dart';
import '../domain/weekly_recap.dart';

/// A quiet summary of the last 7 days (focus time, active days, the project
/// with the most time) with an optional share button. Never a popup.
class WeeklyRecapCard extends StatelessWidget {
  const WeeklyRecapCard({super.key, required this.recap});
  final WeeklyRecap recap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final time = context.fmt.minutes(recap.focusMinutes);
    const hue = ModuleHue.focus;
    final top = recap.topProject;
    return LuminousGlassCard(
      key: const Key('weeklyRecapCard'),
      accentColor: hue.a,
      color: hue.a.withValues(alpha: 0.08),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.rangeWeek, style: context.text.labelMedium),
                const SizedBox(height: 2),
                Text(time, style: context.text.headlineSmall),
                Text(
                  [
                    l10n.reportActiveDays(recap.activeDays),
                    if (top != null) top,
                  ].join(' · '),
                  style: context.text.bodyMedium?.copyWith(color: context.lux.ink2),
                ),
              ],
            ),
          ),
          IconButton(
            key: const Key('weeklyRecapShare'),
            tooltip: l10n.actionShare,
            icon: const Icon(Icons.share_outlined),
            onPressed: () => shareWithCard(
              context,
              text: weeklyShareText(l10n, time),
              value: time,
              accent: hue.a,
            ),
          ),
        ],
      ),
    );
  }
}
