import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/reading/domain/contrast.dart';
import 'package:future_os/features/reading/domain/reading_estimate.dart';
import 'package:future_os/features/reading/domain/reading_prefs.dart';
import 'package:future_os/features/reading/domain/reading_style.dart';
import 'package:future_os/features/reading/domain/text_chunker.dart';

void main() {
  test('every preset background is light and every preset ink is readable on all of them', () {
    for (final bg in readingBackgrounds) {
      expect(Contrast.luminance(Color(bg)), greaterThan(0.85));
      for (final ink in readingInks) {
        expect(Contrast.readable(Color(ink), Color(bg)), isTrue, reason: '$ink on $bg');
      }
    }
  });

  test('contrast guard refuses unreadable ink and never lets a background go dark', () {
    const style = ReadingStyle();
    final (same, ok) = style.withInk(const Color(0xFFE0E0E0));
    expect(ok, isFalse);
    expect(same.ink, style.ink);
    final (changed, ok2) = style.withInk(const Color(0xFF123456));
    expect(ok2, isTrue);
    expect(changed.ink, 0xFF123456);
    final dark = style.withBackground(const Color(0xFF101010));
    expect(Contrast.luminance(dark.backgroundColor), greaterThan(0.7));
    expect(dark.readable, isTrue);
  });

  test('style survives a round trip and bad values are clamped', () {
    final s = const ReadingStyle(fontSize: 30, weight: 700, font: ReadingFont.serif).copyWith(hPadding: 40);
    final back = ReadingStyle.decode(s.encode());
    expect(back.fontSize, 30);
    expect(back.weight, 700);
    expect(back.font, ReadingFont.serif);
    expect(back.hPadding, 40);
    final bad = ReadingStyle.decode('{"size": 999, "bg": ${0xFF000000}, "ink": ${0xFF000000}}');
    expect(bad.fontSize, 44);
    expect(bad.readable, isTrue);
    expect(ReadingStyle.decode('not json').fontSize, 22);
  });

  test('prefs: slow default, rate clamp, speed ramp, round trip', () {
    const p = ReadingPrefs();
    expect(p.rate, 0.85);
    expect(p.copyWith(rate: 5).rate, 2.0);
    expect(p.copyWith(rate: 0.1).rate, 0.4);
    final r = p.copyWith(repeat: 3, ramp: true, rate: 1.0);
    expect([r.rateFor(0), r.rateFor(1), r.rateFor(2), r.rateFor(7)], [0.75, 0.9, 1.0, 1.0]);
    expect(p.copyWith(repeat: 3).rateFor(0), 0.85);
    final back = ReadingPrefs.decode(p.copyWith(mode: ReadMode.phrase, wordsPerChunk: 4, pauseMs: autoPause).encode());
    expect((back.mode, back.wordsPerChunk, back.pauseMs), (ReadMode.phrase, 4, autoPause));
  });

  test('time estimate grows with repeats and shrinks with speed', () {
    final p = PreparedText('One two three four. Five six seven eight. Nine ten eleven twelve.');
    final c = p.chunks(ReadMode.sentence);
    Duration est(double rate, int repeat, int pause) => estimateRemaining(
      chunks: c, textLength: p.text.length, from: 0, rate: rate, repeat: repeat, pauseMs: pause, unspaced: false);
    expect(est(1, 3, 0), greaterThan(est(1, 1, 0)));
    expect(est(0.5, 1, 0), greaterThan(est(1, 1, 0)));
    expect(est(1, 1, 2000), greaterThan(est(1, 1, 0)));
    expect(estimateRemaining(chunks: c, textLength: 10, from: 3, rate: 1, repeat: 1, pauseMs: 0, unspaced: false), Duration.zero);
  });
}
