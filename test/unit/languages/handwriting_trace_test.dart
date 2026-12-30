import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/handwriting_trace.dart';

/// The tracing geometry, judged without a phone or a font: synthetic
/// masks stand in for the rasterised ghost, so these numbers are the
/// scorer's contract, not a claim about any device's glyphs.
void main() {
  group('isTraceableScript', () {
    test('every non-Latin script of the 81 languages gets the board', () {
      // The 20 scripts languages.json names besides Latn, sampled by the
      // families the board exists for.
      for (final script in [
        'Cyrl', 'Grek', 'Armn', 'Geor', 'Arab', 'Thai', 'Deva', 'Beng',
        'Taml', 'Telu', 'Gujr', 'Knda', 'Mlym', 'Guru', 'Sinh', 'Jpan',
        'Hans', 'Hant', 'Kore',
      ]) {
        expect(isTraceableScript(script), isTrue, reason: script);
      }
    });

    test('Latin and unknown scripts get no board', () {
      expect(isTraceableScript('Latn'), isFalse);
      expect(isTraceableScript(null), isFalse);
      expect(isTraceableScript(''), isFalse);
    });
  });

  group('thinStroke', () {
    test('keeps first and last, drops crowded samples, clamps edges', () {
      final stroke = thinStroke(const [
        TracePoint(-0.2, 0.5),
        TracePoint(0.001, 0.5),
        TracePoint(0.002, 0.5),
        TracePoint(0.5, 0.5),
        TracePoint(1.2, 0.5),
      ]);
      expect(stroke.first, const TracePoint(0, 0.5));
      expect(stroke.last, const TracePoint(1, 0.5));
      expect(stroke.length, lessThan(5));
      expect(stroke, contains(const TracePoint(0.5, 0.5)));
    });

    test('a dot survives thinning', () {
      expect(thinStroke(const [TracePoint(0.3, 0.3)]), hasLength(1));
    });
  });

  group('inkCells', () {
    test('a horizontal stroke inks its row and not the far rows', () {
      final cells = inkCells([
        [const TracePoint(0.1, 0.5), const TracePoint(0.9, 0.5)],
      ]);
      final rows = {for (final c in cells) c ~/ traceGrid};
      expect(rows, contains(12));
      expect(rows.any((r) => r < 9 || r > 15), isFalse);
      expect(cells.length, greaterThan(15));
    });

    test('a single dot inks cells around itself only', () {
      final cells = inkCells([
        [const TracePoint(0.5, 0.5)],
      ]);
      expect(cells, isNotEmpty);
      expect(cells.length, lessThan(12));
    });

    test('no strokes, no ink', () {
      expect(inkCells(const []), isEmpty);
      expect(inkCells([const []]), isEmpty);
    });
  });

  group('scoreTrace', () {
    final reference = {for (var i = 0; i < 100; i++) i};

    test('tracing the whole letter inside itself scores full marks', () {
      final score = scoreTrace(reference, {...reference})!;
      expect(score.coverage, 1);
      expect(score.stray, 0);
      expect(score.f1, 1);
    });

    test('filling the square is not rewarded', () {
      final all = {for (var i = 0; i < traceGrid * traceGrid; i++) i};
      final score = scoreTrace(reference, all)!;
      expect(score.coverage, 1);
      expect(score.stray, greaterThan(0.6));
      expect(score.f1, lessThan(0.45));
    });

    test('half covered, nothing stray, is half', () {
      final score = scoreTrace(reference, {for (var i = 0; i < 50; i++) i})!;
      expect(score.coverage, 0.5);
      expect(score.stray, 0);
      expect(score.f1, closeTo(2 / 3, 0.001));
    });

    test('no ink scores zero, no reference scores nothing', () {
      expect(scoreTrace(reference, const {})!.f1, 0);
      expect(scoreTrace(const {}, reference), isNull);
    });

    test('ink entirely outside the letter covers nothing', () {
      final score = scoreTrace(reference, {500, 501, 502})!;
      expect(score.coverage, 0);
      expect(score.stray, 1);
      expect(score.f1, 0);
    });
  });

  test('strokeLength measures the path, a dot is zero', () {
    expect(
      strokeLength(const [TracePoint(0, 0), TracePoint(0.3, 0.4)]),
      closeTo(0.5, 0.001),
    );
    expect(strokeLength(const [TracePoint(0.5, 0.5)]), 0);
  });
}
