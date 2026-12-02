part of '../card_game_screen.dart';

/// Speaks card text for the games, in the language of the card side it came
/// from. When the phone has no voice for that language it stays silent
/// ([canSpeak] is false) and the game works with text alone.
class _GameSpeaker {
  _GameSpeaker({
    required this.tts,
    required this.engine,
    required this.frontTag,
    required this.backTag,
    required this.appTag,
    required this.settings,
  });
  final TtsService tts;
  final List<String> engine;
  final String frontTag;
  final String backTag;
  final String appTag;
  final AppSettings Function() settings;

  String _tag(String text, {required bool front}) =>
      resolveSpeechTag(text, front ? frontTag : backTag, appTag);

  bool canSpeak(String text, {required bool front}) =>
      GameRules.canSpeak(_tag(text, front: front), engine);

  Future<void> say(String text, {required bool front}) async {
    if (!canSpeak(text, front: front)) return;
    final tag = _tag(text, front: front);
    final s = settings();
    await tts.speak(
      text,
      languageTag: tag,
      rate: s.flashSpeechRatePercent / 100,
      voice: s.flashVoices[languageCode(tag)],
    );
  }
}
