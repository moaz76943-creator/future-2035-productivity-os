import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/speech_language.dart';

void main() {
  test('a language set on the deck always wins', () {
    expect(resolveSpeechTag('hello', 'de-DE', 'ar'), 'de-DE');
  });

  test('script decides when the deck has no language', () {
    expect(resolveSpeechTag('مرحباً', '', 'en'), 'ar');
    expect(resolveSpeechTag('Привет', '', 'en'), 'ru');
    expect(resolveSpeechTag('你好', '', 'en'), 'zh');
    expect(resolveSpeechTag('こんにちは', '', 'en'), 'ja');
    expect(resolveSpeechTag('안녕', '', 'en'), 'ko');
    expect(resolveSpeechTag('नमस्ते', '', 'en'), 'hi');
  });

  // The four languages with no documented free voice: in an unset deck
  // the script guess used to rename them to a language that has one
  // (Cyrillic -> Russian, Arabic script -> Arabic, Latin -> English),
  // defeating the honest hiding. The tag must stay theirs so the
  // engine can answer that it has no voice.
  test('no-voice languages are not renamed to a substitute', () {
    expect(resolveSpeechTag('Сайн байна уу', '', 'mn'), 'mn');
    expect(resolveSpeechTag('Салом', '', 'tg-TJ'), 'tg-TJ');
    expect(resolveSpeechTag('میں گھر جا رہا ہاں', '', 'pa-Arab-PK'), 'pa-Arab-PK');
    expect(resolveSpeechTag('Maayong buntag', '', 'ceb'), 'ceb');
  });

  test('the no-voice rule does not leak to other scripts or Gurmukhi', () {
    // Mongolian interface, Arabic card: still Arabic.
    expect(resolveSpeechTag('مرحباً', '', 'mn'), 'ar');
    // Bare pa is Gurmukhi and has a voice; only pa-Arab is hidden.
    expect(resolveSpeechTag('میں گھر', '', 'pa'), 'ar');
    // A deck language still wins over everything.
    expect(resolveSpeechTag('Сайн байна уу', 'ru', 'mn'), 'ru');
  });

  test('Latin text: app language when it is Latin, otherwise English', () {
    expect(resolveSpeechTag('hello', '', 'ar'), 'en');
    expect(resolveSpeechTag('hola', '', 'es'), 'es');
    expect(resolveSpeechTag('123', '', 'fr'), 'fr');
  });
}
