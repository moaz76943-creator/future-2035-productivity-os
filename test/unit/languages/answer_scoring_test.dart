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
  bool ok(String expected, String given, String lang) => answerMatches(expected, given, lang: lang);

  group('what nobody hears does not decide', () {
    test('a missing final full stop, in every script that writes one', () {
      expect(ok('میرا کوئی بھرا نئیں اے۔', 'میرا کوئی بھرا نئیں اے', 'pa-Arab-PK'), isTrue);
      expect(ok('ذهب الولد إلى المدرسة.', 'ذهب الولد إلى المدرسة', 'ar'), isTrue);
      expect(ok('هل ذهبت إلى السوق؟', 'هل ذهبت إلى السوق', 'ar'), isTrue);
      expect(ok('मैं घर जाता हूँ।', 'मैं घर जाता हूँ', 'hi-IN'), isTrue);
      expect(ok('Ես գնում եմ տուն։', 'Ես գնում եմ տուն', 'hy'), isTrue);
      expect(ok('¿Cómo estás?', 'Cómo estás', 'es'), isTrue);
      expect(ok('Πού πας;', 'Πού πας', 'el'), isTrue);
    });

    test('Arabic vowel marks, added or left out', () {
      expect(ok('كتب الطالب الدرس', 'كَتَبَ الطَّالِبُ الدَّرْسَ', 'ar'), isTrue);
      expect(ok('تہاڈا پُتر وڈا اے۔', 'تہاڈا پتر وڈا اے', 'pa-Arab-PK'), isTrue);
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
      expect(ok('میرا کوئی بھرا نئیں اے۔', 'میرا کوئی بھرا نہیں اے۔', 'pa-Arab-PK'), isFalse);
      expect(ok('ایہہ سڑک چوڑی اے۔', 'ایہ سڑک چوڑی اے۔', 'pa-Arab-PK'), isFalse);
      expect(ok('پانی پیو۔', 'پاݨی پیو۔', 'pa-Arab-PK'), isFalse);
      expect(ok('Die E-Mail ist da.', 'Die EMail ist da', 'de'), isFalse);
    });
  });

  group('edges the Python rule already has, kept rather than improved', () {
    test('punctuation becomes a space, it does not vanish', () {
      expect(ok('Die E-Mail ist da.', 'Die E Mail ist da', 'de'), isTrue);
      expect(ok('Es kostet 3,5 Euro.', 'Es kostet 3 5 Euro', 'de'), isTrue);
      expect(ok('Es kostet 3,5 Euro.', 'Es kostet 35 Euro', 'de'), isFalse);
      // The Armenian question mark sits inside the questioned word, so
      // dropping it closes the word up and still misses. That is the
      // measured cost of the shared rule in hy, not a bug in this port.
      expect(ok('Ո՞ւր ես գնում։', 'Ուր ես գնում', 'hy'), isFalse);
      expect(ok('Ո՞ւր ես գնում։', 'Ո՞ւր ես գնում', 'hy'), isTrue);
      expect(ok('من می‌روم.', 'من میروم', 'fa'), isFalse);
    });

    test('a record may accept several spellings, and only those', () {
      expect(
        answerMatchesAny(['میرا کوئی بھرا نئیں اے۔'], 'میرا کوئی بھرا نئیں اے', lang: 'pa-Arab-PK'),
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
