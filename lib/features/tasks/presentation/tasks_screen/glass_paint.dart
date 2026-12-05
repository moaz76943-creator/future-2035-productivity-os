part of '../tasks_screen.dart';

// Palette of the Tasks screen. All light: pearl glass, turquoise and gold (no black).
const _titleInk = Color(0xFF0B5B66);
const _bodyInk = Color(0xFF173A43);
const _tealTop = Color(0xFF6FD8B3);
const _tealBottom = Color(0xFF34B88A);
const _goldLight = Color(0xFFFFEBB0);
const _gold = Color(0xFFE9C36D);
const _goldDeep = Color(0xFFC99A3C);

const _goldGradient = LinearGradient(
  // Painted without a text direction, and the sheen reads the same mirrored.
  begin: Alignment(-1, -1),
  end: Alignment(1, 1),
  colors: [_goldLight, _gold, _goldDeep, _goldLight],
  stops: [0, 0.35, 0.7, 1],
);

const _tealGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [_tealTop, _tealBottom],
);

/// Soft pearl glass: a white sheen fading into pale aqua, a bright rim and a
/// faint turquoise glow (never a dark shadow).
BoxDecoration _glassDecoration({double radius = 22}) => BoxDecoration(
  borderRadius: BorderRadius.circular(radius),
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.white.withValues(alpha: 0.94), const Color(0xFFE4F3FC).withValues(alpha: 0.74)],
  ),
  border: Border.all(color: Colors.white.withValues(alpha: 0.96), width: 1.2),
  boxShadow: const [BoxShadow(color: Color(0x2214B8A6), blurRadius: 16, offset: Offset(0, 6))],
);

/// The glowing turquoise body with a glossy top half.
BoxDecoration _tealDecoration({double radius = 999}) => BoxDecoration(
  borderRadius: BorderRadius.circular(radius),
  gradient: _tealGradient,
  boxShadow: const [BoxShadow(color: Color(0x6634B88A), blurRadius: 16, offset: Offset(0, 5))],
);

/// A thin gold ring around [child]. The ring is a gradient stroke painted over
/// the edge, so a translucent [child] never shows gold behind it.
class _GoldRim extends StatelessWidget {
  const _GoldRim({required this.child, this.radius = 999, this.width = 1.4, this.glow = false});

  final Widget child;
  final double radius;
  final double width;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: glow
            ? const [BoxShadow(color: Color(0x44E9C36D), blurRadius: 14, offset: Offset(0, 4))]
            : null,
      ),
      child: CustomPaint(
        foregroundPainter: _RimPainter(radius: radius, width: width),
        child: ClipRRect(borderRadius: shape, child: child),
      ),
    );
  }
}

class _RimPainter extends CustomPainter {
  const _RimPainter({required this.radius, required this.width});

  final double radius;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(radius, size.shortestSide / 2) - width / 2;
    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(width / 2, width / 2, size.width - width, size.height - width),
      Radius.circular(r),
    );
    canvas.drawRRect(
      box,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = _goldGradient.createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_RimPainter old) => old.radius != radius || old.width != width;
}

/// Golden curved line under the title: thin at both ends, fuller in the middle.
/// The high end follows the reading start (it is mirrored in LTR).
class _GoldSwooshPainter extends CustomPainter {
  const _GoldSwooshPainter({required this.rtl});
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (!rtl) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    const t = 3.4;
    final path = Path()
      ..moveTo(0, h * 0.78)
      ..cubicTo(w * 0.28, h * 1.1, w * 0.62, h * 0.95, w, h * 0.08)
      ..cubicTo(w * 0.64, h * 0.95 + t, w * 0.3, h * 1.1 + t, 0, h * 0.78)
      ..close();
    final rect = Offset.zero & size;
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x00E9C36D), _gold, _goldDeep, _goldLight],
          stops: [0, 0.25, 0.7, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GoldSwooshPainter old) => old.rtl != rtl;
}

/// Four-pointed golden star (a slim diamond with curved sides).
class _SparklePainter extends CustomPainter {
  const _SparklePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final k = r * 0.16;
    final star = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + k, c.dy - k, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + k, c.dy + k, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - k, c.dy + k, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - k, c.dy - k, c.dx, c.dy - r)
      ..close();
    canvas.drawCircle(
      c,
      r * 0.8,
      Paint()
        ..color = const Color(0x55FFEBB0)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(star, Paint()..shader = _goldGradient.createShader(Offset.zero & size));
  }

  @override
  bool shouldRepaint(_SparklePainter old) => false;
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(size: Size.square(size), painter: const _SparklePainter()),
    );
  }
}
