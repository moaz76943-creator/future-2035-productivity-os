import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';
import 'glass_art.dart';
import 'glass_nine_slice.dart';

/// Half-width quick action: a glass pill (its round ends never stretch) with
/// the icon on top and the title and hint centred below, so two of them fit
/// side by side. Grows taller with long text or a large system font.
class GlassQuickTile extends StatelessWidget {
  const GlassQuickTile({
    super.key,
    required this.background,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final GlassArt background;
  final GlassArt icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (inset, scale) = GlassNineSlice.pill(background);
    return Semantics(
      button: true,
      label: [title, ?subtitle].join('. '),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: GlassNineSlice(
          art: background,
          inset: inset,
          scale: scale,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassArtImage(icon, height: 40),
              const SizedBox(height: 4),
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
                Text(
                  subtitle!,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: DeepFocusVisuals.textMuted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
