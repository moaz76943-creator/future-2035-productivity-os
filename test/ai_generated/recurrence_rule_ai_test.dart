import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/recurrence/recurrence_rule.dart';

void main() {
  group('RecurrenceRule.parse & tryParse', () {
    test('parses valid daily, weekly, monthly, yearly rules', () {
      expect(RecurrenceRule.parse('FREQ=DAILY'), const RecurrenceRule(frequency: Frequency.daily));
      expect(
        RecurrenceRule.parse('freq=weekly;interval=2;byday=fr,mo;count=5'),
        const RecurrenceRule(frequency: Frequency.weekly, interval: 2, weekdays: {1, 5}, count: 5),
      );
      expect(
        RecurrenceRule.parse('FREQ=MONTHLY;UNTIL=20251231'),
        RecurrenceRule(frequency: Frequency.monthly, until: DateTime(2025, 12, 31)),
      );
      expect(
        RecurrenceRule.parse('FREQ=YEARLY;INTERVAL=3;'),
        const RecurrenceRule(frequency: Frequency.yearly, interval: 3),
      );
    });

    test('ignores BYDAY when frequency is not weekly', () {
      final rule = RecurrenceRule.parse('FREQ=DAILY;BYDAY=MO,WE');
      expect(rule.weekdays, isEmpty);
    });

    test('throws FormatException on invalid inputs', () {
      expect(() => RecurrenceRule.parse(''), throwsFormatException);
      expect(() => RecurrenceRule.parse('INVALID'), throwsFormatException);
      expect(() => RecurrenceRule.parse('FREQ=HOURLY'), throwsFormatException);
      expect(() => RecurrenceRule.parse('FREQ=DAILY;INTERVAL=0'), throwsFormatException);
      expect(() => RecurrenceRule.parse('FREQ=DAILY;INTERVAL=1000'), throwsFormatException);
      expect(() => RecurrenceRule.parse('FREQ=WEEKLY;BYDAY=XX'), throwsFormatException);
      expect(() => RecurrenceRule.parse('FREQ=DAILY;COUNT=0'), throwsFormatException);
      expect(() => RecurrenceRule.parse('FREQ=DAILY;UNTIL=2025-01-01'), throwsFormatException);
    });

    test('tryParse returns null on null, empty, or invalid', () {
      expect(RecurrenceRule.tryParse(null), isNull);
      expect(RecurrenceRule.tryParse('   '), isNull);
      expect(RecurrenceRule.tryParse('FREQ=BAD'), isNull);
      expect(
        RecurrenceRule.tryParse('FREQ=DAILY;COUNT=3'),
        const RecurrenceRule(frequency: Frequency.daily, count: 3),
      );
    });
  });

  group('RecurrenceRule toString, equality, hashCode', () {
    test('toString formats canonical RRULE', () {
      final rule = RecurrenceRule(
        frequency: Frequency.weekly,
        interval: 2,
        weekdays: const {5, 1},
        count: 4,
        until: DateTime(2025, 3, 5),
      );
      expect(rule.toString(), 'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,FR;COUNT=4;UNTIL=20250305');
      expect(const RecurrenceRule(frequency: Frequency.daily).toString(), 'FREQ=DAILY');
    });

    test('equality and hashCode compare all fields', () {
      final a = RecurrenceRule.parse('FREQ=WEEKLY;BYDAY=MO,FR;COUNT=3');
      final b = RecurrenceRule.parse('FREQ=WEEKLY;BYDAY=FR,MO;COUNT=3');
      final c = RecurrenceRule.parse('FREQ=WEEKLY;BYDAY=MO;COUNT=3');
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });

  group('RecurrenceRule.occurrences', () {
    test('daily with interval and count', () {
      const rule = RecurrenceRule(frequency: Frequency.daily, interval: 2, count: 3);
      final start = DateTime(2025, 1, 10, 9, 30);
      expect(rule.occurrences(start).toList(), [
        DateTime(2025, 1, 10, 9, 30),
        DateTime(2025, 1, 12, 9, 30),
        DateTime(2025, 1, 14, 9, 30),
      ]);
    });

    test('weekly with multiple weekdays skips days before start', () {
      // 2025-01-08 is Wednesday (weekday 3)
      const rule = RecurrenceRule(frequency: Frequency.weekly, weekdays: {1, 3, 5}, count: 4);
      final start = DateTime(2025, 1, 8, 14);
      expect(rule.occurrences(start).toList(), [
        DateTime(2025, 1, 8, 14), // Wed
        DateTime(2025, 1, 10, 14), // Fri
        DateTime(2025, 1, 13, 14), // Mon
        DateTime(2025, 1, 15, 14), // Wed
      ]);
    });

    test('weekly without BYDAY defaults to start weekday', () {
      const rule = RecurrenceRule(frequency: Frequency.weekly, interval: 2, count: 2);
      final start = DateTime(2025, 1, 8, 8);
      expect(rule.occurrences(start).toList(), [DateTime(2025, 1, 8, 8), DateTime(2025, 1, 22, 8)]);
    });

    test('monthly clamps 31st to shorter months and leap February', () {
      const rule = RecurrenceRule(frequency: Frequency.monthly, count: 4);
      final start = DateTime(2024, 1, 31, 10);
      expect(rule.occurrences(start).toList(), [
        DateTime(2024, 1, 31, 10),
        DateTime(2024, 2, 29, 10),
        DateTime(2024, 3, 31, 10),
        DateTime(2024, 4, 30, 10),
      ]);
    });

    test('yearly clamps Feb 29 on non-leap years', () {
      const rule = RecurrenceRule(frequency: Frequency.yearly, count: 3);
      final start = DateTime(2024, 2, 29, 12);
      expect(rule.occurrences(start).toList(), [
        DateTime(2024, 2, 29, 12),
        DateTime(2025, 2, 28, 12),
        DateTime(2026, 2, 28, 12),
      ]);
    });

    test('until is inclusive of the entire until date', () {
      final rule = RecurrenceRule(frequency: Frequency.daily, until: DateTime(2025, 1, 3));
      final start = DateTime(2025, 1, 1, 23, 59);
      expect(rule.occurrences(start).toList(), [
        DateTime(2025, 1, 1, 23, 59),
        DateTime(2025, 1, 2, 23, 59),
        DateTime(2025, 1, 3, 23, 59),
      ]);
    });
  });

  group('nextAfter & between', () {
    test('nextAfter returns first occurrence strictly after given time or null', () {
      const rule = RecurrenceRule(frequency: Frequency.daily, count: 2);
      final start = DateTime(2025, 5, 1, 9);
      expect(rule.nextAfter(start, start), DateTime(2025, 5, 2, 9));
      expect(rule.nextAfter(start, DateTime(2025, 5, 2, 9)), isNull);
    });

    test('between respects half-open [from, to), duration overlap, and limit', () {
      const rule = RecurrenceRule(frequency: Frequency.daily);
      final start = DateTime(2025, 5, 1, 9);
      // 2025-05-01 09:00 + 2h = 11:00 > 10:00 (overlaps [from, to))
      final hits = rule.between(
        start,
        DateTime(2025, 5, 1, 10),
        DateTime(2025, 5, 4, 9),
        duration: const Duration(hours: 2),
      );
      expect(hits, [DateTime(2025, 5, 1, 9), DateTime(2025, 5, 2, 9), DateTime(2025, 5, 3, 9)]);

      final limited = rule.between(start, DateTime(2025, 5), DateTime(2025, 5, 10), limit: 2);
      expect(limited.length, 2);
    });
  });
}
