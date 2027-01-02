import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/backup/backup_values.dart';
import 'package:future_os/core/design_system/tokens.dart';
import 'package:future_os/core/files/zip_reader.dart';
import 'package:future_os/core/theme/deep_focus_visuals.dart';
import 'package:future_os/features/flashcards/domain/srs_scheduler.dart';
import 'package:future_os/features/languages/domain/content_srs.dart';
import 'package:future_os/features/languages/domain/story_episode_display.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// A one-entry ZIP built by hand, so the declared sizes can lie.
Uint8List _zip({
  required List<int> data,
  required int method,
  required int declaredSize,
  int nameLenOverride = -1,
}) {
  final name = 'a.txt'.codeUnits;
  final out = BytesBuilder();
  void u16(int v) => out.add([v & 0xFF, (v >> 8) & 0xFF]);
  void u32(int v) =>
      out.add([v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF]);
  // Local header.
  u32(0x04034b50);
  u16(20);
  u16(0);
  u16(method);
  u16(0);
  u16(0);
  u32(0);
  u32(data.length);
  u32(declaredSize);
  u16(name.length);
  u16(0);
  out.add(name);
  out.add(data);
  final central = out.length;
  // Central directory.
  u32(0x02014b50);
  u16(20);
  u16(20);
  u16(0);
  u16(method);
  u16(0);
  u16(0);
  u32(0);
  u32(data.length);
  u32(declaredSize);
  u16(nameLenOverride < 0 ? name.length : nameLenOverride);
  u16(0);
  u16(0);
  u16(0);
  u16(0);
  u32(0);
  u32(0);
  out.add(name);
  final centralSize = out.length - central;
  // End of central directory.
  u32(0x06054b50);
  u16(0);
  u16(0);
  u16(1);
  u16(1);
  u32(centralSize);
  u32(central);
  u16(0);
  return out.takeBytes();
}

void main() {
  group('audit section 1: contrast', () {
    test('every module hue fill carries white text at >= 4.5:1', () {
      for (final hue in ModuleHue.values) {
        expect(
          _contrast(Colors.white, fillForWhiteText(hue.a)),
          greaterThanOrEqualTo(4.5),
          reason: '$hue',
        );
      }
      expect(
        _contrast(Colors.white, fillForWhiteText(DeepFocusVisuals.tealPrimary)),
        greaterThanOrEqualTo(4.5),
      );
      // Negative mutation: the raw fill really is below the bar.
      expect(_contrast(Colors.white, Palette.lagoon), lessThan(4.5));
      expect(_contrast(Palette.lagoonInk, Colors.white), greaterThanOrEqualTo(4.5));
    });
  });

  group('audit section 2: story display', () {
    test('whitespace cliffhanger and blank words render as absence', () {
      expect(storyCliffhanger({'cliffhanger': '   '}), isNull);
      expect(storyCliffhanger({'cliffhanger': ' Next '}), 'Next');
      final words = storyWords({
        'target_words': [
          {'word': '  '},
          {'word': ' huis '},
          {'word': 'huis'},
        ],
      }, 'en');
      expect(words.map((w) => w.word), ['huis']);
    });
  });

  group('audit section 3: zip and backup values', () {
    test('truncated central directory returns null, never throws', () {
      final bytes = _zip(data: [1, 2, 3], method: 0, declaredSize: 3, nameLenOverride: 60000);
      expect(ZipReader.open(bytes), isNull);
    });

    test('valid stored and deflated entries still read', () {
      final stored = ZipReader.open(_zip(data: 'hello'.codeUnits, method: 0, declaredSize: 5));
      expect(stored!.readText('a.txt'), 'hello');
      final deflated = ZLibEncoder(raw: true).convert(List.filled(1000, 65));
      final zip = ZipReader.open(_zip(data: deflated, method: 8, declaredSize: 1000));
      expect(zip!.read('a.txt')!.length, 1000);
    });

    test('lying declared size cannot expand past maxBytes', () {
      final deflated = ZLibEncoder(raw: true).convert(List.filled(100000, 65));
      final zip = ZipReader.open(_zip(data: deflated, method: 8, declaredSize: 10));
      expect(zip!.read('a.txt', maxBytes: 1000), isNull);
      final stored = ZipReader.open(
        _zip(data: List.filled(5000, 66), method: 0, declaredSize: 10),
      );
      expect(stored!.read('a.txt', maxBytes: 1000), isNull);
    });

    test('backup values without a column type are refused', () {
      expect(() => backupVariable([1, 2]), throwsFormatException);
      expect(() => backupVariable({r'$b64': 'AA==', 'extra': 1}), throwsFormatException);
      expect(backupVariable({r'$b64': 'AA=='}).value, [0]);
      expect(backupVariable('x').value, 'x');
      expect(backupVariable(null).value, isNull);
    });
  });

  group('audit section 4: FSRS and content SRS', () {
    test('a lapse keeps the repetition count', () {
      const s = SrsScheduler();
      final now = DateTime(2026, 11, 16);
      final card = SrsCard(
        state: CardState.review,
        stability: 20,
        difficulty: 5,
        intervalDays: 20,
        repetitions: 7,
        lapses: 1,
        dueAt: now,
        lastReviewAt: now.subtract(const Duration(days: 20)),
      );
      final lapsed = s.review(card, ReviewRating.again, now);
      expect(lapsed.repetitions, 7);
      expect(lapsed.lapses, 2);
      expect(lapsed.state, CardState.relearning);
      expect(s.preview(card, now)[ReviewRating.again]!.repetitions, 7);
    });

    test('retention outside (0, 1) clamps instead of throwing', () {
      expect(Fsrs.interval(10, 0), greaterThan(0));
      expect(Fsrs.interval(10, 1), greaterThan(0));
      expect(Fsrs.interval(10, 2).isFinite, isTrue);
      expect(Fsrs.interval(10, -1).isFinite, isTrue);
    });

    test('content SRS boundaries clamp instead of throwing', () {
      expect(ContentRef.parse('en'), isNull);
      expect(ContentRef.parse('en|words|W1')!.itemId, 'W1');
      expect(
        ContentSrs.ratingFromExposure(questionsTotal: 3, questionsCorrect: 9),
        ReviewRating.good,
      );
      expect(
        ContentSrs.ratingFromExposure(questionsTotal: 3, questionsCorrect: -2),
        ReviewRating.again,
      );
      expect(ContentSrs.dueQueue(const [], DateTime(2026), limit: -1), isEmpty);
      expect(ContentSrs.forecast(const [], DateTime(2026), days: -3), isEmpty);
    });
  });
}
