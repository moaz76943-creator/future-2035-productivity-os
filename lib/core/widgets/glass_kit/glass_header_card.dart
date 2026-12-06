import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';
import 'glass_glyph_tile.dart';

/// Header of a glass page: the screen's glass icon tile at the reading start, then the
/// title (always one line: it scales down to fit) with a short line under it,
/// then round glass actions. Start/end follow the reading direction.
class GlassHeaderCard extends StatelessWidget {
  const GlassHeaderCard({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.leading,
    this.icon = Icons.style_rounded,
    this.tone = const Color(0xFF2BB4D3),
    this.large = false,
  });

  final String title;
  final String? subtitle;

  /// Usually [GlassCircleButton]s (or a menu button wearing a [GlassCircleFace]).
  final List<Widget> actions;

  /// Optional first widget (a back button).
  final Widget? leading;

  /// The glass tile at the reading start.
  final IconData icon;
  final Color tone;

  /// The page's main box: a bigger tile and title, with the actions on their own row.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            Colors.white.withValues(alpha: 0.9),
            DeepFocusVisuals.glassBlue.withValues(alpha: 0.82),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.95), width: 1.4),
        boxShadow: const [
          BoxShadow(color: Color(0x2214B8A6), blurRadius: 22, offset: Offset(0, 8)),
        ],
      ),
      child: Padding(
        padding: large
            ? const EdgeInsetsDirectional.fromSTEB(18, 16, 14, 14)
            : const EdgeInsetsDirectional.fromSTEB(14, 10, 8, 10),
        child: large
            ? _largeBody(context)
            : Row(
                children: [
                  ?leading,
                  GlassGlyphTile(tone: tone, size: 52, glyph: Icon(icon)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              title,
                              maxLines: 1,
                              style: text.titleLarge?.copyWith(
                                color: DeepFocusVisuals.inkDeep,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(color: DeepFocusVisuals.textMuted),
                          ),
                      ],
                    ),
                  ),
                  ...actions,
                ],
              ),
      ),
    );
  }
}

extension on GlassHeaderCard {
  /// Big tile and title on top, the round actions in their own row below.
  Widget _largeBody(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ?leading,
            GlassGlyphTile(tone: tone, size: 68, glyph: Icon(icon)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        title,
                        maxLines: 1,
                        style: text.headlineSmall?.copyWith(
                          color: DeepFocusVisuals.inkDeep,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(color: DeepFocusVisuals.textMuted),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (actions.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Row(mainAxisSize: MainAxisSize.min, children: actions),
          ),
      ],
    );
  }
}

/// The look of a round glass button (no tap handling): use it as the child of
/// a menu button, or through [GlassCircleButton]. The touch box is 48dp.
class GlassCircleFace extends StatelessWidget {
  const GlassCircleFace({super.key, required this.icon, this.size = 42});

  final Widget icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 48,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              center: Alignment(-0.35, -0.45),
              radius: 1.0,
              colors: [Colors.white, DeepFocusVisuals.glassBlue],
            ),
            border: Border.all(color: DeepFocusVisuals.aqua, width: 1.4),
            boxShadow: [
              BoxShadow(color: DeepFocusVisuals.aqua.withValues(alpha: 0.45), blurRadius: 10),
            ],
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: IconTheme.merge(
                data: const IconThemeData(color: DeepFocusVisuals.inkDeep, size: 22),
                child: icon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round glass button with a screen-reader label.
class GlassCircleButton extends StatelessWidget {
  const GlassCircleButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      onTap: onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Opacity(
          opacity: onPressed == null ? 0.5 : 1,
          child: GlassCircleFace(icon: icon),
        ),
      ),
    );
  }
}
