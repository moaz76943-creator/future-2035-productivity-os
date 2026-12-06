import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';

/// The glass tile every small icon of a glass page is made of: a rounded
/// square in a soft [tone] (light on top, deeper below), a pearl rim, a sheen
/// over the upper half and a tinted (never dark) shadow. [glyph] is an icon or
/// a short label; it is drawn white on the solid look, in the tone on the
/// [soft] look (a quiet white glass for secondary actions).
///
/// Drawn in code, so any label, language or scale gets the same finish.
class GlassGlyphTile extends StatelessWidget {
  const GlassGlyphTile({
    super.key,
    required this.tone,
    required this.glyph,
    this.size = 48,
    this.soft = false,
  });

  final Color tone;
  final Widget glyph;
  final double size;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    final light = Color.lerp(tone, Colors.white, soft ? 0.9 : 0.45)!;
    final deep = soft ? Color.lerp(tone, Colors.white, 0.72)! : tone;
    final ink = soft ? Color.lerp(tone, DeepFocusVisuals.inkDeep, 0.35)! : Colors.white;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [light, deep],
          ),
          borderRadius: BorderRadius.circular(size * 0.32),
          border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.4),
          boxShadow: [
            BoxShadow(
              color: tone.withValues(alpha: soft ? 0.2 : 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Glass sheen over the upper half.
            Positioned(
              left: size * 0.1,
              right: size * 0.1,
              top: size * 0.06,
              height: size * 0.36,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: soft ? 0.7 : 0.55),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(size * 0.24),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(size * 0.12),
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(color: ink, size: size * 0.54),
                  child: DefaultTextStyle.merge(
                    maxLines: 1,
                    style: TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w800,
                      fontSize: size * 0.3,
                      shadows: soft
                          ? null
                          : [
                              Shadow(
                                color: tone.withValues(alpha: 0.7),
                                blurRadius: 3,
                                offset: const Offset(0, 1),
                              ),
                            ],
                    ),
                    child: FittedBox(child: glyph),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A [GlassGlyphTile] you can press (play, options): [size] drawn, a 48dp
/// minimum touch target, press-scale feedback, dimmed when [onPressed] is null.
class GlassTileButton extends StatefulWidget {
  const GlassTileButton({
    super.key,
    required this.icon,
    required this.tone,
    required this.onPressed,
    required this.semanticLabel,
    this.size = 40,
    this.soft = false,
  });

  final IconData icon;
  final Color tone;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final double size;
  final bool soft;

  @override
  State<GlassTileButton> createState() => _GlassTileButtonState();
}

class _GlassTileButtonState extends State<GlassTileButton> {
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
                child: GlassGlyphTile(
                  tone: widget.tone,
                  size: widget.size,
                  soft: widget.soft,
                  glyph: Icon(widget.icon),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
