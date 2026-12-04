import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/luminous_glass_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/share_text.dart';
import '../application/engagement_providers.dart';
import '../domain/milestones.dart';
import 'engagement_share.dart';

String milestoneTitle(AppLocalizations l10n, Milestone m) => switch (m.kind) {
  MilestoneKind.streak => l10n.engageStreakTitle(m.value),
  MilestoneKind.focusHours => l10n.engageBadgeFocus,
  MilestoneKind.cards => l10n.engageBadgeCards,
};

String milestoneShareText(AppLocalizations l10n, Milestone m) => switch (m.kind) {
  MilestoneKind.streak => '${l10n.engageShareStreak(m.value)}\n$appDownloadLink',
  _ => '${l10n.engageShareBadge(milestoneTitle(l10n, m))}\n$appDownloadLink',
};

/// A quiet, bright card for a real milestone (streak days, 5 focus hours,
/// 100 cards). Shown once per milestone; sharing is optional.
class MilestoneCard extends ConsumerWidget {
  const MilestoneCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingMilestoneProvider).value;
    if (pending == null) return const SizedBox.shrink();
    final (m, streak) = pending;
    final l10n = context.l10n;
    const hue = ModuleHue.habits;
    Future<void> close() async {
      await ref.read(prideRepositoryProvider).markSeen(m, streak: streak);
      ref.invalidate(pendingMilestoneProvider);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.sm),
      child: LuminousGlassCard(
        key: const Key('milestoneCard'),
        accentColor: hue.a,
        color: hue.a.withValues(alpha: 0.08),
        child: Row(
          children: [
            Icon(
              m.kind == MilestoneKind.streak
                  ? Icons.local_fire_department_rounded
                  : Icons.military_tech_rounded,
              size: 32,
              color: hue.a,
            ),
            const SizedBox(width: Space.sm),
            Expanded(child: Text(milestoneTitle(l10n, m), style: context.text.titleMedium)),
            IconButton(
              key: const Key('milestoneShare'),
              tooltip: l10n.actionShare,
              onPressed: () async {
                await shareWithCard(
                  context,
                  text: milestoneShareText(l10n, m),
                  value: m.kind == MilestoneKind.streak
                      ? l10n.studyStreakDays(m.value)
                      : milestoneTitle(l10n, m),
                  accent: hue.a,
                );
                await close();
              },
              icon: const Icon(Icons.share_outlined),
            ),
            IconButton(
              key: const Key('milestoneClose'),
              tooltip: l10n.actionClose,
              onPressed: close,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
