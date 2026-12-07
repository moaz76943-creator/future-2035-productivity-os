import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/dashboard/application/dashboard_providers.dart';
import 'package:future_os/features/dashboard/presentation/dashboard_screen.dart';
import 'package:future_os/features/spaces/presentation/spaces_screen.dart';
import 'package:future_os/features/tasks/data/tasks_repository.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

void main() {
  for (final tag in allLocaleTags) {
    testWidgets('dashboard renders real data without overflow ($tag)', (tester) async {
      final env = TestEnv();
      await tester.runAsync(() async {
        final t = TasksRepository(env.db, env.clock);
        await t.create(TaskDraft(title: 'Ship build', dueAt: DateTime(2026, 11, 16)));
        await t.create(TaskDraft(title: 'Late', dueAt: DateTime(2026, 11, 12)));
      });
      await pumpScreen(tester, const DashboardScreen(), localeTag: tag, env: env);
      await settle(tester);
      final l10n = AppLocalizations.of(tester.element(find.byType(DashboardScreen)));
      expect(find.text(l10n.greetingMorning), findsOneWidget); // fixed clock 10:00
      // The quick focus banner sits above the task list, so scroll to it.
      await tester.scrollUntilVisible(find.text('Ship build'), 300);
      expect(find.text('Ship build'), findsOneWidget);
      await tester.scrollUntilVisible(find.text(l10n.insightOverdue(1)), 300);
      expect(find.text(l10n.insightOverdue(1)), findsOneWidget);
      expect(tester.takeException(), isNull);
      await env.dispose();
    });
  }

  testWidgets('home shows the backup and invite cards under the suggestion', (tester) async {
    final env = TestEnv();
    await pumpScreen(tester, const DashboardScreen(), env: env);
    await settle(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('homeInvite')), 300);
    expect(find.byKey(const Key('homeInvite')), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('homeBackup')), -300);
    // Amber (no backup file yet) until one is saved.
    expect(find.byIcon(Icons.shield_outlined), findsWidgets);
    await tester.ensureVisible(find.byKey(const Key('homeBackup')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('homeBackup')));
    await settle(tester);
    expect(find.byKey(const Key('backupCenterNow')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await env.dispose();
  });

  testWidgets('customize sheet hides a section and persists it', (tester) async {
    final env = TestEnv();
    await pumpScreen(tester, const DashboardScreen(), env: env);
    await settle(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(DashboardScreen)));
    // Header art, quick actions and banners sit above the focus card: scroll to it first.
    await tester.scrollUntilVisible(find.text(l10n.dashFocusToday), 300);
    expect(find.text(l10n.dashFocusToday), findsOneWidget);
    // Back up to the header (the customize button lives there, lazily built).
    // The header art exposes it as a labelled button (no tooltip).
    final customize = find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.label == l10n.actionCustomize,
    );
    bool offScreen() => customize.evaluate().isEmpty || tester.getCenter(customize).dy < 24;
    for (var i = 0; i < 40 && offScreen(); i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
      await tester.pump();
    }
    await settle(tester);
    await tester.tap(customize);
    await settle(tester);
    await tester.tap(find.widgetWithText(SwitchListTile, l10n.dashSectionFocus));
    await settle(tester);
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);
    expect(find.text(l10n.dashFocusToday), findsNothing);
    await env.dispose();
  });

  testWidgets('spaces hub renders in Arabic RTL', (tester) async {
    final env = TestEnv();
    await pumpScreen(tester, const SpacesScreen(), localeTag: 'ar', env: env);
    await settle(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(SpacesScreen)));
    expect(find.text(l10n.moduleProjects), findsOneWidget);
    expect(find.text(l10n.moduleTrash), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(SpacesScreen))), TextDirection.rtl);
    await env.dispose();
  });

  group('pickInsight', () {
    final evening = DateTime(2026, 11, 16, 19);
    test('overdue wins', () {
      expect(
        pickInsight(
          overdue: 2,
          habits: const [],
          cardsDue: 5,
          focusSeconds: 0,
          focusTargetMinutes: 60,
          now: evening,
        ),
        isA<InsightOverdue>(),
      );
    });
    test('cards due before focus gap', () {
      expect(
        pickInsight(
          overdue: 0,
          habits: const [],
          cardsDue: 1,
          focusSeconds: 0,
          focusTargetMinutes: 60,
          now: evening,
        ),
        isA<InsightCardsDue>(),
      );
    });
    test('focus gap minutes are measured', () {
      final i = pickInsight(
        overdue: 0,
        habits: const [],
        cardsDue: 0,
        focusSeconds: 1800,
        focusTargetMinutes: 60,
        now: evening,
      );
      expect((i as InsightFocusGap).minutes, 30);
    });
    test('all clear when target met', () {
      expect(
        pickInsight(
          overdue: 0,
          habits: const [],
          cardsDue: 0,
          focusSeconds: 3600,
          focusTargetMinutes: 60,
          now: evening,
        ),
        isA<InsightAllClear>(),
      );
    });
  });
}
