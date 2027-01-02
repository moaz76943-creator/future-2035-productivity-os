import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/features/analytics/data/analytics_service.dart';
import 'package:future_os/features/tasks/data/tasks_repository.dart';

import '../../helpers.dart';

void main() {
  test('on-time rate only counts decided tasks completed by their deadline', () async {
    final env = TestEnv(DateTime(2026, 11, 14, 9));
    final tasks = TasksRepository(env.db, env.clock);
    // Due Nov 14 (date only), done on that day → on time.
    final a = await tasks.create(TaskDraft(title: 'a', dueAt: DateTime(2026, 11, 14)));
    await tasks.complete(a);
    // Due Nov 14 10:00 (timed), done Nov 15 → late.
    final b = await tasks.create(
      TaskDraft(title: 'b', dueAt: DateTime(2026, 11, 14, 10), dueHasTime: true),
    );
    env.clock.current = DateTime(2026, 11, 15, 9);
    await tasks.complete(b);
    // Due Nov 15, still open and past → counts against.
    await tasks.create(TaskDraft(title: 'c', dueAt: DateTime(2026, 11, 15)));
    // Due today (Nov 16), still open, deadline not yet passed → ignored.
    await tasks.create(TaskDraft(title: 'd', dueAt: DateTime(2026, 11, 16)));

    env.clock.current = DateTime(2026, 11, 16, 10);
    final s = await AnalyticsService(env.db, env.clock).compute(AnalyticsRange.week);
    expect(s.tasksDue, 3);
    expect(s.tasksDueCompleted, 1);
    expect(s.completionRate, closeTo(1 / 3, 1e-9));
    expect(s.tasksCompleted, 2);
    await env.dispose();
  });

  test('completion rate is null without decided due tasks', () async {
    final env = TestEnv();
    final s = await AnalyticsService(env.db, env.clock).compute(AnalyticsRange.month);
    expect(s.completionRate, isNull);
    expect(s.focusByDay, hasLength(30));
    expect(s.measuredFocusSeconds, 0);
    await env.dispose();
  });

  test('zero sessions and zero reviews are null rates, never 0%', () async {
    final env = TestEnv();
    final s = await AnalyticsService(env.db, env.clock).compute(AnalyticsRange.week);
    expect(s.sessionCompletionRate, isNull);
    expect(s.againRate, isNull);
    expect(s.treatmentFailureRate, isNull);
    expect(s.stuckSections, isEmpty);
    expect(s.openedUnfinished, 0);
    expect(s.habitConsistency, isNull);
    await env.dispose();
  });

  test('stuck counters come from local graded rows, worst section first', () async {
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
    await session('d', 'running');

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
    await log('5', 'words', 4);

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
    await env.db
        .into(env.db.learningProgress)
        .insert(
          LearningProgressCompanion.insert(
            language: 'de',
            section: 'stories',
            itemId: 's2',
            state: const Value('done'),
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

    final s = await AnalyticsService(env.db, env.clock).compute(AnalyticsRange.week);
    // The still-running session is not decided and counts for neither side.
    expect(s.sessionCompletionRate, closeTo(2 / 3, 1e-9));
    expect(s.stuckSections.map((x) => x.section), ['verbs', 'words']);
    expect(s.stuckSections.first.attempts, 3);
    expect(s.stuckSections.first.again, 2);
    expect(s.stuckSections.first.againRate, closeTo(2 / 3, 1e-9));
    expect(s.stuckSections.last.againRate, 0);
    expect(s.openedUnfinished, 1);
    expect(s.treatmentUnfinished, 1);
    expect(s.treatmentFailureRate, closeTo(1 / 2, 1e-9));
    await env.dispose();
  });

  test('a habit with no scheduled day in range is unmeasured, not 0%', () async {
    // 2026-11-16 is a Monday. A Sunday-only habit created today has
    // had no scheduled day since it existed.
    final env = TestEnv(DateTime(2026, 11, 16, 10));
    await env.db
        .into(env.db.habits)
        .insert(
          HabitsCompanion.insert(
            id: 'h1',
            name: 'Sunday only',
            color: 1,
            weekdays: const Value(64),
            createdAt: DateTime(2026, 11, 16, 8).toUtc(),
            updatedAt: DateTime(2026, 11, 16, 8).toUtc(),
          ),
        );
    final s = await AnalyticsService(env.db, env.clock).compute(AnalyticsRange.week);
    expect(s.habitConsistency, isNull);
    await env.dispose();
  });

  test('focus time is measured from work sessions only', () async {
    final env = TestEnv();
    final start = DateTime(2026, 11, 16, 8).toUtc();
    Future<void> add(String id, String phase, int secs) => env.db
        .into(env.db.focusSessions)
        .insert(
          FocusSessionsCompanion.insert(
            id: id,
            mode: 'pomodoro',
            phase: Value(phase),
            activeSeconds: secs,
            startedAt: start,
            endedAt: start.add(Duration(seconds: secs)),
            outcome: 'completed',
          ),
        );
    await add('w', 'work', 1500);
    await add('b', 'shortBreak', 300);
    final s = await AnalyticsService(env.db, env.clock).compute(AnalyticsRange.week);
    expect(s.measuredFocusSeconds, 1500);
    expect(s.completedSessions, 1);
    expect(s.focusByDay.last.value, 25);
    await env.dispose();
  });
}
