import 'package:material_ui/material_ui.dart';

import 'glass_glyph_tile.dart';

/// A coloured glass card for the sections of a page: a soft [tone] gradient
/// (bright, never dark), a pearl rim, a sheen over the top, a tinted shadow and
/// white text, the same finish as the glass icon tiles. The icon sits in a
/// white [GlassGlyphTile] at the reading start, [title] and [subtitle] in the
/// middle, [trailing] at the end. The whole card is the tap target, so it
/// stays at least 84dp high; long text wraps and the card grows.
class GlassTintCard extends StatelessWidget {
  const GlassTintCard({
    super.key,
    required this.tone,
    required this.title,
    this.icon,
    this.leading,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.semanticLabel,
  });

  final Color tone;
  final String title;
  final String? subtitle;

  /// A glass icon tile in the tone; [leading] replaces it (a ring, a picture).
  final IconData? icon;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? semanticLabel;

  /// The calm palette of the home page's sections (all light enough for white text).
  static const Color teal = Color(0xFF1FA6A0);
  static const Color blue = Color(0xFF3E94D8);
  static const Color violet = Color(0xFF7D70E0);
  static const Color rose = Color(0xFFD9689A);
  static const Color green = Color(0xFF34B88A);
  static const Color amber = Color(0xFFDD8A2B);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(26);
    const shadow = Shadow(color: Color(0x33000000), blurRadius: 2, offset: Offset(0, 1));
    final start =
        leading ??
        (icon == null ? null : GlassGlyphTile(tone: tone, size: 54, soft: true, glyph: Icon(icon)));
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel ?? [title, ?subtitle].join('. '),
      onTap: onTap,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: tone.withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [Color.lerp(tone, Colors.white, 0.22)!, tone],
                    ),
                    borderRadius: radius,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 1.4),
                  ),
                ),
              ),
              // Soft sheen across the upper edge.
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.topCenter,
                  heightFactor: 0.5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.28),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 84),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
                      child: Row(
                        children: [
                          if (start != null) ...[start, const SizedBox(width: 14)],
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: text.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    shadows: const [shadow],
                                  ),
                                ),
                                if (subtitle != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      subtitle!,
                                      style: text.bodyMedium?.copyWith(
                                        color: Colors.white.withValues(alpha: 0.95),
                                        shadows: const [shadow],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (trailing != null) ...[
                            const SizedBox(width: 10),
                            // At most 40% of the card, so a long label wraps
                            // instead of pushing the title out.
                            LayoutBuilder(
                              builder: (context, _) => ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                                ),
                                child: trailing,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
