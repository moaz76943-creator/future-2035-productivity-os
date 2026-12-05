import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';
import 'glass_art.dart';
import 'glass_progress_ring.dart';

/// Daily-challenge banner: the glass capsule art is the body; the lightning
/// icon, texts and the progress ring are laid over it. Start/end follow the
/// reading direction, so RTL mirrors the order automatically.
class DailyChallengeBanner extends StatelessWidget {
  const DailyChallengeBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.progress,
    this.progressLabel,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// 0..1; null hides the ring.
  final double? progress;
  final String? progressLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const shadow = [Shadow(color: Color(0x66063B40), blurRadius: 3, offset: Offset(0, 1))];
    final ring = progress;
    return Semantics(
      button: true,
      label: [title, subtitle, ?progressLabel].join('. '),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: GlassArt.startPill.aspectRatio,
          child: LayoutBuilder(
            builder: (context, box) {
              final h = box.maxHeight;
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    GlassArt.startPill.asset,
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.high,
                    isAntiAlias: true,
                    gaplessPlayback: true,
                    excludeFromSemantics: true,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: h * 0.34),
                    child: Row(
                      children: [
                        GlassArtImage(GlassArt.dailyLightning, height: h * 0.5),
                        SizedBox(width: h * 0.14),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  shadows: shadow,
                                ),
                              ),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodySmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  shadows: shadow,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (ring != null) ...[
                          SizedBox(width: h * 0.1),
                          GlassProgressRing(
                            value: ring,
                            size: h * 0.46,
                            stroke: h * 0.05,
                            child: Text(
                              '${(ring.clamp(0.0, 1.0) * 100).round()}',
                              style: text.labelSmall?.copyWith(
                                color: DeepFocusVisuals.textDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
