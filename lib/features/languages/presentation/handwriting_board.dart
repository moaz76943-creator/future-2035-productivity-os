import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/handwriting_trace.dart';
import 'learn_widgets.dart' show directionOfTag, localeOfTag;

/// Trace one letter over its own ghost, then see how much was covered.
///
/// The letter is drawn faint in its own locale and direction — a Shahmukhi
/// or Japanese glyph in the interface's font fallback is a different
/// letter — and the learner draws over it with a finger or a stylus; both
/// arrive as pan gestures, so neither needs a mode. Undo takes back one
/// stroke, clear takes back all of them, and check rasterises the same
/// ghost the learner saw and scores ink against it by coverage (see
/// handwriting_trace.dart). It never claims to recognise the letter.
///
/// No new interface words: the buttons reuse the undo, clear and check
/// labels already translated into all 81 languages, and the result is a
/// count and two percents. A hint sentence in 81 languages is a
/// translation pass of its own, not something to improvise here.
class HandwritingBoard extends StatefulWidget {
  const HandwritingBoard({super.key, required this.grapheme, required this.tag});

  /// The letter to trace, exactly as the pack spells it.
  final String grapheme;

  /// Full tag of the letter's language, for font and direction.
  final String tag;

  @override
  State<HandwritingBoard> createState() => _HandwritingBoardState();
}

class _HandwritingBoardState extends State<HandwritingBoard> {
  final List<TraceStroke> _strokes = [];
  TraceStroke? _current;
  TraceScore? _score;
  bool _checking = false;

  /// Brush width as a share of the board, matched to [traceTolerance] so
  /// what the learner sees is what the scorer counts.
  static const double _brushShare = traceTolerance * 1.4;

  void _addPoint(Offset local, Size size) {
    final p = TracePoint(local.dx / size.width, local.dy / size.height).clamped;
    setState(() {
      _score = null;
      final current = _current;
      if (current == null) {
        _current = [p];
      } else if (current.last.distanceTo(p) >= 0.004) {
        current.add(p);
      }
    });
  }

  void _endStroke() {
    final current = _current;
    if (current == null) return;
    setState(() {
      _strokes.add(thinStroke(current));
      _current = null;
    });
  }

  /// The ghost, rasterised at grid resolution times eight and folded
  /// into reference cells. Alpha is the only channel read: the colour
  /// the ghost is painted in never reaches the score.
  Future<Set<int>> _referenceCells() async {
    const side = traceGrid * 8;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble()));
    final painter = _glyphPainter(side * 1.0, Palette.navy);
    painter.paint(
      canvas,
      Offset((side - painter.width) / 2, (side - painter.height) / 2),
    );
    painter.dispose();
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(side, side);
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        if (data == null) return const {};
        final cells = <int>{};
        const cellPx = side ~/ traceGrid;
        for (var r = 0; r < traceGrid; r++) {
          for (var c = 0; c < traceGrid; c++) {
            var inked = false;
            for (var y = 0; y < cellPx && !inked; y++) {
              for (var x = 0; x < cellPx && !inked; x++) {
                final i = (((r * cellPx + y) * side) + c * cellPx + x) * 4;
                if (data.getUint8(i + 3) > 32) inked = true;
              }
            }
            if (inked) cells.add(r * traceGrid + c);
          }
        }
        return cells;
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  TextPainter _glyphPainter(double side, Color color) => TextPainter(
    text: TextSpan(
      text: widget.grapheme,
      style: TextStyle(color: color, fontSize: side * 0.72, height: 1.0),
    ),
    textDirection: directionOfTag(widget.tag),
    locale: localeOfTag(widget.tag),
  )..layout(maxWidth: side);

  Future<void> _check() async {
    if (_checking || _strokes.isEmpty) return;
    setState(() => _checking = true);
    try {
      final reference = await _referenceCells();
      if (!mounted) return;
      setState(() => _score = scoreTrace(reference, inkCells(_strokes)));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final score = _score;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          label: '${l10n.secLetters}: ${widget.grapheme}',
          child: AspectRatio(
            aspectRatio: 1,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxWidth);
                return GestureDetector(
                  key: const Key('handwritingBoard'),
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (d) => _addPoint(d.localPosition, size),
                  onPanUpdate: (d) => _addPoint(d.localPosition, size),
                  onPanEnd: (_) => _endStroke(),
                  onPanCancel: _endStroke,
                  child: CustomPaint(
                    size: size,
                    painter: _BoardPainter(
                      grapheme: widget.grapheme,
                      tag: widget.tag,
                      strokes: [..._strokes, ?_current],
                      brushShare: _brushShare,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: Space.sm),
        Row(
          children: [
            IconButton(
              key: const Key('handwritingUndo'),
              tooltip: l10n.actionUndo,
              icon: const Icon(Icons.undo_rounded),
              onPressed: _strokes.isEmpty
                  ? null
                  : () => setState(() {
                      _strokes.removeLast();
                      _score = null;
                    }),
            ),
            IconButton(
              key: const Key('handwritingClear'),
              tooltip: l10n.actionClear,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _strokes.isEmpty
                  ? null
                  : () => setState(() {
                      _strokes.clear();
                      _score = null;
                    }),
            ),
            const Spacer(),
            if (score != null) ...[
              Icon(Icons.track_changes_rounded, color: Palette.lagoonInk),
              const SizedBox(width: Space.xxs),
              Text(
                context.fmt.percent(score.coverage),
                key: const Key('handwritingCoverage'),
                style: context.text.titleMedium,
              ),
              const SizedBox(width: Space.md),
              Icon(Icons.border_outer_rounded, color: Palette.ink3),
              const SizedBox(width: Space.xxs),
              Text(
                context.fmt.percent(score.stray),
                key: const Key('handwritingStray'),
                style: context.text.titleMedium,
              ),
              const SizedBox(width: Space.md),
            ],
            FilledButton.icon(
              key: const Key('handwritingCheck'),
              onPressed: _strokes.isEmpty || _checking ? null : _check,
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.studyCheck),
            ),
          ],
        ),
        if (score != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: LinearProgressIndicator(
              value: score.f1,
              color: Palette.lagoon,
              backgroundColor: Palette.mist,
            ),
          ),
      ],
    );
  }
}

/// The ghost letter, guide lines and ink. Light surfaces only, like the
/// rest of the app; the ghost is silver so ink always reads darker.
class _BoardPainter extends CustomPainter {
  const _BoardPainter({
    required this.grapheme,
    required this.tag,
    required this.strokes,
    required this.brushShare,
  });

  final String grapheme;
  final String tag;
  final List<TraceStroke> strokes;
  final double brushShare;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final board = RRect.fromRectAndRadius(rect, const Radius.circular(Radii.md));
    canvas.drawRRect(board, Paint()..color = Palette.white);
    canvas.drawRRect(
      board,
      Paint()
        ..color = Palette.pearl
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.save();
    canvas.clipRRect(board);
    final guide = Paint()
      ..color = Palette.mist
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      guide,
    );
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      guide,
    );
    final ghost = TextPainter(
      text: TextSpan(
        text: grapheme,
        style: TextStyle(
          color: Palette.silver.withValues(alpha: 0.55),
          fontSize: size.width * 0.72,
          height: 1.0,
        ),
      ),
      textDirection: directionOfTag(tag),
      locale: localeOfTag(tag),
    )..layout(maxWidth: size.width);
    ghost.paint(
      canvas,
      Offset((size.width - ghost.width) / 2, (size.height - ghost.height) / 2),
    );
    ghost.dispose();
    final ink = Paint()
      ..color = Palette.aurora
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * brushShare
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      final points = [
        for (final p in stroke) Offset(p.x * size.width, p.y * size.height),
      ];
      if (points.length == 1) {
        canvas.drawCircle(
          points.first,
          size.width * brushShare / 2,
          Paint()..color = Palette.aurora,
        );
        continue;
      }
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, ink);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BoardPainter old) =>
      old.grapheme != grapheme ||
      old.tag != tag ||
      old.strokes.length != strokes.length ||
      (strokes.isNotEmpty &&
          (old.strokes.isEmpty || old.strokes.last.length != strokes.last.length));
}
