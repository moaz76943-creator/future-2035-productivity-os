import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/app/localization/app_locales.dart';
import 'package:future_os/features/languages/domain/daily_return.dart';
import 'package:future_os/features/languages/presentation/today_return_card.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The card in both directions, with the real English and Arabic strings.
void main() {
  Widget host(Locale locale, ReturnState state, {int due = 12, int newItems = 8}) {
    final l10n = lookupAppLocalizations(locale);
    final today = civilOrdinal(DateTime(2026, 12, 21));
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocales.delegates,
      supportedLocales: AppLocales.locales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: TodayReturnCard(
            steps: state.plan(today, dueReviews: due, newItems: newItems, lessonSeconds: 900),
            streak: state.streak(today),
            goal: state.goal(today),
            strings: TodayStrings(
              title: l10n.todayTitle,
              reviewsDue: l10n.todayReviewsDue,
              reviewsDeferred: l10n.todayReviewsDeferred,
              lesson: l10n.todayLesson,
              drillOptional: l10n.todayDrillOptional,
              goalProgress: l10n.todayGoalProgress,
              goalDone: l10n.todayGoalDone,
              streakDays: l10n.todayStreakDays,
              restToday: l10n.todayRest,
              markRest: l10n.todayMarkRest,
              comebackNote: l10n.todayComeback,
              sectionName: (_) => l10n.secGrammar,
            ),
            onStep: (_) {},
            onMarkRest: () {},
          ),
        ),
      ),
    );
  }

  ReturnState studied() {
    final s = ReturnState();
    for (var i = 3; i >= 1; i--) {
      s.record('d$i', civilOrdinal(DateTime(2026, 12, 21 - i)), items: 5, minutes: 10);
    }
    return s;
  }

  for (final locale in [const Locale('en'), const Locale('ar')]) {
    testWidgets('today card, ${locale.languageCode}: reviews first, no flame, rest offered', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final l10n = lookupAppLocalizations(locale);
      await tester.pumpWidget(host(locale, studied()));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text(l10n.todayTitle), findsOneWidget);
      expect(find.text(l10n.todayReviewsDue(12)), findsOneWidget);
      expect(find.text(l10n.todayLesson(8, 15)), findsOneWidget);
      expect(find.text(l10n.todayStreakDays(3)), findsOneWidget);
      expect(find.text(l10n.todayMarkRest), findsOneWidget);
      // The one prominent action is the reviews step.
      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.byIcon(Icons.local_fire_department), findsNothing);
      expect(find.byIcon(Icons.local_fire_department_rounded), findsNothing);
    });
  }

  testWidgets('a rest day reads as rest, and an off goal shows no failure', (tester) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final s = studied()
      ..goalMinutes = 0
      ..declareRest(civilOrdinal(DateTime(2026, 12, 21)));
    await tester.pumpWidget(host(const Locale('en'), s));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text(l10n.todayRest), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('a comeback caps the pile and says the rest will wait', (tester) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final s = ReturnState()
      ..record('old', civilOrdinal(DateTime(2026, 11, 30)), items: 5, minutes: 10);
    await tester.pumpWidget(host(const Locale('en'), s, due: 200));
    await tester.pump();
    expect(find.text(l10n.todayReviewsDue(25)), findsOneWidget);
    expect(find.textContaining(l10n.todayReviewsDeferred(175)), findsOneWidget);
    expect(find.textContaining(l10n.todayComeback), findsOneWidget);
  });
}
