import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/answer_scoring.dart';
import 'package:future_os/features/languages/domain/lesson_check.dart';

/// The phone grades typed text by the Python scorer's rule, no wider.
///
/// The refusals carry as much weight as the acceptances here. A scorer
/// that stripped accents, or folded one spelling convention into
/// another, would pass every acceptance in this file and quietly teach
/// that the two are the same answer; the Shahmukhi pairs below are the
/// living conventions measured on 2026-12-20, and they stay distinct
/// until Omran decides otherwise.
void main() {
  bool ok(String expected, String given, String lang) =>
      answerMatches(expected, given, lang: lang);

  group('what nobody hears does not decide', () {
    test('a missing final full stop, in every script that writes one', () {
      expect(
        ok('میرا کوئی بھرا نئیں اے۔', 'میرا کوئی بھرا نئیں اے', 'pa-Arab-PK'),
        isTrue,
      );
      expect(
        ok('ذهب الولد إلى المدرسة.', 'ذهب الولد إلى المدرسة', 'ar'),
        isTrue,
      );
      expect(ok('هل ذهبت إلى السوق؟', 'هل ذهبت إلى السوق', 'ar'), isTrue);
      expect(ok('मैं घर जाता हूँ।', 'मैं घर जाता हूँ', 'hi-IN'), isTrue);
      expect(ok('Ես գնում եմ տուն։', 'Ես գնում եմ տուն', 'hy'), isTrue);
      expect(ok('¿Cómo estás?', 'Cómo estás', 'es'), isTrue);
      expect(ok('Πού πας;', 'Πού πας', 'el'), isTrue);
    });

    test('Arabic vowel marks, added or left out', () {
      expect(
        ok('كتب الطالب الدرس', 'كَتَبَ الطَّالِبُ الدَّرْسَ', 'ar'),
        isTrue,
      );
      expect(
        ok('تہاڈا پُتر وڈا اے۔', 'تہاڈا پتر وڈا اے', 'pa-Arab-PK'),
        isTrue,
      );
      expect(ok('المدرسة كبيرة', 'المــدرسة كبيرة', 'ar'), isTrue);
    });

    test('spaces a learner adds to a writing system without them', () {
      expect(ok('私は、毎日学校へ行きます。', '私は 毎日 学校へ 行きます', 'ja'), isTrue);
      expect(ok('我每天去学校，晚上回家。', '我每天去学校 晚上回家', 'zh-CN'), isTrue);
      // The screens pass app tags; zh-TW has to land on zh_Hant.
      expect(ok('他說：「我明天來。」', '他說 我明天來', 'zh-TW'), isTrue);
      expect(ok('ฉันไปโรงเรียนทุกวัน', 'ฉัน ไป โรงเรียน ทุกวัน', 'th'), isTrue);
    });
  });

  group('the words still have to be the words', () {
    test('tones and accents are not Arabic diacritics', () {
      expect(ok('Tôi đi học mỗi ngày.', 'Toi di hoc moi ngay', 'vi'), isFalse);
      expect(ok('ฉันไปโรงเรียน', 'ฉันไปโรงเรยน', 'th'), isFalse);
      expect(ok('¿Cómo estás?', 'Como estas', 'es'), isFalse);
      expect(ok('Das Mädchen liest.', 'Das Madchen liest', 'de'), isFalse);
      expect(ok('Πού πας;', 'Που πας', 'el'), isFalse);
      expect(ok('विद्यार्थी पढ़ता है।', 'विदयार्थी पढ़ता है', 'hi'), isFalse);
      expect(ok('コーヒーを飲みます。', 'コヒーを飲みます', 'ja'), isFalse);
      expect(ok('เด็กๆ เล่นกัน', 'เด็กเล่นกัน', 'th'), isFalse);
    });

    test('an apostrophe touching a word is part of it, at either edge', () {
      expect(ok("L'école est grande.", 'Lécole est grande', 'fr'), isFalse);
      expect(ok("Ek sien 'n hond.", 'Ek sien n hond', 'af'), isFalse);
      expect(ok("Un po' di pane.", 'Un po di pane', 'it'), isFalse);
      expect(ok('Qoʻl katta.', 'Qol katta', 'uz'), isFalse);
      // Its encoding still folds, because that grades the keyboard.
      expect(ok("L'école est grande.", 'L’école est grande', 'fr'), isTrue);
      expect(ok('Qoʻl katta.', "Qo'l katta", 'uz'), isTrue);
    });

    test('no spelling convention folds into another', () {
      expect(
        ok('میرا کوئی بھرا نئیں اے۔', 'میرا کوئی بھرا نہیں اے۔', 'pa-Arab-PK'),
        isFalse,
      );
      expect(
        ok('ایہہ سڑک چوڑی اے۔', 'ایہ سڑک چوڑی اے۔', 'pa-Arab-PK'),
        isFalse,
      );
      expect(ok('پانی پیو۔', 'پاݨی پیو۔', 'pa-Arab-PK'), isFalse);
    });
  });

  group('a mark inside a word is not sentence punctuation', () {
    test('Armenian puts its question mark in the word, and it vanishes', () {
      expect(ok('Ո՞ւր ես գնում։', 'Ուր ես գնում', 'hy'), isTrue);
      expect(
        ok('Մի՛ մոռացիր քո անձնագիրը։', 'Մի մոռացիր քո անձնագիրը', 'hy'),
        isTrue,
      );
      // A space where the mark stood is not the same forgiveness.
      expect(ok('Ո՞ւր ես գնում։', 'Ո ւր ես գնում', 'hy'), isFalse);
    });

    test('the Catalan dot is spelling, so only its shape folds', () {
      expect(ok('La il·lusió és gran.', 'La il.lusió és gran', 'ca'), isTrue);
      expect(ok('La il·lusió és gran.', 'La illusió és gran', 'ca'), isFalse);
      expect(ok('la cel·la', 'la cella', 'ca'), isFalse);
      // The Greek ano teleia is punctuation at a boundary, not a dot in a word.
      expect(ok('Συγγνώμη· δεν ήθελα.', 'Συγγνώμη δεν ήθελα', 'el'), isTrue);
    });

    test('a hyphen and a Persian non-joiner are optional boundaries', () {
      expect(ok('Die E-Mail ist da.', 'Die E Mail ist da', 'de'), isTrue);
      expect(ok('Die E-Mail ist da.', 'Die EMail ist da', 'de'), isTrue);
      expect(ok('من می‌روم.', 'من میروم', 'fa'), isTrue);
      expect(ok('من می‌روم.', 'من می روم', 'fa'), isTrue);
      // An ordinary space is optional nowhere else.
      expect(ok('I read a lot.', 'I read alot', 'en'), isFalse);
      // After a virama the non-joiner only stops a ligature, in one word.
      expect(
        ok('ನಾನು ಬಸ್‌ನಲ್ಲಿ ಹೋಗುತ್ತೇನೆ.', 'ನಾನು ಬಸ್ನಲ್ಲಿ ಹೋಗುತ್ತೇನೆ', 'kn'),
        isTrue,
      );
    });

    test('a decimal comma belongs to its number', () {
      expect(ok('Es kostet 3,5 Euro.', 'Es kostet 3.5 Euro', 'de'), isTrue);
      expect(ok('Es kostet 3,5 Euro.', 'Es kostet 3 5 Euro', 'de'), isFalse);
      expect(ok('Es kostet 3,5 Euro.', 'Es kostet 35 Euro', 'de'), isFalse);
      expect(ok('shilingi 45,000', 'shilingi 45000', 'sw'), isTrue);
      expect(
        ok('Der Zug kommt um 7:30.', 'Der Zug kommt um 730', 'de'),
        isFalse,
      );
      expect(ok('Es sind -5 Grad.', 'Es sind 5 Grad', 'de'), isFalse);
      expect(ok('50% der Leute', '50 der Leute', 'de'), isFalse);
    });

    test('a chillu folds its encoding, and case knows Turkish and Greek', () {
      expect(ok('അവൻ വന്നു.', 'അവന\u0D4D\u200D വന്നു', 'ml'), isTrue);
      expect(ok('അവൻ വന്നു.', 'അവന വന്നു', 'ml'), isFalse);
      expect(
        ok('Islak ayakkabıları koyma.', 'ıslak ayakkabıları koyma', 'tr'),
        isTrue,
      );
      expect(ok('ΠΑΣ', 'πας', 'el'), isTrue);
      expect(ok('πας', 'πασ', 'el'), isFalse);
    });

    test('a record may accept several spellings, and only those', () {
      expect(
        answerMatchesAny(
          ['میرا کوئی بھرا نئیں اے۔'],
          'میرا کوئی بھرا نئیں اے',
          lang: 'pa-Arab-PK',
        ),
        isTrue,
      );
      expect(answerMatchesAny(const [], 'anything', lang: 'en'), isFalse);
      expect(ok('Hello there.', '...', 'en'), isFalse);
    });

    test('distractor distinctness did not move with grading', () {
      // normalizeAnswer still tells two records apart by a vowel mark or
      // a full stop; only typed answers stopped counting them.
      expect(normalizeAnswer('قبلتُ'), isNot(normalizeAnswer('قبلت')));
      expect(
        normalizeAnswer("l'école.", lang: 'fr'),
        isNot(normalizeAnswer("l'école", lang: 'fr')),
      );
    });
  });
}
