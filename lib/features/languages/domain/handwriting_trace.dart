import 'dart:math' as math;

/// Tracing a letter by hand, judged by coverage and nothing else.
///
/// This is deliberately not handwriting recognition: no model, no OCR, no
/// claim that the shape drawn *is* the letter. The board shows the letter
/// as a ghost, the learner traces over it with a finger or a stylus, and
/// the only question answered here is how much of the ghost the ink
/// covered and how much ink landed outside it. A scribble that fills the
/// whole square covers everything and strays everywhere, which is why
/// coverage alone is never the score: [TraceScore.f1] needs both.
///
/// Pure Dart on purpose, like the rest of this folder: the geometry is
/// testable without a phone, a font or a canvas. Coordinates are
/// normalised to the board (0..1 on both axes), so a stroke drawn on a
/// small phone and one drawn on a tablet mean the same thing, and the
/// reference mask the screen rasterises from the glyph lives in the same
/// square. Script direction never enters the geometry: an Arabic letter
/// and a Hangul syllable are both ink in a square, and mirroring either
/// for the interface direction would teach a backwards letter.
library;

/// One sampled point of a stroke, normalised to the board square.
class TracePoint {
  const TracePoint(this.x, this.y);

  final double x;
  final double y;

  /// The same point kept inside the board. A finger that slides off the
  /// edge keeps drawing along it instead of vanishing or wrapping.
  TracePoint get clamped => TracePoint(x.clamp(0.0, 1.0), y.clamp(0.0, 1.0));

  double distanceTo(TracePoint other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  @override
  bool operator ==(Object other) =>
      other is TracePoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'TracePoint($x, $y)';
}

/// One pen-down to pen-up run. A single point is a dot, which is a real
/// stroke in Arabic, Devanagari and Thai, not an error to discard.
typedef TraceStroke = List<TracePoint>;

/// Cells per side of the scoring grid. 24 is fine enough that a kana
/// stroke and its neighbour land in different cells, coarse enough that
/// a fingertip (about 40dp on a 320dp board, three cells wide) is not
/// punished for being a fingertip.
const int traceGrid = 24;

/// How far ink may sit from a reference cell and still count as covering
/// it, in board units: the brush radius plus a third of a cell of mercy
/// for a hand that is learning. Named here so the screen, which knows
/// the brush width in dp, and the tests agree on one number.
const double traceTolerance = 0.035;

/// Drops samples closer than [minStep] to the last kept one. A pan
/// gesture reports far more points than the shape needs, and every kept
/// point is paid for again in [inkCells]; the first and last points of
/// the stroke always survive, so thinning never shortens a stroke.
TraceStroke thinStroke(TraceStroke stroke, {double minStep = 0.004}) {
  if (stroke.length < 3) return [for (final p in stroke) p.clamped];
  final kept = <TracePoint>[stroke.first.clamped];
  for (final p in stroke.sublist(1, stroke.length - 1)) {
    final c = p.clamped;
    if (c.distanceTo(kept.last) >= minStep) kept.add(c);
  }
  kept.add(stroke.last.clamped);
  return kept;
}

/// Total ink length in board units; a dot is 0 and still counts as ink
/// through [inkCells], so length is reported, never used as a gate.
double strokeLength(TraceStroke stroke) {
  var total = 0.0;
  for (var i = 1; i < stroke.length; i++) {
    total += stroke[i].distanceTo(stroke[i - 1]);
  }
  return total;
}

double _segmentDistance(TracePoint p, TracePoint a, TracePoint b) {
  final abx = b.x - a.x;
  final aby = b.y - a.y;
  final lenSq = abx * abx + aby * aby;
  if (lenSq == 0) return p.distanceTo(a);
  final t = (((p.x - a.x) * abx + (p.y - a.y) * aby) / lenSq).clamp(0.0, 1.0);
  return p.distanceTo(TracePoint(a.x + abx * t, a.y + aby * t));
}

/// The grid cells the ink touches, as `row * grid + col` indices.
///
/// A cell counts when its centre is within [tolerance] of any stroke
/// segment (or of a lone dot). Only cells near a segment are examined,
/// so cost follows ink, not the whole grid, and a board scribbled solid
/// still answers in the same pass.
Set<int> inkCells(
  List<TraceStroke> strokes, {
  int grid = traceGrid,
  double tolerance = traceTolerance,
}) {
  final cells = <int>{};
  final cell = 1.0 / grid;
  void mark(TracePoint a, TracePoint b) {
    final minX = math.min(a.x, b.x) - tolerance;
    final maxX = math.max(a.x, b.x) + tolerance;
    final minY = math.min(a.y, b.y) - tolerance;
    final maxY = math.max(a.y, b.y) + tolerance;
    final c0 = math.max(0, (minX / cell).floor());
    final c1 = math.min(grid - 1, (maxX / cell).floor());
    final r0 = math.max(0, (minY / cell).floor());
    final r1 = math.min(grid - 1, (maxY / cell).floor());
    for (var r = r0; r <= r1; r++) {
      for (var c = c0; c <= c1; c++) {
        final centre = TracePoint((c + 0.5) * cell, (r + 0.5) * cell);
        if (_segmentDistance(centre, a, b) <= tolerance) {
          cells.add(r * grid + c);
        }
      }
    }
  }

  for (final stroke in strokes) {
    if (stroke.isEmpty) continue;
    if (stroke.length == 1) {
      mark(stroke.first, stroke.first);
      continue;
    }
    for (var i = 1; i < stroke.length; i++) {
      mark(stroke[i - 1], stroke[i]);
    }
  }
  return cells;
}

/// What one attempt scored. All three are ratios in 0..1.
class TraceScore {
  const TraceScore({
    required this.coverage,
    required this.stray,
    required this.referenceCells,
    required this.inkedCells,
  });

  /// Share of the reference letter's cells the ink covered.
  final double coverage;

  /// Share of the inked cells that fell outside the reference letter.
  final double stray;

  final int referenceCells;
  final int inkedCells;

  /// Harmonic mean of coverage and staying inside the letter. Filling
  /// the square scores coverage 1 and stray near 1, so this stays low;
  /// tracing nothing scores 0. Neither trick is rewarded.
  double get f1 {
    final precision = 1 - stray;
    if (coverage == 0 || precision == 0) return 0;
    return 2 * coverage * precision / (coverage + precision);
  }
}

/// The reference mask grown by [tolerance]: every cell whose centre is
/// within tolerance of a reference cell's centre. Stray is judged
/// against this, not the raw mask, because ink is dilated by the same
/// tolerance in [inkCells] — judging dilated ink against a thin glyph
/// would call an exact trace mostly stray (measured: coverage 1.0,
/// stray 0.72, on a synthetic cross), which punishes the hand for the
/// scorer's own mercy.
Set<int> dilatedReference(
  Set<int> reference, {
  int grid = traceGrid,
  double tolerance = traceTolerance,
}) {
  final cell = 1.0 / grid;
  final reach = (tolerance / cell).ceil();
  final grown = <int>{};
  for (final index in reference) {
    final r = index ~/ grid;
    final c = index % grid;
    for (var dr = -reach; dr <= reach; dr++) {
      for (var dc = -reach; dc <= reach; dc++) {
        final rr = r + dr;
        final cc = c + dc;
        if (rr < 0 || rr >= grid || cc < 0 || cc >= grid) continue;
        if (math.sqrt(dr * dr + dc * dc) * cell <= tolerance + cell / 2) {
          grown.add(rr * grid + cc);
        }
      }
    }
  }
  return grown;
}

/// Scores [ink] against the [reference] mask, or null when there is no
/// reference to score against — an empty mask means the glyph did not
/// rasterise on this phone, and inventing a score for it would be a lie
/// with a percent sign. No ink is a real attempt and scores zero.
/// Coverage reads the raw mask; stray reads the dilated one.
TraceScore? scoreTrace(Set<int> reference, Set<int> ink) {
  if (reference.isEmpty) return null;
  final covered = ink.intersection(reference).length;
  final inside = ink.intersection(dilatedReference(reference)).length;
  return TraceScore(
    coverage: covered / reference.length,
    stray: ink.isEmpty ? 0 : (ink.length - inside) / ink.length,
    referenceCells: reference.length,
    inkedCells: ink.length,
  );
}

/// Whether a language's writing system is one this board exists for.
///
/// The task is the non-Latin scripts — Cyrillic, Greek, Armenian,
/// Georgian, Arabic, Thai, the Indic scripts, kana and kanji, hanzi,
/// Hangul — which is 33 of the 81 languages in `languages.json`, across
/// 19 scripts. The script comes from that table (ISO 15924), never from
/// guessing at the grapheme, and Latin-script languages simply do not
/// get the board: their letters are already on every keyboard the
/// learner owns. An unknown script gets no board either; absence is
/// shown as absence.
bool isTraceableScript(String? script) =>
    script != null && script.isNotEmpty && script != 'Latn';
