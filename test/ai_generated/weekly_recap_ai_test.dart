import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/analytics/domain/weekly_recap.dart';

void main() {
  group('WeeklyRecap', () {
    test('constructor stores provided values', () {
      const recap = WeeklyRecap(focusMinutes: 120, activeDays: 4, topProject: 'Deep Work');

      expect(recap.focusMinutes, 120);
      expect(recap.activeDays, 4);
      expect(recap.topProject, 'Deep Work');
    });

    test('from returns null when focusSeconds is under 60', () {
      expect(
        WeeklyRecap.from(
          focusSeconds: 0,
          dailyMinutes: const [0.0, 0.5],
          projects: const [(name: 'Work', seconds: 59)],
        ),
        isNull,
      );

      expect(
        WeeklyRecap.from(
          focusSeconds: 59,
          dailyMinutes: const [0.9],
          projects: const [(name: 'Work', seconds: 59)],
        ),
        isNull,
      );
    });

    test('from returns recap at 60 seconds boundary', () {
      final recap = WeeklyRecap.from(
        focusSeconds: 60,
        dailyMinutes: const [1.0, 0.0, 0.0],
        projects: const [(name: 'Reading', seconds: 60)],
      );

      expect(recap, isNotNull);
      expect(recap!.focusMinutes, 1);
      expect(recap.activeDays, 1);
      expect(recap.topProject, 'Reading');
    });

    test('from floors focusSeconds to whole minutes', () {
      final recap = WeeklyRecap.from(
        focusSeconds: 119,
        dailyMinutes: const [1.98],
        projects: const [],
      );

      expect(recap, isNotNull);
      expect(recap!.focusMinutes, 1);
    });

    test('from counts only days with strictly positive minutes', () {
      final recap = WeeklyRecap.from(
        focusSeconds: 300,
        dailyMinutes: const [0.0, -1.0, 0.1, 5.0, 0.0, 2.5, 0.0],
        projects: const [],
      );

      expect(recap, isNotNull);
      expect(recap!.activeDays, 3);
    });

    test('from picks project with highest seconds and trims name', () {
      final recap = WeeklyRecap.from(
        focusSeconds: 600,
        dailyMinutes: const [10.0],
        projects: const [
          (name: 'Alpha', seconds: 200),
          (name: '  Beta  ', seconds: 400),
          (name: 'Gamma', seconds: 400),
        ],
      );

      expect(recap, isNotNull);
      expect(recap!.topProject, 'Beta');
    });

    test('from ignores empty, whitespace-only, and non-positive projects', () {
      final recap = WeeklyRecap.from(
        focusSeconds: 300,
        dailyMinutes: const [5.0],
        projects: const [
          (name: '', seconds: 500),
          (name: '   ', seconds: 400),
          (name: 'Zero', seconds: 0),
          (name: 'Negative', seconds: -10),
        ],
      );

      expect(recap, isNotNull);
      expect(recap!.topProject, isNull);
    });
  });
}
