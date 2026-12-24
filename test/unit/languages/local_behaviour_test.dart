import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/time/clock.dart';
import 'package:future_os/features/languages/data/behaviour_repository.dart';
import 'package:future_os/features/languages/domain/daily_return.dart';
import 'package:future_os/features/languages/domain/local_behaviour.dart';

/// The on-device counters: what they count, what they refuse to claim,
/// and that nothing about them can leave the phone.
void main() {
  final day0 = civilOrdinal(DateTime(2026, 12, 21));

  test('started and completed are different facts, counted once each', () {
    final b = LocalBehaviour();
    expect(b.lessonCompletionRate, isNull, reason: 'zero sessions is unknown, not 0%');
    expect(b.record('l1-start', BehaviourKind.lessonStarted, day0), isTrue);
    expect(b.record('l1-start', BehaviourKind.lessonStarted, day0), isFalse);
    expect(b.record('l2-start', BehaviourKind.lessonStarted, day0), isTrue);
    expect(b.record('l1-done', BehaviourKind.lessonCompleted, day0), isTrue);
    expect(b.of(BehaviourKind.lessonStarted), 2);
    expect(b.lessonCompletionRate, 0.5);
  });

  test('a return is a gap, not a streak', () {
    final b = LocalBehaviour();
    b.record('a', BehaviourKind.lessonCompleted, day0);
    b.record('b', BehaviourKind.lessonCompleted, day0 + 1);
    expect(b.returnsAfterAbsence, 0, reason: 'yesterday to today is faithfulness');
    b.record('c', BehaviourKind.reviewCompleted, day0 + 5);
    expect(b.returnsAfterAbsence, 1);
    expect(b.longestGapDays, 4);
    // Same day again, and a clock that went backwards, change nothing.
    b.record('d', BehaviourKind.lessonCompleted, day0 + 5);
    b.record('e', BehaviourKind.lessonCompleted, day0 + 2);
    expect(b.returnsAfterAbsence, 1);
    expect(b.lastStudyDay, day0 + 5);
  });

  test('the verb journey funnel keeps opened and answered apart', () {
    final b = LocalBehaviour();
    expect(b.verbJourneyAnswerRate, isNull);
    for (var i = 0; i < 4; i++) {
      b.record('j$i-open', BehaviourKind.verbJourneyOpened, day0);
      b.record('j$i-back', BehaviourKind.verbJourneyReturned, day0);
    }
    b.record('j0-answer', BehaviourKind.verbJourneyAnswered, day0);
    expect(b.verbJourneyAnswerRate, 0.25);
    expect(b.of(BehaviourKind.verbJourneyReturned), 4);
  });

  test('json round-trips, and unknown kinds from a newer version drop', () {
    final b = LocalBehaviour()
      ..record('w', BehaviourKind.lessonCompleted, day0)
      ..record('x', BehaviourKind.reviewStarted, day0)
      ..record('y', BehaviourKind.reviewCompleted, day0 + 3);
    final back = LocalBehaviour.fromJson(b.toJson());
    expect(back.of(BehaviourKind.reviewStarted), 1);
    expect(back.returnsAfterAbsence, 1);
    final future = LocalBehaviour.fromJson(
      '{"v":2,"totals":{"teleported":9,"lessonStarted":2},"events":{}}',
    );
    expect(future.of(BehaviourKind.lessonStarted), 2);
  });

  test('slots alternate on a real database and a torn slot loses', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = BehaviourRepository(db, FixedClock(DateTime(2026, 12, 21, 18)));
    await repo.record('l1-start', BehaviourKind.lessonStarted);
    await repo.record('l1-done', BehaviourKind.lessonCompleted);
    await repo.record('l1-done', BehaviourKind.lessonCompleted);
    expect(await db.readValue(BehaviourRepository.slotA), isNotNull);
    expect(await db.readValue(BehaviourRepository.slotB), isNotNull);
    var state = await repo.load();
    expect(state.of(BehaviourKind.lessonCompleted), 1);
    final newest = (await db.readValue(BehaviourRepository.slotA))!;
    await db.writeValue(
      BehaviourRepository.slotA,
      newest.substring(0, newest.length ~/ 2),
    );
    state = await repo.load();
    expect(state.of(BehaviourKind.lessonStarted), 1);
    expect(state.of(BehaviourKind.lessonCompleted), 0,
        reason: 'the torn newest write loses, the history stands');
  });

  test('concurrent records queue instead of overwriting each other', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = BehaviourRepository(db, FixedClock(DateTime(2026, 12, 21, 18)));
    await Future.wait([
      repo.record('a', BehaviourKind.lessonStarted),
      repo.record('b', BehaviourKind.lessonStarted),
      repo.record('c', BehaviourKind.verbJourneyOpened),
    ]);
    final state = await repo.load();
    expect(state.of(BehaviourKind.lessonStarted), 2);
    expect(state.of(BehaviourKind.verbJourneyOpened), 1);
  });

  test('no network, analytics or identifier reaches the counters', () {
    // The guarantee is structural, so it is checked structurally: the
    // three files that own the counters import no http client, no
    // socket, no analytics package, and mint no identifier.
    for (final path in [
      'lib/features/languages/domain/local_behaviour.dart',
      'lib/features/languages/data/behaviour_repository.dart',
      'lib/features/languages/application/behaviour_providers.dart',
    ]) {
      final source = File(path).readAsStringSync();
      final imports = source
          .split('\n')
          .where((l) => l.startsWith('import '))
          .join('\n');
      for (final banned in ['dart:io', 'http', 'analytics', 'firebase']) {
        expect(imports.contains(banned), isFalse,
            reason: '$path imports $banned');
      }
      for (final banned in ['HttpClient', 'Socket', 'deviceId', 'advertisingId', 'Random(']) {
        expect(source.contains(banned), isFalse, reason: '$path mentions $banned');
      }
    }
  });
}
