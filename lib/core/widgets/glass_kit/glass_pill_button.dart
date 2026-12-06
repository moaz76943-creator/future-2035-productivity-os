import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';

/// Glass capsule button drawn in code, in the same finish as `GlassGlyphTile`:
/// a soft [tone] (light on top, deeper below), a pearl rim, a sheen over the
/// upper half and a tinted (never dark) shadow, the label in white. It is as
/// wide as its label needs; a long label scales down instead of overflowing.
/// A pill drawn lower than 44dp keeps a 44dp-high touch target.
class GlassPillButton extends StatefulWidget {
  const GlassPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.tone = DeepFocusVisuals.tealPrimary,
    this.height = 40,
    this.leading,
  });

  final String label;

  /// Null disables the button (dimmed, no tap).
  final VoidCallback? onPressed;
  final Color tone;
  final double height;
  final Widget? leading;

  @override
  State<GlassPillButton> createState() => _GlassPillButtonState();
}

class _GlassPillButtonState extends State<GlassPillButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final h = widget.height;
    final tone = widget.tone;
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w700,
      shadows: [
        Shadow(color: tone.withValues(alpha: 0.7), blurRadius: 3, offset: const Offset(0, 1)),
      ],
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        onTap: widget.onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: AnimatedScale(
              scale: _pressed ? 0.96 : 1,
              duration: const Duration(milliseconds: 120),
              child: Opacity(
                opacity: enabled ? 1 : 0.5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color.lerp(tone, Colors.white, 0.4)!, tone],
                    ),
                    borderRadius: BorderRadius.circular(h / 2),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.4),
                    boxShadow: [
                      BoxShadow(
                        color: tone.withValues(alpha: 0.32),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: h * 2, minHeight: h),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Glass sheen over the upper half.
                        PositionedDirectional(
                          start: h * 0.3,
                          end: h * 0.3,
                          top: h * 0.07,
                          height: h * 0.34,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.white.withValues(alpha: 0.5),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(h / 2),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: h * 0.5),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (widget.leading != null) ...[
                                  widget.leading!,
                                  const SizedBox(width: 6),
                                ],
                                Text(widget.label, maxLines: 1, style: style),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
