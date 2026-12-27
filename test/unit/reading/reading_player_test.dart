import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/platform/focus_tools.dart';
import 'package:future_os/core/providers/core_providers.dart';
import 'package:future_os/features/reading/application/reading_player.dart';
import 'package:future_os/features/reading/application/reading_providers.dart';
import 'package:future_os/features/reading/data/reading_ambient.dart';
import 'package:future_os/features/reading/data/reading_speaker.dart';
import 'package:future_os/features/reading/domain/reading_prefs.dart';
import 'package:future_os/features/reading/domain/text_chunker.dart';
import 'package:future_os/core/speech/tts_service.dart';

import '../../helpers.dart';

void main() {
  late TestEnv env;
  late MemoryReadingSpeaker speaker;
  late MemoryReadingAmbient ambient;
  late MemoryFocusTools awake;
  late ProviderContainer c;

  setUp(() {
    env = TestEnv();
    speaker = MemoryReadingSpeaker();
    ambient = MemoryReadingAmbient();
    awake = MemoryFocusTools();
    c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(env.db),
        clockProvider.overrideWithValue(env.clock),
        readingSpeakerProvider.overrideWithValue(speaker),
        readingAmbientProvider.overrideWithValue(ambient),
        focusToolsProvider.overrideWithValue(awake),
      ],
    );
  });

  tearDown(() async {
    c.dispose();
    await env.dispose();
  });

  Future<String> doc(String body) => c.read(readingRepositoryProvider).create(title: 'T', body: body, language: 'en');

  Future<void> settle() async {
    for (var i = 0; i < 40; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('repeats each unit, ramps the speed and finishes with the screen released', () async {
    final id = await doc('Alpha beta. Gamma delta.');
    c.read(readingPrefsProvider.notifier).set(const ReadingPrefs(repeat: 2, ramp: true, rate: 1.0));
    final player = c.listen(readingPlayerProvider, (_, _) {});
    await c.read(readingPlayerProvider.notifier).open(id);
    await c.read(readingPlayerProvider.notifier).play();
    await settle();
    expect(speaker.said.map((s) => s.text), ['Alpha beta.', 'Alpha beta.', 'Gamma delta.', 'Gamma delta.']);
    expect(speaker.said.map((s) => s.rate), [0.75, 0.9, 0.75, 0.9]);
    expect(player.read().playing, isFalse);
    expect(awake.awake, [true, false]);
    final row = await c.read(readingRepositoryProvider).get(id);
    expect(row!.furthest, row.body.length);
  });

  test('an explicit pause supersedes a pending tap to speak', () async {
    final id = await doc('First part. Next part.');
    final player = c.listen(readingPlayerProvider, (_, _) {});
    final n = c.read(readingPlayerProvider.notifier);
    await n.open(id);
    final tap = n.seekOffset(player.read().text.indexOf('Next'));
    await n.pause();
    await tap;
    expect(player.read().playing, isFalse);
    expect(speaker.said, isEmpty);
  });

  test('finishing cancels the delayed save of the last sentence', () async {
    final id = await doc('First part. Next part.');
    c.listen(readingPlayerProvider, (_, _) {});
    final n = c.read(readingPlayerProvider.notifier);
    await n.open(id);
    await n.play();
    await settle();
    await Future<void>.delayed(const Duration(milliseconds: 2100));
    final row = await c.read(readingRepositoryProvider).get(id);
    expect(row!.position, 0);
    expect(row.furthest, row.body.length);
  });

  test('missing document leaves loading state and cannot start speech', () async {
    final player = c.listen(readingPlayerProvider, (_, _) {});
    final n = c.read(readingPlayerProvider.notifier);
    await n.open('missing');
    await n.play();
    expect(player.read().loading, isFalse);
    expect(player.read().ready, isFalse);
    expect(speaker.said, isEmpty);
  });

  test('mode switch keeps the place; tap seeks; A-B loop wraps', () async {
    final id = await doc('One two. Three four. Five six. Seven eight.');
    final n = c.read(readingPlayerProvider.notifier);
    c.listen(readingPlayerProvider, (_, _) {});
    await n.open(id);
    await n.seekOffset(c.read(readingPlayerProvider).text.indexOf('Five'), play: false);
    expect(c.read(readingPlayerProvider).index, 2);
    await n.setMode(ReadMode.word);
    expect(c.read(readingPlayerProvider).start, c.read(readingPlayerProvider).text.indexOf('Five'));
    await n.setMode(ReadMode.sentence);
    expect(c.read(readingPlayerProvider).index, 2);
    await n.seek(1);
    await n.markLoopStart();
    await n.seek(2);
    await n.markLoopEnd();
    expect(c.read(readingPlayerProvider).looping, isTrue);
    await n.seek(1);
    speaker.delay = const Duration(milliseconds: 5);
    await n.play();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    await n.pause();
    final said = speaker.said.map((s) => s.text).toList();
    expect(said.take(4), ['Three four.', 'Five six.', 'Three four.', 'Five six.']);
    expect(said.contains('One two.'), isFalse);
    expect(said.contains('Seven eight.'), isFalse);
  });

  test('missing voice data stops playback and says why; position is remembered', () async {
    final id = await doc('Hello there. Second one.');
    speaker.result = TtsResult.languageUnavailable;
    c.listen(readingPlayerProvider, (_, _) {});
    final n = c.read(readingPlayerProvider.notifier);
    await n.open(id);
    await n.play();
    await settle();
    expect(c.read(readingPlayerProvider).problem, TtsResult.languageUnavailable);
    expect(c.read(readingPlayerProvider).playing, isFalse);
    await n.seek(1);
    await n.pause();
    expect((await c.read(readingRepositoryProvider).get(id))!.position, greaterThan(0));
    await n.toggleBookmark();
    expect(c.read(readingPlayerProvider).bookmarks.length, 1);
  });

  test('deleting a bookmark by offset can be undone exactly, position untouched', () async {
    final id = await doc('Alpha beta. Gamma delta. Epsilon zeta.');
    c.listen(readingPlayerProvider, (_, _) {});
    final n = c.read(readingPlayerProvider.notifier);
    await n.open(id);
    final at = c.read(readingPlayerProvider).text.indexOf('Gamma');
    await n.setBookmark(at, true);
    await n.setBookmark(at, true); // restoring twice never duplicates
    expect(c.read(readingPlayerProvider).bookmarks, [at]);
    final start = c.read(readingPlayerProvider).start;
    await n.setBookmark(at, false);
    expect(c.read(readingPlayerProvider).bookmarks, isEmpty);
    expect(c.read(readingPlayerProvider).start, start);
    await n.setBookmark(at, true); // the undo
    expect(c.read(readingPlayerProvider).bookmarks, [at]);
    final row = await c.read(readingRepositoryProvider).get(id);
    expect(row!.bookmarks, contains('$at'));
  });

  test('shadowing pause waits between repeats and ducks the nature sounds only while speaking', () async {
    final id = await doc('Short one.');
    c.read(readingPrefsProvider.notifier).set(const ReadingPrefs(repeat: 2, pauseMs: 1000));
    c.listen(readingPlayerProvider, (_, _) {});
    final n = c.read(readingPlayerProvider.notifier);
    await n.open(id);
    await n.play();
    await settle();
    expect(speaker.said.length, 1); // resting: the second repeat has not started
    expect(c.read(readingPlayerProvider).resting, isTrue);
    await n.pause();
    expect(ambient.calls, contains('mode:true'));
    expect(ambient.calls.where((x) => x == 'level:0.45').isNotEmpty, isTrue);
    expect(ambient.calls.last, 'level:1.00');
  });
}
