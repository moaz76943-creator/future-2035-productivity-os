// CI tests for daily_return.dart, mirroring the Python model cases that ran
// 38/38 on the authoring machine (no Dart there).
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/daily_return.dart';

int d(int y, int m, int day) => civilOrdinal(DateTime(y, m, day));
final base = d(2026, 12, 21);

ReturnState studied(List<int> offsets,
    {int? from, int goal = 15, int? reminder, int? restWeekday}) {
  final s = ReturnState(
      goalMinutes: goal, reminderMinute: reminder, restWeekday: restWeekday);
  final sorted = [...offsets]..sort();
  for (var i = 0; i < sorted.length; i++) {
    s.record('e$i-${sorted[i]}', (from ?? base) + sorted[i],
        items: 5, minutes: 10, reviews: 3);
  }
  return s;
}

void main() {
  test('midnight exactly belongs to the new day', () {
    final s = ReturnState();
    s.record('a', civilOrdinal(DateTime(2026, 12, 21, 23, 59, 59)),
        items: 1, minutes: 5);
    s.record('b', civilOrdinal(DateTime(2026, 12, 22, 0, 0, 0)),
        items: 1, minutes: 5);
    expect(s.streak(d(2026, 12, 22)).current, 2);
  });

  test('travel west repeats a date without double earning', () {
    final s = studied([0, 1]);
    expect(s.observe(base), base + 1);
    s.record('la', base, items: 2, minutes: 5);
    expect(s.days.keys.toSet(), {base, base + 1});
    expect(s.streak(base + 1).current, 2);
  });

  test('clock badly wrong then fixed keeps but hides future records', () {
    final s = ReturnState();
    s.record('future', base + 30, items: 5, minutes: 10);
    expect(s.observe(base), base);
    s.record('real', base, items: 5, minutes: 10);
    expect(s.streak(base).current, 1);
    expect(s.streak(base).total, 1);
    expect(s.days.containsKey(base + 30), isTrue);
  });

  test('leap day, non-leap February, year end', () {
    expect(studied([0, 1, 2], from: d(2028, 2, 28)).streak(d(2028, 3, 1)).current, 3);
    expect(studied([0, 1], from: d(2027, 2, 28)).streak(d(2027, 3, 1)).current, 2);
    expect(studied([0, 1, 2], from: d(2026, 12, 31)).streak(d(2027, 1, 2)).current, 3);
  });

  test('rest pauses without growing; misses forgive one per seven', () {
    final s = studied([-3, -2]);
    s.declareRest(base - 1);
    s.record('t', base, items: 1, minutes: 5);
    expect(s.streak(base).current, 3);
    final t = studied([for (var o = -13; o <= 0; o++) if (o != -3 && o != -10) o]);
    expect(t.streak(base).current, 12);
  });

  test('broken run keeps total and best', () {
    final s = studied([-9, -8, -7, -6, -5, -4, -3, 0]);
    final st = s.streak(base);
    expect(st.current, 1);
    expect(st.total, 8);
    expect(st.best, greaterThanOrEqualTo(7));
  });

  test('goal zero is off; partial and done', () {
    expect(studied([0], goal: 0).goal(base).status, 'off');
    final s = ReturnState(goalMinutes: 15);
    expect(s.goal(base).status, 'not_started');
    s.record('a', base, items: 2, minutes: 6);
    expect(s.goal(base).status, 'partial');
    s.record('b', base, items: 2, minutes: 30);
    expect(s.goal(base).status, 'done');
    expect(s.goal(base).ratio, 1.0);
  });

  test('empty due queue drops the step; comeback caps; deterministic', () {
    final s = studied([-1]);
    expect(
        s.plan(base, dueReviews: 0, newItems: 10, lessonSeconds: 600)
            .map((x) => x.kind),
        ['lesson', 'drill']);
    final away = studied([-21]);
    final p = away.plan(base, dueReviews: 200, newItems: 5, lessonSeconds: 300);
    expect(p.first.count, 25);
    expect(p.first.deferred, 175);
    String sig(List<TodayStep> x) =>
        x.map((e) => '${e.kind}/${e.count}/${e.section}').join('|');
    expect(sig(s.plan(base, dueReviews: 12, newItems: 10, lessonSeconds: 600)),
        sig(s.plan(base, dueReviews: 12, newItems: 10, lessonSeconds: 600)));
  });

  test('reminder: opt-in, one, cancelled by studying, no catch-up', () {
    expect(ReturnState().reminder(base, 600, 20), isNull);
    final s = ReturnState(reminderMinute: 1080);
    expect(s.reminder(base, 600, 12)!.date, base);
    expect(s.reminder(base, 600, 12)!.due, 12);
    expect(s.reminder(base, 1200, 12)!.date, base + 1);
    expect(studied([0], reminder: 1080).reminder(base, 600, 12)!.date, base + 1);
  });

  test('idempotent recording; empty events earn nothing', () {
    final s = ReturnState();
    expect(s.record('s1', base, items: 10, minutes: 12), isTrue);
    expect(s.record('s1', base, items: 10, minutes: 12), isFalse);
    expect(s.days[base]!.minutes, 12);
    expect(s.record('empty', base), isFalse);
    expect(s.record('empty', base, items: 1, minutes: 3), isTrue);
  });

  test('kill mid-save recovers the older slot', () {
    final s = studied([0]);
    final old = encodeSlot(s, 1);
    s.record('more', base, items: 5, minutes: 10);
    final fresh = encodeSlot(s, 2);
    final truncated = fresh.substring(0, fresh.length ~/ 2);
    final (state, seq) = decodeSlots(old, truncated);
    expect(seq, 1);
    expect(state!.days[base]!.items, 5);
    expect(decodeSlots('garbage', null).$1, isNull);
    expect(decodeSlots(old, fresh).$2, 2);
  });

  test('crc32 matches the standard check value', () {
    expect(crc32('123456789'), 0xCBF43926);
  });
}
