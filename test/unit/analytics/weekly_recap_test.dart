import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/analytics/domain/weekly_recap.dart';

void main() {
  test('no recap for an empty week or under a minute', () {
    expect(WeeklyRecap.from(focusSeconds: 0, dailyMinutes: [0, 0], projects: []), isNull);
    expect(WeeklyRecap.from(focusSeconds: 59, dailyMinutes: [0.9], projects: []), isNull);
  });

  test('counts whole minutes, active days and the top named project', () {
    final r = WeeklyRecap.from(
      focusSeconds: 7500,
      dailyMinutes: [0, 60, 0, 65, 0, 0, 0],
      projects: [
        (name: '', seconds: 5000),
        (name: 'Physics', seconds: 1500),
        (name: ' Maths ', seconds: 3000),
      ],
    )!;
    expect(r.focusMinutes, 125);
    expect(r.activeDays, 2);
    expect(r.topProject, 'Maths');
  });

  test('top project is null when no project has a name', () {
    final r = WeeklyRecap.from(
      focusSeconds: 600,
      dailyMinutes: [10],
      projects: [(name: '', seconds: 600)],
    )!;
    expect(r.topProject, isNull);
    expect(r.activeDays, 1);
  });
}
