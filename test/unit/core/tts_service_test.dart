import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/speech/tts_service.dart';

/// An utterance cut short was not heard to the end. The bridge has
/// always said so ("stopped"); Dart used to fold it into ok, which let
/// graded listening unlock on half a sentence.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('future_os/tts');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<TtsResult> speakReturning(String code) {
    messenger.setMockMethodCallHandler(channel, (call) async => code);
    return const PlatformTtsService().speak('hello', awaitDone: true);
  }

  test('stopped is not ok', () async {
    expect(await speakReturning('stopped'), TtsResult.stopped);
    expect(await speakReturning('ok'), TtsResult.ok);
    expect(await speakReturning('language_unavailable'), TtsResult.languageUnavailable);
    expect(await speakReturning('unavailable'), TtsResult.unavailable);
  });
}
