import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';
import 'glass_art.dart';

/// Quick action card: glass background art ([GlassArt.quickCardLanguages] or
/// [GlassArt.quickCardReadyDecks]) with an icon art, title and subtitle laid
/// over it. The icon sits at the reading start, so RTL mirrors by itself.
class GlassQuickCard extends StatelessWidget {
  const GlassQuickCard({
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
    return Semantics(
      button: true,
      label: [title, ?subtitle].join('. '),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: background.aspectRatio,
          child: LayoutBuilder(
            builder: (context, box) {
              final h = box.maxHeight;
              return Stack(
                fit: StackFit.expand,
                children: [
                  GlassArtImage(background, fit: BoxFit.fill),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: h * 0.3),
                    child: Row(
                      children: [
                        GlassArtImage(icon, height: h * 0.56),
                        SizedBox(width: h * 0.16),
                        Expanded(
                          // Large system fonts scale the text block down inside the
                          // fixed-ratio art instead of overflowing it.
                          child: LayoutBuilder(
                            builder: (context, textBox) => FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: SizedBox(
                                width: textBox.maxWidth,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      maxLines: 1,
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
                                        overflow: TextOverflow.ellipsis,
                                        style: text.bodySmall?.copyWith(
                                          color: DeepFocusVisuals.textMuted,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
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

/// Round/stadium glass control (play, options): the art at [size] high, with a
/// 48dp minimum touch target and a press-scale feedback.
class GlassIconButton extends StatefulWidget {
  const GlassIconButton({
    super.key,
    required this.art,
    required this.onPressed,
    required this.semanticLabel,
    this.size = 44,
  });

  final GlassArt art;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final double size;

  @override
  State<GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<GlassIconButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        onTap: widget.onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: AnimatedScale(
              scale: _pressed ? 0.92 : 1,
              duration: const Duration(milliseconds: 120),
              child: Opacity(
                opacity: enabled ? 1 : 0.5,
                child: GlassArtImage(widget.art, height: widget.size),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
