import 'package:material_ui/material_ui.dart';

import 'glass_art.dart';

/// A glass picture that fits any box without distorting its rim: the four
/// corners and the four edges keep their drawing, only the flat glass in the
/// middle grows. [inset] is measured in the picture's own pixels; the corners
/// are shown at `inset / scale` logical pixels. [child] sits on top.
///
/// Built from plain widgets (nine clipped copies of the same file) so it needs
/// no image decoding code and works the same in LTR and RTL.
class GlassNineSlice extends StatelessWidget {
  const GlassNineSlice({
    super.key,
    required this.art,
    required this.inset,
    required this.scale,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final GlassArt art;

  /// Cap sizes in picture pixels (left/top/right/bottom).
  final EdgeInsets inset;

  /// Picture pixels per logical pixel for the caps (bigger = smaller caps).
  final double scale;
  final EdgeInsetsGeometry padding;
  final Widget child;

  /// Insets that turn a capsule-shaped picture into a pill of about
  /// [pillHeight] logical pixels: round ends, thin straight sides.
  static (EdgeInsets, double) pill(GlassArt art, {double pillHeight = 88}) {
    final h = art.height.toDouble();
    return (EdgeInsets.fromLTRB(h * 0.5, h * 0.4, h * 0.5, h * 0.4), h / pillHeight);
  }

  @override
  Widget build(BuildContext context) {
    final l = inset.left / scale;
    final t = inset.top / scale;
    final r = inset.right / scale;
    final b = inset.bottom / scale;
    final h = art.height.toDouble();
    return Stack(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: RepaintBoundary(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: t, child: _row(0, inset.top, l, r)),
                  Expanded(child: _row(inset.top, h - inset.bottom, l, r)),
                  SizedBox(height: b, child: _row(h - inset.bottom, h, l, r)),
                ],
              ),
            ),
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(minWidth: l + r, minHeight: t + b),
          child: Padding(padding: padding, child: child),
        ),
      ],
    );
  }

  Row _row(double y0, double y1, double l, double r) {
    final w = art.width.toDouble();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: l, child: _SlicePiece(art, 0, inset.left, y0, y1)),
        Expanded(child: _SlicePiece(art, inset.left, w - inset.right, y0, y1)),
        SizedBox(width: r, child: _SlicePiece(art, w - inset.right, w, y0, y1)),
      ],
    );
  }
}

/// One rectangle (x0..x1, y0..y1 in picture pixels) of the picture, scaled to
/// fill whatever box it is given.
class _SlicePiece extends StatelessWidget {
  const _SlicePiece(this.art, this.x0, this.x1, this.y0, this.y1);

  final GlassArt art;
  final double x0;
  final double x1;
  final double y0;
  final double y1;

  /// Alignment that puts the piece starting at [start] (of [whole]) in view.
  static double _align(double start, double piece, double whole) =>
      whole - piece <= 0 ? 0 : 2 * start / (whole - piece) - 1;

  @override
  Widget build(BuildContext context) {
    final w = art.width.toDouble();
    final h = art.height.toDouble();
    return FittedBox(
      fit: BoxFit.fill,
      child: ClipRect(
        child: Align(
          alignment: Alignment(_align(x0, x1 - x0, w), _align(y0, y1 - y0, h)),
          widthFactor: (x1 - x0) / w,
          heightFactor: (y1 - y0) / h,
          child: SizedBox(
            width: w,
            height: h,
            child: Image.asset(
              art.asset,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.high,
              isAntiAlias: true,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}
