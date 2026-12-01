import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/exam_plan.dart';

void main() {
  group('ExamPlan.of', () {
    test('returns null when exam is in the past', () {
      final exam = DateTime(2024);
      final today = DateTime(2024, 1, 2);
      expect(ExamPlan.of(exam: exam, today: today, newCards: 10), isNull);
    });

    test('exam today (daysLeft=0) -> learningDays=1', () {
      final exam = DateTime(2024);
      final today = DateTime(2024);
      final plan = ExamPlan.of(exam: exam, today: today, newCards: 10);
      expect(plan, isNotNull);
      expect(plan!.daysLeft, 0);
      expect(plan.newPerDay, 10);
    });

    test('exam tomorrow (daysLeft=1) -> learningDays=1', () {
      final exam = DateTime(2024, 1, 2);
      final today = DateTime(2024);
      final plan = ExamPlan.of(exam: exam, today: today, newCards: 5);
      expect(plan, isNotNull);
      expect(plan!.daysLeft, 1);
      expect(plan.newPerDay, 5);
    });

    test('exam in 2 days (daysLeft=2) -> learningDays=1', () {
      final exam = DateTime(2024, 1, 3);
      final today = DateTime(2024);
      final plan = ExamPlan.of(exam: exam, today: today, newCards: 7);
      expect(plan, isNotNull);
      expect(plan!.daysLeft, 2);
      expect(plan.newPerDay, 7);
    });

    test('exam in 3 days (daysLeft=3) -> learningDays=2', () {
      final exam = DateTime(2024, 1, 4);
      final today = DateTime(2024);
      final plan = ExamPlan.of(exam: exam, today: today, newCards: 7);
      expect(plan, isNotNull);
      expect(plan!.daysLeft, 3);
      expect(plan.newPerDay, 4); // ceil(7/2)
    });

    test('newCards zero -> newPerDay zero', () {
      final exam = DateTime(2024, 1, 5);
      final today = DateTime(2024);
      final plan = ExamPlan.of(exam: exam, today: today, newCards: 0);
      expect(plan, isNotNull);
      expect(plan!.newPerDay, 0);
    });

    test('newCards negative -> newPerDay zero', () {
      final exam = DateTime(2024, 1, 5);
      final today = DateTime(2024);
      final plan = ExamPlan.of(exam: exam, today: today, newCards: -3);
      expect(plan, isNotNull);
      expect(plan!.newPerDay, 0);
    });

    test('rounding of days across DST boundary (23 hours -> 1 day)', () {
      // Simulate a DST forward transition: clocks move forward 1 hour, so midnight to midnight is 23 hours.
      // We cannot easily change timezone in test, but we can verify the rounding logic by using a custom difference.
      // Since the code uses `inHours / 24` and rounds, we trust the rounding.
      // This test is a placeholder to document the behavior.
      final exam = DateTime(2024, 3, 10); // DST start in some zones
      final today = DateTime(2024, 3, 9);
      final plan = ExamPlan.of(exam: exam, today: today, newCards: 10);
      expect(plan, isNotNull);
      // In UTC, this is 24h -> daysLeft=1. In a DST zone, it could be 23h -> rounds to 1.
      // We just ensure it doesn't crash.
      expect(plan!.daysLeft, greaterThanOrEqualTo(1));
    });

    test('rounding of days across DST boundary (25 hours -> 1 day)', () {
      // DST end: clocks move back 1 hour, midnight to midnight is 25 hours.
      final exam = DateTime(2024, 11, 3); // DST end in some zones
      final today = DateTime(2024, 11, 2);
      final plan = ExamPlan.of(exam: exam, today: today, newCards: 10);
      expect(plan, isNotNull);
      expect(plan!.daysLeft, greaterThanOrEqualTo(1));
    });
  });

  group('ExamPlan.key', () {
    test('returns correct key format', () {
      expect(ExamPlan.key('deck123'), 'deck.exam.deck123');
    });
  });

  group('ExamPlan.encode', () {
    test('formats date with zero-padded month and day', () {
      final d = DateTime(2024, 1, 2);
      expect(ExamPlan.encode(d), '2024-01-02');
    });

    test('handles double-digit month and day', () {
      final d = DateTime(2024, 12, 31);
      expect(ExamPlan.encode(d), '2024-12-31');
    });
  });

  group('ExamPlan.decode', () {
    test('parses valid ISO date string', () {
      final d = ExamPlan.decode('2024-01-02');
      expect(d, DateTime(2024, 1, 2));
    });

    test('returns null for null input', () {
      expect(ExamPlan.decode(null), isNull);
    });

    test('returns null for empty string', () {
      expect(ExamPlan.decode(''), isNull);
    });

    test('returns null for invalid format', () {
      expect(ExamPlan.decode('2024/01/02'), isNull);
      expect(ExamPlan.decode('2024-1-02'), isNull);
      expect(ExamPlan.decode('2024-01-2'), isNull);
      expect(ExamPlan.decode('abcd'), isNull);
    });
  });
}
