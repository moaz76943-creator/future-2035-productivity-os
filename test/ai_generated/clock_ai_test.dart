import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/time/clock.dart';

void main() {
  group('FixedClock', () {
    test('returns fixed time and converts to UTC', () {
      final initial = DateTime(2025, 3, 15, 10, 30, 45);
      final clock = FixedClock(initial);

      expect(clock.now(), initial);
      expect(clock.nowUtc(), initial.toUtc());
      expect(clock.nowUtc().isUtc, isTrue);
    });

    test('advance updates current time by positive, zero, and negative durations', () {
      final initial = DateTime(2025, 3, 15, 10);
      final clock = FixedClock(initial);

      clock.advance(const Duration(hours: 2, minutes: 15));
      expect(clock.now(), DateTime(2025, 3, 15, 12, 15));

      clock.advance(Duration.zero);
      expect(clock.now(), DateTime(2025, 3, 15, 12, 15));

      clock.advance(const Duration(minutes: -15));
      expect(clock.now(), DateTime(2025, 3, 15, 12));
    });
  });

  group('SystemClock', () {
    test('can be constructed as const and returns DateTime values', () {
      const clock = SystemClock();
      final now = clock.now();
      final nowUtc = clock.nowUtc();

      expect(now, isA<DateTime>());
      expect(nowUtc.isUtc, isTrue);
    });
  });

  group('Days', () {
    test('startOfDay strips time components', () {
      final dt = DateTime(2025, 6, 10, 23, 59, 59, 999);
      expect(Days.startOfDay(dt), DateTime(2025, 6, 10));
    });

    test('addDays handles positive, zero, negative, and month/year boundaries', () {
      final day = DateTime(2025, 1, 30);
      expect(Days.addDays(day, 0), DateTime(2025, 1, 30));
      expect(Days.addDays(day, 2), DateTime(2025, 2));
      expect(Days.addDays(day, -30), DateTime(2024, 12, 31));
    });

    test('key and fromKey round-trip calendar dates', () {
      final dt = DateTime(2025, 11, 5, 14, 22);
      final k = Days.key(dt);
      expect(k, 20251105);
      expect(Days.fromKey(k), DateTime(2025, 11, 5));
    });

    test('sameDay compares calendar dates ignoring time', () {
      final morning = DateTime(2025, 4);
      final night = DateTime(2025, 4, 1, 23, 59, 59);
      final nextDay = DateTime(2025, 4, 2);

      expect(Days.sameDay(morning, night), isTrue);
      expect(Days.sameDay(morning, nextDay), isFalse);
    });

    test('startOfWeek returns Monday for any day of the week', () {
      // 2025-03-10 is Monday, 2025-03-12 is Wednesday, 2025-03-16 is Sunday
      final monday = DateTime(2025, 3, 10, 9);
      final wednesday = DateTime(2025, 3, 12, 15, 30);
      final sunday = DateTime(2025, 3, 16, 23, 59);

      expect(Days.startOfWeek(monday), DateTime(2025, 3, 10));
      expect(Days.startOfWeek(wednesday), DateTime(2025, 3, 10));
      expect(Days.startOfWeek(sunday), DateTime(2025, 3, 10));
    });

    test('startOfMonth returns first day of the month at midnight', () {
      final dt = DateTime(2025, 8, 25, 18, 45);
      expect(Days.startOfMonth(dt), DateTime(2025, 8));
    });

    test('daysInMonth handles 30/31-day months and leap years', () {
      expect(Days.daysInMonth(2025, 1), 31);
      expect(Days.daysInMonth(2025, 4), 30);
      expect(Days.daysInMonth(2025, 2), 28);
      expect(Days.daysInMonth(2024, 2), 29);
      expect(Days.daysInMonth(2000, 2), 29);
      expect(Days.daysInMonth(1900, 2), 28);
    });
  });
}
