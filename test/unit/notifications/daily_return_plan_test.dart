import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/app/routing/routes.dart';
import 'package:future_os/features/languages/domain/daily_return.dart';
import 'package:future_os/features/notifications/domain/notification_ids.dart';
import 'package:future_os/features/notifications/domain/notification_plan.dart';
import 'package:future_os/features/settings/data/settings_repository.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart' show Locale;

/// The come-back reminder inside the real planner: one notification, no
/// repeat, and studying removes it because the decision itself moves.
void main() {
  final now = DateTime(2026, 12, 21, 10);
  final en = lookupAppLocalizations(const Locale('en'));
  final today = civilOrdinal(now);

  List<PlannedNotification> plan(ReminderDecision? decision, {AppSettings settings = const AppSettings()}) =>
      NotificationPlanner.plan(
        inputs: ReminderInputs(dailyReturn: decision),
        settings: settings,
        now: now,
        l10n: en,
        formatTime: (t) => '${t.hour}:${t.minute}',
      );

  test('one reminder, its own id, no repeat, home as the route', () {
    final state = ReturnState(reminderMinute: 19 * 60);
    final out = plan(state.reminder(today, 600, 12));
    expect(out, hasLength(1));
    expect(out.single.id, NotificationIds.dailyReturn);
    expect(out.single.repeat, NotificationRepeat.none);
    expect(out.single.at, DateTime(2026, 12, 21, 19));
    expect(out.single.title, en.reminderReviewsTitle);
    expect(out.single.body, en.reminderReviewsBody(12));
    expect(out.single.payload, Routes.home);
  });

  test('studying moves it to tomorrow as a lesson, never a second one today', () {
    final state = ReturnState(reminderMinute: 19 * 60);
    state.record('s1', today, items: 5, minutes: 10);
    final out = plan(state.reminder(today, 600, 12));
    expect(out, hasLength(1));
    expect(out.single.at, DateTime(2026, 12, 22, 19));
    expect(out.single.title, en.reminderLessonTitle);
  });

  test('off by default, silent on rest, and a passed moment does not nag', () {
    expect(plan(ReturnState().reminder(today, 600, 12)), isEmpty);
    final rest = ReturnState(reminderMinute: 19 * 60)..declareRest(today);
    expect(plan(rest.reminder(today, 600, 12)).single.at.day, 22);
    final late = ReturnState(reminderMinute: 9 * 60);
    expect(plan(late.reminder(today, 600, 12)).single.at, DateTime(2026, 12, 22, 9));
    expect(
      plan(ReturnState(reminderMinute: 19 * 60).reminder(today, 600, 12),
          settings: const AppSettings(notificationsEnabled: false)),
      isEmpty,
    );
  });
}
