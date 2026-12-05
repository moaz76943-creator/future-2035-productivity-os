import 'package:material_ui/material_ui.dart';

import 'glass_art.dart';

/// Glass capsule button: the picture is the body, the label is a widget.
/// The size follows the art's ratio (no stretch): give [height], the width is
/// derived. A long label scales down instead of overflowing.
class GlassPillButton extends StatefulWidget {
  const GlassPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.art = GlassArt.startPill,
    this.height = 52,
    this.leading,
  });

  final String label;

  /// Null disables the button (dimmed, no tap).
  final VoidCallback? onPressed;
  final GlassArt art;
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
    final width = widget.height * widget.art.aspectRatio;
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w800,
      shadows: const [Shadow(color: Color(0x66063B40), blurRadius: 3, offset: Offset(0, 1))],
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
        // A pill drawn lower than 44dp keeps a 44dp-high touch target.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Align(
            widthFactor: 1,
            child: AnimatedScale(
              scale: _pressed ? 0.96 : 1,
              duration: const Duration(milliseconds: 120),
              child: Opacity(
                opacity: enabled ? 1 : 0.5,
                child: SizedBox(
                  width: width,
                  height: widget.height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        widget.art.asset,
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.high,
                        isAntiAlias: true,
                        gaplessPlayback: true,
                        excludeFromSemantics: true,
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: widget.height * 0.5),
                        child: Center(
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
                      ),
                    ],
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
