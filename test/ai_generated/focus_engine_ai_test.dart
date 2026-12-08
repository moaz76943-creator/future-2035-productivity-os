import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/focus/domain/focus_engine.dart';
import 'package:future_os/features/focus/domain/focus_timer_state.dart';

void main() {
  final t0 = DateTime.utc(2025, 1, 1, 12);

  group('PomodoroConfig', () {
    test('seriesLength returns null when rounds <= 0', () {
      expect(const PomodoroConfig().seriesLength, isNull);
      expect(const PomodoroConfig(rounds: -1).seriesLength, isNull);
    });

    test('seriesLength calculates duration with skipLastBreak true and false', () {
      const skip = PomodoroConfig(rounds: 4);
      // 4 * 25 + 3 * 5 = 115
      expect(skip.seriesLength, const Duration(minutes: 115));

      const includeLast = PomodoroConfig(rounds: 4, skipLastBreak: false);
      // 4 * 25 + 3 * 5 + 15 = 130
      expect(includeLast.seriesLength, const Duration(minutes: 130));
    });

    test('secondsFor returns seconds for each phase', () {
      const cfg = PomodoroConfig(workMinutes: 20, shortBreakMinutes: 4, longBreakMinutes: 12);
      expect(cfg.secondsFor(FocusPhase.work), 1200);
      expect(cfg.secondsFor(FocusPhase.shortBreak), 240);
      expect(cfg.secondsFor(FocusPhase.longBreak), 720);
    });
  });

  group('FocusEngine.start', () {
    test('throws ArgumentError when targeted mode lacks positive plannedSeconds', () {
      expect(
        () => FocusEngine.start(sessionId: 's1', mode: FocusMode.pomodoro, nowUtc: t0),
        throwsArgumentError,
      );
      expect(
        () => FocusEngine.start(
          sessionId: 's1',
          mode: FocusMode.countdown,
          nowUtc: t0,
          plannedSeconds: 0,
        ),
        throwsArgumentError,
      );
    });

    test('creates running state with expected fields', () {
      final s = FocusEngine.start(
        sessionId: 's1',
        mode: FocusMode.pomodoro,
        nowUtc: t0,
        plannedSeconds: 1500,
        taskId: 't1',
        projectId: 'p1',
        completedWorkCycles: 2,
      );
      expect(s.sessionId, 's1');
      expect(s.mode, FocusMode.pomodoro);
      expect(s.phase, FocusPhase.work);
      expect(s.status, FocusStatus.running);
      expect(s.startedAtUtc, t0);
      expect(s.plannedSeconds, 1500);
      expect(s.taskId, 't1');
      expect(s.projectId, 'p1');
      expect(s.completedWorkCycles, 2);
    });
  });

  group('FocusEngine.pause and resume', () {
    test('pause accumulates elapsed time and resume restarts segment', () {
      final s0 = FocusEngine.start(
        sessionId: 's1',
        mode: FocusMode.countdown,
        nowUtc: t0,
        plannedSeconds: 600,
      );
      final t1 = t0.add(const Duration(seconds: 90));
      final paused = FocusEngine.pause(s0, t1);
      expect(paused.status, FocusStatus.paused);
      expect(paused.accumulatedMs, 90000);
      expect(FocusEngine.pause(paused, t1.add(const Duration(seconds: 10))), paused);

      final t2 = t1.add(const Duration(seconds: 30));
      final resumed = FocusEngine.resume(paused, t2);
      expect(resumed.status, FocusStatus.running);
      expect(resumed.segmentStartedAtUtc, t2);
      expect(FocusEngine.resume(resumed, t2.add(const Duration(seconds: 5))), resumed);
    });
  });

  group('FocusEngine.finish', () {
    test('returns interrupted when stopped before plannedSeconds', () {
      final s = FocusEngine.start(
        sessionId: 's1',
        mode: FocusMode.countdown,
        nowUtc: t0,
        plannedSeconds: 300,
      );
      final ended = t0.add(const Duration(seconds: 120));
      final finished = FocusEngine.finish(s, ended);
      expect(finished.outcome, SessionOutcome.interrupted);
      expect(finished.activeSeconds, 120);
      expect(finished.endedAtUtc, ended);
    });

    test('returns completed when target is reached', () {
      final s = FocusEngine.start(
        sessionId: 's1',
        mode: FocusMode.pomodoro,
        nowUtc: t0,
        plannedSeconds: 300,
      );
      final ended = t0.add(const Duration(seconds: 310));
      final finished = FocusEngine.finish(s, ended);
      expect(finished.outcome, SessionOutcome.completed);
      expect(finished.endedAtUtc, t0.add(const Duration(seconds: 300)));
    });
  });

  group('FocusEngine.nextPomodoroPhase', () {
    test('transitions work -> shortBreak -> work -> longBreak', () {
      const cfg = PomodoroConfig(longBreakEvery: 2);
      final work1 = FocusEngine.start(
        sessionId: 's1',
        mode: FocusMode.pomodoro,
        nowUtc: t0,
        plannedSeconds: 1500,
      );
      final after1 = FocusEngine.nextPomodoroPhase(work1, cfg);
      expect(after1.phase, FocusPhase.shortBreak);
      expect(after1.cycles, 1);

      final break1 = FocusEngine.start(
        sessionId: 's2',
        mode: FocusMode.pomodoro,
        nowUtc: t0,
        phase: FocusPhase.shortBreak,
        plannedSeconds: 300,
        completedWorkCycles: 1,
      );
      final afterBreak1 = FocusEngine.nextPomodoroPhase(break1, cfg);
      expect(afterBreak1.phase, FocusPhase.work);
      expect(afterBreak1.cycles, 1);

      final work2 = FocusEngine.start(
        sessionId: 's3',
        mode: FocusMode.pomodoro,
        nowUtc: t0,
        plannedSeconds: 1500,
        completedWorkCycles: 1,
      );
      final after2 = FocusEngine.nextPomodoroPhase(work2, cfg);
      expect(after2.phase, FocusPhase.longBreak);
      expect(after2.cycles, 2);
    });

    test('ends series when rounds limit is reached', () {
      const cfg = PomodoroConfig(rounds: 2);
      final lastWork = FocusEngine.start(
        sessionId: 's1',
        mode: FocusMode.pomodoro,
        nowUtc: t0,
        plannedSeconds: 1500,
        completedWorkCycles: 1,
      );
      final next = FocusEngine.nextPomodoroPhase(lastWork, cfg);
      expect(next.phase, isNull);
      expect(next.cycles, 2);

      const cfgWithBreak = PomodoroConfig(rounds: 2, skipLastBreak: false);
      final lastBreak = FocusEngine.start(
        sessionId: 's2',
        mode: FocusMode.pomodoro,
        nowUtc: t0,
        phase: FocusPhase.shortBreak,
        plannedSeconds: 300,
        completedWorkCycles: 2,
      );
      final afterLastBreak = FocusEngine.nextPomodoroPhase(lastBreak, cfgWithBreak);
      expect(afterLastBreak.phase, isNull);
      expect(afterLastBreak.cycles, 2);
    });
  });

  test('flowBreakMinutes clamps between 1 and 30', () {
    expect(flowBreakMinutes(0), 1);
    expect(flowBreakMinutes(300), 1);
    expect(flowBreakMinutes(1500), 5);
    expect(flowBreakMinutes(9000), 30);
    expect(flowBreakMinutes(20000), 30);
  });
}
