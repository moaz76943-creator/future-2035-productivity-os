import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/database/app_database.dart';
import 'package:future_os/core/speech/tts_service.dart';
import 'package:future_os/features/flashcards/application/listen_controller.dart';

class _Tts implements TtsService {
  _Tts(this.results);
  final List<TtsResult> results;
  final spoken = <String>[];

  @override
  Future<TtsResult> speak(
    String text, {
    String? languageTag,
    double rate = 1,
    double pitch = 1,
    int repeat = 1,
    String? voice,
    int pauseMs = 700,
    bool awaitDone = false,
  }) async {
    spoken.add(text);
    return results.isEmpty ? TtsResult.ok : results.removeAt(0);
  }

  @override
  Future<List<String>> languages() async => const ['en-US'];
  @override
  Future<bool> openSettings() async => true;
  @override
  Future<void> stop() async {}
  @override
  Future<List<TtsVoice>> voices() async => const [];
}

CardRow _card(String id, String front) => CardRow(
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  id: id,
  deckId: 'd',
  front: front,
  back: 'back $id',
  tags: '',
  extra: '',
  position: 0,
  state: 'new',
  ease: 2500,
  intervalDays: 0,
  repetitions: 0,
  lapses: 0,
  learningStep: 0,
  suspended: false,
  stability: 0,
  difficulty: 0,
  favorite: false,
  custom: '',
  contentKey: '',
  contentVersion: 0,
);

void main() {
  test('a card cut short pauses the list instead of being skipped', () async {
    final tts = _Tts([TtsResult.stopped]);
    final container = ProviderContainer(
      overrides: [ttsServiceProvider.overrideWithValue(tts)],
    );
    addTearDown(container.dispose);
    final sub = container.listen(listenControllerProvider, (_, _) {});
    addTearDown(sub.close);
    final controller = container.read(listenControllerProvider.notifier);

    controller.start(
      [_card('1', 'one'), _card('2', 'two')],
      frontTag: 'en',
      backTag: 'ar',
      appTag: 'en',
      swapped: false,
      mode: ListenMode.target,
    );
    await pumpEventQueue();

    // Heard means finished: the interrupted card stays current and
    // the list does not advance past what was never heard whole.
    final state = container.read(listenControllerProvider);
    expect(state.active, isTrue);
    expect(state.playing, isFalse);
    expect(state.index, 0);
    expect(state.problem, isNull, reason: 'stopped is not a missing voice');
    expect(tts.spoken, ['one']);

    // Resume re-reads the same card whole, then moves on.
    controller.resume();
    await pumpEventQueue();
    expect(tts.spoken, ['one', 'one']);
    controller.stop();
  });

  test('a missing voice stops with its reason, not silence', () async {
    final tts = _Tts([TtsResult.languageUnavailable]);
    final container = ProviderContainer(
      overrides: [ttsServiceProvider.overrideWithValue(tts)],
    );
    addTearDown(container.dispose);
    final sub = container.listen(listenControllerProvider, (_, _) {});
    addTearDown(sub.close);

    container
        .read(listenControllerProvider.notifier)
        .start(
          [_card('1', 'one')],
          frontTag: 'ceb',
          backTag: 'ar',
          appTag: 'ceb',
          swapped: false,
          mode: ListenMode.target,
        );
    await pumpEventQueue();

    final state = container.read(listenControllerProvider);
    expect(state.playing, isFalse);
    expect(state.problem, TtsResult.languageUnavailable);
    expect(state.index, 0);
  });
}
