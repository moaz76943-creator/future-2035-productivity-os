import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';
import 'glass_art.dart';
import 'glass_progress_ring.dart';

/// Deck tile: cover picture on top, then title, a count badge and a progress
/// ring, all drawn from the data passed in (the cover art has no text).
/// [progress] null hides the ring; [countLabel] null hides the badge.
class DeckCoverCard extends StatelessWidget {
  const DeckCoverCard({
    super.key,
    required this.cover,
    required this.title,
    this.subtitle,
    this.countLabel,
    this.progress,
    this.progressLabel,
    this.onTap,
    this.onLongPress,
  });

  final GlassArt cover;
  final String title;
  final String? subtitle;
  final String? countLabel;
  final double? progress;
  final String? progressLabel;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(DeepFocusVisuals.cardRadius);
    final ring = progress;
    return Semantics(
      button: onTap != null,
      label: [title, ?subtitle, ?countLabel, ?progressLabel].join('. '),
      onTap: onTap,
      onLongPress: onLongPress,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: DeepFocusVisuals.glassCard(),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    alignment: AlignmentDirectional.topEnd,
                    children: [
                      Center(child: GlassArtImage(cover, height: 96)),
                      if (ring != null)
                        GlassProgressRing(
                          value: ring,
                          size: 36,
                          stroke: 4,
                          child: Text(
                            '${(ring.clamp(0.0, 1.0) * 100).round()}',
                            style: text.labelSmall?.copyWith(color: DeepFocusVisuals.textDark),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(
                      color: DeepFocusVisuals.textDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: DeepFocusVisuals.textMuted),
                      ),
                    ),
                  if (countLabel != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Center(child: GlassCountBadge(label: countLabel!)),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
