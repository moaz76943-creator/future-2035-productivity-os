import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/features/analytics/presentation/analytics_screen.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

/// The six local counters seeded the way the service test seeds them:
/// 2 of 3 sessions finished, 1 of 4 card reviews "again", German verbs
/// slipping 2 of 3, one item opened and left, treatment 1 failed of 2
/// finished with 1 still open.
Future<TestEnv> seededCounters() async {
  final env = TestEnv(DateTime(2026, 11, 16, 10));
  final now = DateTime(2026, 11, 16, 9).toUtc();
  Future<void> session(String id, String outcome) => env.db
      .into(env.db.focusSessions)
      .insert(
        FocusSessionsCompanion.insert(
          id: id,
          mode: 'pomodoro',
          phase: const Value('work'),
          activeSeconds: 600,
          startedAt: now,
          endedAt: now.add(const Duration(minutes: 10)),
          outcome: outcome,
        ),
      );
  await session('a', 'completed');
  await session('b', 'completed');
  await session('c', 'interrupted');

  final repo = FlashcardsRepository(env.db, env.clock);
  final deck = await repo.createDeck('D', color: 0xFF6C4CFF);
  final card = await repo.addCard(deck, 'a', 'b');
  await env.db.batch((b) {
    b.insertAll(env.db.cardReviews, [
      for (final (i, rating) in [1, 3, 4, 2].indexed)
        CardReviewsCompanion.insert(
          id: 'r$i',
          cardId: card,
          reviewedAt: now,
          rating: rating,
          stateBefore: 'review',
          intervalBefore: 1,
          intervalAfter: 2,
          easeBefore: 2500,
          easeAfter: 2500,
        ),
    ]);
  });

  Future<void> log(String id, String section, int rating) => env.db
      .into(env.db.contentReviewLogs)
      .insert(
        ContentReviewLogsCompanion.insert(
          id: id,
          language: 'de',
          section: section,
          itemId: id,
          reviewedAt: now,
          rating: rating,
          stateBefore: 'review',
          intervalBefore: 1,
          intervalAfter: 2,
        ),
      );
  await log('1', 'verbs', 1);
  await log('2', 'verbs', 1);
  await log('3', 'verbs', 3);
  await log('4', 'words', 3);

  await env.db
      .into(env.db.learningProgress)
      .insert(
        LearningProgressCompanion.insert(
          language: 'de',
          section: 'stories',
          itemId: 's1',
          state: const Value('opened'),
          updatedAt: now,
        ),
      );

  Future<void> treatment(String id, String result, bool finished) => env.db
      .into(env.db.contentTreatmentLogs)
      .insert(
        ContentTreatmentLogsCompanion.insert(
          id: id,
          sessionId: 'sit',
          language: 'de',
          section: 'words',
          itemId: id,
          result: Value(result),
          lapsesBefore: const Value(8),
          startedAt: now,
          finishedAt: finished ? Value(now) : const Value.absent(),
        ),
      );
  await treatment('t1', 'failed', true);
  await treatment('t2', 'succeeded', true);
  await treatment('t3', 'started', false);
  return env;
}

void main() {
  testWidgets('the six local counters show with their counts (en)', (tester) async {
    final env = await seededCounters();
    await pumpScreen(tester, const AnalyticsScreen(), env: env);
    await settle(tester);

    await tester.scrollUntilVisible(find.text('Learning counters'), 300);
    await settle(tester);
    expect(
      find.text('Counted on this device only. Nothing is sent anywhere.'),
      findsOneWidget,
    );
    // Session completion 2 of 3, and the same 67% on the stuck row.
    expect(find.text('Sessions finished'), findsOneWidget);
    expect(find.text('67%'), findsWidgets);
    expect(find.text('2 completed · 1 stopped early'), findsOneWidget);
    // Again reviews 1 of 4.
    expect(find.text('“Again” answers'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    expect(find.text('1 of 4 reviews'), findsOneWidget);
    // Opened and left, treatment failure 1 of 2 with 1 still open.
    expect(find.text('Opened, not finished'), findsOneWidget);
    expect(find.text('Still slipping after practice'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('1 of 2 finished · 1 not finished'), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const Key('stuckSection-de-verbs')), 300);
    await settle(tester);
    expect(find.text('Where answers slip most'), findsOneWidget);
    expect(find.text('Deutsch · Verbs'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Deutsch · Verbs: 67%, 2 of 3 answers were “Again”'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await env.dispose();
  });

  testWidgets('zero sessions is an honest empty state, never 0%', (tester) async {
    final env = TestEnv();
    await pumpScreen(tester, const AnalyticsScreen(), env: env);
    await settle(tester);

    await tester.scrollUntilVisible(find.text('Learning counters'), 300);
    await settle(tester);
    expect(
      find.textContaining('Nothing counted in this range yet'),
      findsOneWidget,
    );
    expect(find.text('Not enough data yet'), findsWidgets);
    expect(find.text('0%'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('No graded answers in this range yet.'),
      300,
    );
    await settle(tester);
    expect(find.text('Where answers slip most'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await env.dispose();
  });

  testWidgets('counters render in Arabic RTL with western digits', (tester) async {
    final env = await seededCounters();
    await pumpScreen(tester, const AnalyticsScreen(), env: env, localeTag: 'ar');
    await settle(tester);
    expect(
      Directionality.of(tester.element(find.byType(AnalyticsScreen))),
      TextDirection.rtl,
    );

    await tester.scrollUntilVisible(find.text('عدّادات التعلم'), 300);
    await settle(tester);
    expect(find.text('جلسات مكتملة'), findsOneWidget);
    expect(find.textContaining('67'), findsWidgets);

    await tester.scrollUntilVisible(find.byKey(const Key('stuckSection-de-verbs')), 300);
    await settle(tester);
    expect(find.textContaining('Deutsch'), findsWidgets);
    expect(tester.takeException(), isNull);
    await env.dispose();
  });
}
