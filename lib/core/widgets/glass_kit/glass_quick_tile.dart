import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';
import 'glass_art.dart';
import 'glass_surface.dart';

/// Half-width quick action on snowy glass: the icon on top, the title and the
/// whole hint centred below (the hint wraps, never clipped), so two of them fit
/// side by side. Put them in an `IntrinsicHeight` row with stretch and they
/// share one height; it grows with long text or a large system font.
class GlassQuickTile extends StatelessWidget {
  const GlassQuickTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final GlassArt icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: [title, ?subtitle].join('. '),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: GlassSurface(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlassArtImage(icon, height: 44),
                const SizedBox(height: 6),
                Text(
                  title,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(
                    color: DeepFocusVisuals.inkDeep,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle!,
                      textAlign: TextAlign.center,
                      style: text.bodySmall?.copyWith(
                        color: DeepFocusVisuals.textMuted,
                        height: 1.3,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
