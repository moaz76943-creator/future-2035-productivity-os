import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/deep_focus_visuals.dart';

/// Gradient pairs for rings (board: teal, lavender, green).
enum GlassTone {
  teal(DeepFocusVisuals.emerald, DeepFocusVisuals.aqua),
  lavender(Color(0xFF7B61D9), Color(0xFFB9A8F5)),
  mint(Color(0xFF2FAE7C), DeepFocusVisuals.mint);

  const GlassTone(this.from, this.to);

  final Color from;
  final Color to;
}

/// Progress ring painted in code (the art has no numbers). Only the ring
/// repaints while [value] animates; [child] (e.g. the percent text) is built
/// once. Sweep follows the reading direction: clockwise in LTR, mirrored in RTL.
class GlassProgressRing extends StatelessWidget {
  const GlassProgressRing({
    super.key,
    required this.value,
    this.size = 56,
    this.stroke = 6,
    this.tone = GlassTone.teal,
    this.child,
    this.semanticsLabel,
  });

  /// 0..1 (clamped).
  final double value;
  final double size;
  final double stroke;
  final GlassTone tone;
  final Widget? child;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final v = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticsLabel,
      value: '${(v * 100).round()}%',
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: v),
          duration: reduce ? Duration.zero : const Duration(milliseconds: 480),
          curve: const Cubic(0.2, 0.0, 0.0, 1.0),
          child: child,
          builder: (context, animated, child) => CustomPaint(
            size: Size.square(size),
            painter: _GlassRingPainter(animated, stroke, rtl, tone),
            child: SizedBox.square(dimension: size, child: Center(child: child)),
          ),
        ),
      ),
    );
  }
}

class _GlassRingPainter extends CustomPainter {
  _GlassRingPainter(this.value, this.stroke, this.rtl, this.tone);

  final double value;
  final double stroke;
  final bool rtl;
  final GlassTone tone;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final ring = rect.deflate(stroke / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = tone.from.withValues(alpha: 0.16);
    canvas.drawArc(ring, 0, math.pi * 2, false, track);
    if (value <= 0) return;

    final sweep = math.pi * 2 * value;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: [tone.from, tone.to],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);
    canvas.save();
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    canvas.drawArc(ring, -math.pi / 2, sweep, false, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlassRingPainter old) =>
      old.value != value || old.stroke != stroke || old.rtl != rtl || old.tone != tone;
}

/// Small count pill whose text cross-fades when [label] changes (the caller
/// formats it, so digits follow the app language).
class GlassCountBadge extends StatelessWidget {
  const GlassCountBadge({super.key, required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? DeepFocusVisuals.emerald;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(DeepFocusVisuals.pillRadius),
        border: Border.all(color: tint.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Text(
            label,
            key: ValueKey(label),
            maxLines: 1,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: tint,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
