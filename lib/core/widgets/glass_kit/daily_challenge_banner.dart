import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';
import 'glass_art.dart';
import 'glass_pill_button.dart';
import 'glass_progress_ring.dart';

/// Daily-challenge card: the lightning art at the reading start, the title and
/// hint, the calendar art at the end, and the glowing start button underneath.
/// Start/end follow the reading direction, so RTL mirrors the order by itself.
/// The card grows with long text or a large system font.
class DailyChallengeBanner extends StatelessWidget {
  const DailyChallengeBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.actionLabel,
    this.progress,
    this.progressLabel,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Label of the start button; null hides the button (the card still taps).
  final String? actionLabel;

  /// 0..1; null hides the ring.
  final double? progress;
  final String? progressLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ring = progress;
    final action = actionLabel;
    return Semantics(
      container: true,
      button: action == null,
      label: [title, subtitle, ?progressLabel].join('. '),
      onTap: action == null ? onTap : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                Colors.white.withValues(alpha: 0.92),
                DeepFocusVisuals.glassBlue.withValues(alpha: 0.85),
              ],
            ),
            borderRadius: BorderRadius.circular(DeepFocusVisuals.cardRadius + 4),
            border: Border.all(color: DeepFocusVisuals.aqua.withValues(alpha: 0.7), width: 1.4),
            boxShadow: const [
              BoxShadow(color: Color(0x2214B8A6), blurRadius: 20, offset: Offset(0, 8)),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const GlassArtImage(GlassArt.dailyLightning, height: 52),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium?.copyWith(
                              color: DeepFocusVisuals.inkDeep,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            subtitle,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(color: DeepFocusVisuals.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (ring != null)
                      GlassProgressRing(
                        value: ring,
                        size: 44,
                        stroke: 5,
                        semanticsLabel: progressLabel,
                        child: Text(
                          '${(ring.clamp(0.0, 1.0) * 100).round()}',
                          style: text.labelSmall?.copyWith(
                            color: DeepFocusVisuals.inkDeep,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else
                      const GlassArtImage(GlassArt.dailyCalendar, height: 46),
                  ],
                ),
                if (action != null) ...[
                  const SizedBox(height: 10),
                  GlassPillButton(label: action, height: 48, onPressed: onTap),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
