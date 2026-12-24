import 'dart:async';

import 'package:flutter/services.dart';

import '../../../core/speech/tts_service.dart';

/// A spoken word range inside the text last given to [ReadingSpeaker.say].
typedef SpokenRange = ({int start, int end});

/// Speech for the reading studio: speaks one unit and finishes when the voice
/// is done, so the player decides repeats, pauses and the next unit.
abstract interface class ReadingSpeaker {
  Future<TtsResult> say(
    String text, {
    required String tag,
    required double rate,
    required double volume,
    String? voice,
  });

  /// Word ranges while speaking (engines that report them; empty otherwise).
  Stream<SpokenRange> get ranges;

  /// Word boundaries of [text] from the phone's ICU segmenter; null when it
  /// has none (the script-based fallback is used then).
  Future<List<int>?> segment(String text, String tag);

  Future<void> stop();
  Future<void> dispose();
}

/// Phone TextToSpeech through the same `future_os/tts` channel as the cards.
class ChannelReadingSpeaker implements ReadingSpeaker {
  ChannelReadingSpeaker([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel('future_os/tts') {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'range' && call.arguments is Map) {
        final m = call.arguments as Map;
        final s = m['start'];
        final e = m['end'];
        if (s is int && e is int) _ranges.add((start: s, end: e));
      }
      return null;
    });
  }

  final MethodChannel _channel;
  final _ranges = StreamController<SpokenRange>.broadcast();

  @override
  Stream<SpokenRange> get ranges => _ranges.stream;

  @override
  Future<TtsResult> say(
    String text, {
    required String tag,
    required double rate,
    required double volume,
    String? voice,
  }) async {
    if (text.trim().isEmpty) return TtsResult.empty;
    try {
      final code = await _channel.invokeMethod<String>('speak', {
        'text': text,
        'languageTag': tag,
        'rate': rate,
        'pitch': 1.0,
        'repeat': 1,
        'voice': voice,
        'pauseMs': 0,
        'await': true,
        'ranges': true,
        'volume': volume,
      });
      return switch (code) {
        'ok' => TtsResult.ok,
        'stopped' => TtsResult.stopped,
        'language_unavailable' => TtsResult.languageUnavailable,
        'empty' => TtsResult.empty,
        _ => TtsResult.unavailable,
      };
    } on MissingPluginException {
      return TtsResult.unavailable;
    } on PlatformException {
      return TtsResult.unavailable;
    }
  }

  @override
  Future<List<int>?> segment(String text, String tag) async {
    try {
      final r = await _channel.invokeMethod<Object?>('segment', {'text': text, 'languageTag': tag});
      return r is List
          ? [
              for (final v in r)
                if (v is int) v,
            ]
          : null;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } on MissingPluginException {
      // Nothing is speaking.
    } on PlatformException {
      // Engine gone.
    }
  }

  @override
  Future<void> dispose() async {
    _channel.setMethodCallHandler(null);
    await _ranges.close();
  }
}

/// Test stand-in: records what was said; [delay] is how long each unit "takes".
class MemoryReadingSpeaker implements ReadingSpeaker {
  MemoryReadingSpeaker({this.result = TtsResult.ok, this.delay = Duration.zero});

  TtsResult result;
  Duration delay;
  final said = <({String text, double rate})>[];
  final _ranges = StreamController<SpokenRange>.broadcast();
  Completer<void>? _current;

  @override
  Stream<SpokenRange> get ranges => _ranges.stream;

  @override
  Future<TtsResult> say(
    String text, {
    required String tag,
    required double rate,
    required double volume,
    String? voice,
  }) async {
    if (result != TtsResult.ok) return result;
    said.add((text: text, rate: rate));
    final c = _current = Completer<void>();
    if (delay == Duration.zero) {
      c.complete();
    } else {
      unawaited(Future<void>.delayed(delay, () => c.isCompleted ? null : c.complete()));
    }
    await c.future;
    return TtsResult.ok;
  }

  @override
  Future<List<int>?> segment(String text, String tag) async => null;

  @override
  Future<void> stop() async {
    final c = _current;
    if (c != null && !c.isCompleted) c.complete();
  }

  @override
  Future<void> dispose() => _ranges.close();
}
