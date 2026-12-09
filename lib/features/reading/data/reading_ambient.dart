import 'package:flutter/services.dart';

/// Lets the nature sounds and the voice share the phone: while the reading
/// studio is open the sound engine is told not to pause for the speech
/// engine's short audio-focus requests, and its level can be lowered while
/// words are spoken ("ducking"). The sounds themselves are still started,
/// changed and stopped through the normal sounds controller.
abstract interface class ReadingAmbient {
  /// Reading mode on/off (call off when the studio closes).
  Future<void> setReadingMode(bool on);

  /// Level of the nature sounds and own music, 0 (silent) .. 1 (unchanged).
  Future<void> setLevel(double level);
}

class ChannelReadingAmbient implements ReadingAmbient {
  const ChannelReadingAmbient();
  static const _m = MethodChannel('future_os/soundscape');

  Future<void> _call(String method, Map<String, Object?> args) async {
    try {
      await _m.invokeMethod<void>(method, args);
    } on MissingPluginException {
      // No native engine (tests, desktop).
    } on PlatformException {
      // Engine not ready: reading still works.
    }
  }

  @override
  Future<void> setReadingMode(bool on) => _call('readingMode', {'on': on});

  @override
  Future<void> setLevel(double level) => _call('duck', {'level': level.clamp(0.0, 1.0)});
}

/// Test stand-in that records calls.
class MemoryReadingAmbient implements ReadingAmbient {
  final calls = <String>[];

  @override
  Future<void> setReadingMode(bool on) async => calls.add('mode:$on');

  @override
  Future<void> setLevel(double level) async => calls.add('level:${level.toStringAsFixed(2)}');
}
