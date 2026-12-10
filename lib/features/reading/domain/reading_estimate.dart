import 'chunk_list.dart';

/// Rough time left, from the speed and how often each unit is repeated.
/// Speech runs at about 14 letters a second at normal speed (5 characters a
/// second in scripts written without spaces); every unit adds a short breath.
Duration estimateRemaining({
  required ChunkList chunks,
  required int textLength,
  required int from,
  required double rate,
  required int repeat,
  required int pauseMs,
  required bool unspaced,
}) {
  if (chunks.isEmpty || from >= chunks.length) return Duration.zero;
  final units = chunks.length - from;
  final chars = (textLength - chunks.start(from)).clamp(1, textLength);
  final cps = (unspaced ? 5.0 : 14.0) * rate.clamp(0.25, 3.0);
  final speak = chars / cps + units * 0.25;
  final perUnit = speak / units;
  final pause = pauseMs < 0 ? perUnit.clamp(0.6, 8.0) : pauseMs / 1000;
  final total = (speak + units * pause) * repeat;
  return Duration(milliseconds: (total * 1000).round());
}
