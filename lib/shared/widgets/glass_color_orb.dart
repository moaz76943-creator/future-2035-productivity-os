import 'package:material_ui/material_ui.dart';

import '../../core/design_system/tokens.dart';

/// A glass jewel: vertical tint gradient, soft top-left specular highlight,
/// translucent rim and tinted shadow. Selected: animated ring and white check.
class GlassColorOrb extends StatelessWidget {
  const GlassColorOrb({
    super.key,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(color);
    final top = hsl.withLightness((hsl.lightness + 0.14).clamp(0.0, 1.0)).toColor();
    final bottom = hsl.withLightness((hsl.lightness - 0.08).clamp(0.0, 1.0)).toColor();
    return InkResponse(
      onTap: onTap,
      radius: 28,
      child: AnimatedContainer(
        duration: Motion.fast,
        curve: Curves.easeOutCubic,
        width: kMinTouchTarget,
        height: kMinTouchTarget,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? color.withValues(alpha: 0.9) : Colors.transparent,
            width: 2.5,
          ),
          color: selected ? color.withValues(alpha: 0.14) : Colors.transparent,
        ),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [top.withValues(alpha: 0.95), bottom],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.38),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Specular highlight, top-left.
              const Positioned(
                left: 6,
                top: 4,
                child: SizedBox(
                  width: 13,
                  height: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.elliptical(13, 8)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xB3FFFFFF), Color(0x00FFFFFF)],
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedScale(
                scale: selected ? 1 : 0,
                duration: Motion.fast,
                curve: Curves.easeOutBack,
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 20, shadows: [
                  Shadow(color: Color(0x66000000), blurRadius: 3),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
