part of '../card_game_screen.dart';

/// Speaks card text for the games, in the language of the card side (and of
/// the card's own deck: the daily round mixes decks). When the phone has no
/// voice for that language it stays silent ([canSpeak] is false) and the game
/// works with text alone.
class _GameSpeaker {
  _GameSpeaker({
    required this.tts,
    required this.engine,
    required this.decks,
    required this.appTag,
    required this.settings,
  });
  final TtsService tts;
  final List<String> engine;

  /// Speech language of each side per deck id ('' = decided by the script).
  final Map<String, ({String front, String back})> decks;
  final String appTag;
  final AppSettings Function() settings;

  String _tag(String text, String deck, {required bool front}) {
    final d = decks[deck];
    return resolveSpeechTag(text, (front ? d?.front : d?.back) ?? '', appTag);
  }

  bool canSpeak(String text, {required bool front, required String deck}) =>
      GameRules.canSpeak(_tag(text, deck, front: front), engine);

  Future<TtsResult> say(
    String text, {
    required bool front,
    required String deck,
    bool awaitDone = false,
  }) async {
    if (!canSpeak(text, front: front, deck: deck)) {
      return TtsResult.languageUnavailable;
    }
    final tag = _tag(text, deck, front: front);
    final s = settings();
    return tts.speak(
      text,
      languageTag: tag,
      rate: s.flashSpeechRatePercent / 100,
      voice: s.flashVoices[languageCode(tag)],
      awaitDone: awaitDone,
    );
  }
}
