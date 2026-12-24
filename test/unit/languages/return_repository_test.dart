import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/time/clock.dart';
import 'package:future_os/features/languages/data/return_repository.dart';
import 'package:future_os/features/languages/domain/daily_return.dart';

/// The two slots on a real database, and the pair the today card needs.
void main() {
  late AppDatabase db;
  late FixedClock clock;
  late ReturnRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FixedClock(DateTime(2026, 12, 21, 18));
    repo = ReturnRepository(db, clock);
  });
  tearDown(() => db.close());

  final today = civilOrdinal(DateTime(2026, 12, 21));

  test('writes alternate slots, and a torn newest slot loses to the intact one', () async {
    await repo.recordSession('s1', items: 5, minutes: 10, reviews: 5);
    await repo.recordSession('s2', items: 3, minutes: 4);
    expect(await db.readValue(ReturnRepository.slotA), isNotNull);
    expect(await db.readValue(ReturnRepository.slotB), isNotNull);
    expect((await repo.load()).days[today]!.items, 8);

    // Kill mid-write, simulated honestly: the newest slot is truncated.
    final newest = (await db.readValue(ReturnRepository.slotA))!;
    await db.writeValue(ReturnRepository.slotA, newest.substring(0, newest.length ~/ 2));
    final recovered = await repo.load();
    expect(recovered.days[today]!.items, 5);
    expect(recovered.streak(today).current, 1);
  });

  test('the same session id twice counts once, even across loads', () async {
    final id = repo.mintEventId('review');
    await repo.recordSession(id, items: 10, minutes: 12, reviews: 10);
    await repo.recordSession(id, items: 10, minutes: 12, reviews: 10);
    expect((await repo.load()).days[today]!.minutes, 12);
    expect(repo.mintEventId('review'), isNot(id));
  });

  test('concurrent writes queue instead of overwriting each other', () async {
    await Future.wait([
      repo.recordSession('a', items: 2, minutes: 3),
      repo.recordSession('b', items: 4, minutes: 5),
      repo.mutate((s) => s.goalMinutes = 20),
    ]);
    final state = await repo.load();
    expect(state.days[today]!.items, 6);
    expect(state.goalMinutes, 20);
  });

  test('the reminder starts off, and settings survive the slots', () async {
    expect((await repo.load()).reminderMinute, isNull);
    await repo.mutate((s) {
      s.reminderMinute = 19 * 60;
      s.restWeekday = 4;
      s.goalMinutes = 0;
    });
    final state = await repo.load();
    expect(state.reminderMinute, 19 * 60);
    expect(state.restWeekday, 4);
    expect(state.goal(today).status, 'off');
  });

  test('the pair is remembered, or derived from the latest progress', () async {
    expect(await repo.lastPair(), isNull);
    await db.into(db.learningProgress).insert(
          LearningProgressCompanion.insert(
            language: 'de',
            section: 'words',
            itemId: 'C0001',
            updatedAt: DateTime.utc(2026, 12, 20),
          ),
        );
    await db.into(db.learningProgress).insert(
          LearningProgressCompanion.insert(
            language: 'en_GB',
            section: 'words',
            itemId: 'C0002',
            updatedAt: DateTime.utc(2026, 12, 21),
          ),
        );
    expect((await repo.lastPair())!.code, 'en_GB');
    await repo.rememberPair('de', 'ar');
    final pair = (await repo.lastPair())!;
    expect(pair.code, 'de');
    expect(pair.back, 'ar');
  });

  test('minutes round honestly', () {
    expect(ReturnRepository.minutesOf(const Duration(seconds: 20)), 0);
    expect(ReturnRepository.minutesOf(const Duration(seconds: 89)), 1);
    expect(ReturnRepository.minutesOf(const Duration(minutes: 12, seconds: 40)), 13);
  });
}
