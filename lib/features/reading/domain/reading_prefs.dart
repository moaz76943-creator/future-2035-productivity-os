import 'dart:convert';

import 'text_chunker.dart';

/// Pause between two repetitions (shadowing): fixed, or [auto] = as long as
/// the unit itself, so the learner can repeat it aloud.
const autoPause = -1;
const pauseChoices = <int>[0, 1000, 2000, 3000, autoPause];
const repeatChoices = <int>[1, 2, 3, 5];

/// Speed of the 1st, 2nd and 3rd+ repetition when the progressive ramp is on.
const speedRamp = <double>[0.75, 0.90, 1.0];

/// How reading sounds and behaves. Defaults suit learning: a little slower
/// than normal speech.
class ReadingPrefs {
  const ReadingPrefs({
    this.mode = ReadMode.sentence,
    this.wordsPerChunk = 3,
    this.rate = 0.85,
    this.repeat = 1,
    this.pauseMs = 0,
    this.ramp = false,
    this.voice = '',
    this.duck = true,
    this.readingVolume = 1.0,
    this.natureVolume = 1.0,
    this.autoScroll = true,
  });

  static const minRate = 0.40;
  static const maxRate = 2.00;

  final ReadMode mode;
  final int wordsPerChunk;
  final double rate;
  final int repeat;
  final int pauseMs;
  final bool ramp;
  final String voice;
  final bool duck;
  final double readingVolume;
  final double natureVolume;
  final bool autoScroll;

  /// Speed for repetition number [pass] (0-based).
  double rateFor(int pass) => ramp && repeat > 1
      ? (rate * speedRamp[pass.clamp(0, 2)]).clamp(minRate, maxRate)
      : rate;

  ReadingPrefs copyWith({
    ReadMode? mode,
    int? wordsPerChunk,
    double? rate,
    int? repeat,
    int? pauseMs,
    bool? ramp,
    String? voice,
    bool? duck,
    double? readingVolume,
    double? natureVolume,
    bool? autoScroll,
  }) => ReadingPrefs(
    mode: mode ?? this.mode,
    wordsPerChunk: wordsPerChunk ?? this.wordsPerChunk,
    rate: ((rate ?? this.rate).clamp(minRate, maxRate) * 100).round() / 100,
    repeat: (repeat ?? this.repeat).clamp(1, 20),
    pauseMs: pauseMs ?? this.pauseMs,
    ramp: ramp ?? this.ramp,
    voice: voice ?? this.voice,
    duck: duck ?? this.duck,
    readingVolume: readingVolume ?? this.readingVolume,
    natureVolume: natureVolume ?? this.natureVolume,
    autoScroll: autoScroll ?? this.autoScroll,
  );

  String encode() => jsonEncode({
    'mode': mode.name,
    'n': wordsPerChunk,
    'rate': rate,
    'repeat': repeat,
    'pause': pauseMs,
    'ramp': ramp,
    'voice': voice,
    'duck': duck,
    'rv': readingVolume,
    'nv': natureVolume,
    'scroll': autoScroll,
  });

  static ReadingPrefs decode(String? raw) {
    if (raw == null) return const ReadingPrefs();
    try {
      final m = jsonDecode(raw);
      if (m is! Map) return const ReadingPrefs();
      const d = ReadingPrefs();
      double num0(Object? v, double def) => v is num ? v.toDouble() : def;
      return const ReadingPrefs().copyWith(
        mode: ReadMode.values.asNameMap()[m['mode']] ?? d.mode,
        wordsPerChunk: (m['n'] is int ? m['n'] as int : d.wordsPerChunk).clamp(1, 50),
        rate: num0(m['rate'], d.rate),
        repeat: m['repeat'] is int ? m['repeat'] as int : d.repeat,
        pauseMs: m['pause'] is int ? (m['pause'] as int).clamp(autoPause, 10000) : d.pauseMs,
        ramp: m['ramp'] is bool ? m['ramp'] as bool : d.ramp,
        voice: m['voice'] is String ? m['voice'] as String : '',
        duck: m['duck'] is bool ? m['duck'] as bool : d.duck,
        readingVolume: num0(m['rv'], d.readingVolume).clamp(0.0, 1.0),
        natureVolume: num0(m['nv'], d.natureVolume).clamp(0.0, 1.0),
        autoScroll: m['scroll'] is bool ? m['scroll'] as bool : d.autoScroll,
      );
    } on Object {
      return const ReadingPrefs();
    }
  }
}
