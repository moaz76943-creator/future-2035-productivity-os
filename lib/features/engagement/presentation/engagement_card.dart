import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/luminous_glass_card.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/platform/store_launcher.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/share_text.dart';
import '../application/engagement_providers.dart';
import 'engagement_share.dart';

/// A calm, bright card offered after a finished focus session or study round:
/// rate, share, or never ask again. It checks the rules itself and draws
/// nothing when they do not all hold (see [EngagementPolicy]). Never a popup.
class EngagementCard extends ConsumerStatefulWidget {
  const EngagementCard({super.key, this.focusMinutes});

  /// Minutes just focused, so the share text can say it (null: general text).
  final int? focusMinutes;

  @override
  ConsumerState<EngagementCard> createState() => _EngagementCardState();
}

class _EngagementCardState extends ConsumerState<EngagementCard> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final repo = ref.read(engagementRepositoryProvider);
    final now = ref.read(clockProvider).now();
    try {
      if (!await repo.shouldShow(now)) return;
      await repo.markShown(now);
      if (mounted) setState(() => _visible = true);
    } on Object {
      // The card is optional: never let it disturb the summary.
    }
  }

  Future<void> _finish() async {
    setState(() => _visible = false);
    await ref.read(engagementRepositoryProvider).markCompleted();
  }

  Future<void> _rate() async {
    final opened = await StoreLauncher.openListing();
    if (!opened && mounted) await shareText(context, appDownloadLink);
    await _finish();
  }

  Future<void> _share() async {
    final minutes = widget.focusMinutes;
    if (minutes != null) {
      await shareWithCard(
        context,
        text: achievementShareText(context.l10n, minutes),
        value: context.fmt.minutes(minutes < 1 ? 1 : minutes),
        accent: ModuleHue.focus.a,
      );
    } else {
      await shareApp(context);
    }
    await _finish();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final l10n = context.l10n;
    final hue = ModuleHue.focus;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: Space.md),
      child: LuminousGlassCard(
        key: const Key('engagementCard'),
        accentColor: hue.a,
        color: hue.a.withValues(alpha: 0.08),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.favorite_rounded, size: 20, color: hue.a),
                const SizedBox(width: Space.xs),
                Expanded(child: Text(l10n.engagePromptTitle, style: context.text.titleSmall)),
                IconButton(
                  key: const Key('engagementClose'),
                  tooltip: l10n.actionClose,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() => _visible = false),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
            Text(
              l10n.engagePromptBody,
              style: context.text.bodyMedium?.copyWith(color: context.lux.ink2),
            ),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.xs,
              runSpacing: Space.xs,
              children: [
                FilledButton.icon(
                  key: const Key('engagementRate'),
                  onPressed: _rate,
                  icon: const Icon(Icons.star_rounded),
                  label: Text(l10n.engageRate),
                ),
                FilledButton.tonalIcon(
                  key: const Key('engagementShare'),
                  onPressed: _share,
                  icon: const Icon(Icons.share_outlined),
                  label: Text(l10n.actionShare),
                ),
                TextButton(
                  key: const Key('engagementDone'),
                  onPressed: _finish,
                  child: Text(l10n.engageDone),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
