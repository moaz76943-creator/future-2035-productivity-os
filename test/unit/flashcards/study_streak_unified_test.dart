import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/study_streak.dart';
import 'package:future_os/features/languages/domain/daily_return.dart';

/// One streak rule, two surfaces. The flashcards activity and the
/// languages return system keep different days, but the arithmetic on
/// top of them is StudyStreak.currentOrdinals for both now, and these
/// cases hold the two doors to the same answer.
void main() {
  DateTime d(int day) => DateTime(2026, 3, day);

  test('the DateTime door and the ordinal door agree', () {
    final days = {d(1), d(2), d(3), d(5), d(6), d(7), d(8)};
    for (final shield in [false, true]) {
      expect(
        StudyStreak.current(days, d(8), shield: shield),
        StudyStreak.currentOrdinals({1, 2, 3, 5, 6, 7, 8}, 8, shield: shield),
      );
      expect(
        StudyStreak.current(days, d(9), shield: shield),
        StudyStreak.currentOrdinals({1, 2, 3, 5, 6, 7, 8}, 9, shield: shield),
        reason: 'today is not over yet, on either door',
      );
    }
  });

  test('a clock-change weekend still counts civil days once', () {
    // European clocks move on 2026-03-29; fields, not hours, decide.
    final days = {d(28), d(29), d(30)};
    expect(StudyStreak.current(days, d(30)), 3);
  });

  test('rest pauses a run without growing it, and only a real run', () {
    bool rest(int day) => day == 4 || day == 9;
    expect(StudyStreak.currentOrdinals({1, 2, 3, 5, 6}, 6, isRest: rest), 5);
    expect(StudyStreak.currentOrdinals({5, 6}, 6, isRest: rest), 2,
        reason: 'rest before the first study day earns nothing');
    expect(StudyStreak.currentOrdinals({7, 8}, 9, isRest: rest), 2,
        reason: 'today is rest, so the run is paused, not broken');
    expect(StudyStreak.currentOrdinals(const {}, 9, isRest: rest), 0);
  });

  test('the return system counts by the same rule, shield included', () {
    final s = ReturnState();
    final base = civilOrdinal(DateTime(2026, 3, 1));
    for (final o in [0, 1, 2, 4, 5, 6, 7]) {
      s.record('e$o', base + o, items: 3, minutes: 10);
    }
    expect(s.streak(base + 7).current,
        StudyStreak.currentOrdinals({0, 1, 2, 4, 5, 6, 7}, 7, shield: true));
    expect(s.streak(base + 7).current, 7, reason: 'one miss in seven days is forgiven');
    s.declareRest(base + 8);
    expect(s.streak(base + 8).current, 7);
    expect(s.streak(base + 8).restToday, isTrue);
  });
}
