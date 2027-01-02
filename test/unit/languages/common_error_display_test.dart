import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/common_error_display.dart';

/// When a common-error example is a second copy of the form above it.
///
/// The witnesses are real records from the 2026-12-19 content, because the
/// interesting cases were not the ones a test writer would invent. A form
/// stops before its example's full stop in Japanese, Urdu and Afrikaans
/// alike, a Spanish example is the only properly capitalised copy on its
/// card, and a Croatian indirect question differs from its example in the
/// one mark the record is about. A comparison loose enough to catch the
/// first group and careless enough to swallow the other two would look like
/// a success in a count and read as a loss on the card.
void main() {
  group('distinctExample hides a repeat', () {
    test('one sentence in two encodings is still one sentence', () {
      // uk CE0205, whose example the review made the form itself.
      // Ukrainian common errors already hold both encodings (8 records in
      // U+2019, 13 in U+0027, measured 2026-12-19), and re-encoding the
      // example alone would have printed this sentence twice again.
      expect(
        distinctExample(
          "Надворі мінус п'ять, і мені холодно.",
          'Надворі мінус п’ять, і мені холодно.',
          lang: 'uk',
        ),
        isNull,
      );
      // The mark is spelling. Without it the example is another text.
      expect(
        distinctExample("Надворі мінус п'ять.", 'Надворі мінус пять.', lang: 'uk'),
        'Надворі мінус пять.',
      );
      expect(distinctExample('qoʻl', 'qol', lang: 'uz'), 'qol');
    });

    test('an example that is the form, character for character', () {
      // hr CE0116 on its correct side, which is how the review left most of
      // these records: the sentence became the form.
      expect(distinctExample('Pitao me je gdje živim.', 'Pitao me je gdje živim.'), isNull);
    });

    test('a full stop the form stops before, in four scripts', () {
      expect(distinctExample('Ek sal môre stad toe gaan', 'Ek sal môre stad toe gaan.'), isNull);
      expect(distinctExample('部屋に本があります', '部屋に本があります。'), isNull);
      expect(distinctExample('حکومت نے نئی سڑکیں بنائیں', 'حکومت نے نئی سڑکیں بنائیں۔'), isNull);
      expect(distinctExample('मैं घर जा रहा हूँ', 'मैं घर जा रहा हूँ।'), isNull);
      // The other way round too. Which field the author punctuated is not
      // something the card should have an opinion about.
      expect(distinctExample('Ek sal môre stad toe gaan.', 'Ek sal môre stad toe gaan'), isNull);
    });

    test('spacing that no reader sees as a second sentence', () {
      expect(distinctExample('  Ich warte   auf den Bus. ', 'Ich warte auf den Bus.'), isNull);
      // French puts a narrow no-break space before a question mark, and a
      // form copied from another source may carry an ordinary one.
      expect(distinctExample('Tu viens\u202f?', 'Tu viens ?'), isNull);
      expect(distinctExample('Ich warte\nauf den Bus.', 'Ich warte auf den Bus.'), isNull);
    });

    test('the wrong direction answers the same way', () {
      // af CE0083. The card does not print example_wrong today, so this
      // guards the decision whoever makes it rather than a screen.
      expect(distinctExample('Ek sal môre na die stad', 'Ek sal môre na die stad.'), isNull);
      expect(distinctExample('warten für', 'Ich warte für den Bus.'), 'Ich warte für den Bus.');
    });
  });

  group('distinctExample keeps an example that earns its line', () {
    test('a form inside a sentence of its own', () {
      // de CE0011, the ordinary shape of the section and most of its cards.
      expect(distinctExample('warten auf', 'Ich warte auf den Bus.'), 'Ich warte auf den Bus.');
    });

    test('one word of difference is a difference', () {
      expect(
        distinctExample('Ich warte auf den Bus.', 'Ich warte heute auf den Bus.'),
        'Ich warte heute auf den Bus.',
      );
      expect(
        distinctExample('Ich warte auf den Bus', 'Ich warte auf den Zug.'),
        'Ich warte auf den Zug.',
      );
    });

    test('a question mark is not a full stop', () {
      // hr CE0116 on its wrong side: an indirect question ends with a full
      // stop, and its example carries the question mark a learner puts
      // there. Stripping edge punctuation wholesale would call these one
      // text. bn CE0100 is the milder version, where the mark is simply the
      // only thing the example adds and it still is not nothing.
      expect(
        distinctExample('Pitao me je gdje ja živim.', 'Pitao me je gdje ja živim?'),
        'Pitao me je gdje ja živim?',
      );
      expect(distinctExample('আপনার নাম কী', 'আপনার নাম কী?'), 'আপনার নাম কী?');
      expect(distinctExample('به خانهٔ ما آمدید خوب', 'به خانهٔ ما آمدید خوب!'), isNotNull);
      expect(distinctExample('Wait.', 'Wait...'), 'Wait...');
    });

    test('case, accents and vowel marks are spelling, not noise', () {
      // es CE0171. The example is the only capitalised copy on the card, so
      // folding case here would hide the better of the two texts.
      expect(distinctExample('¿con quién hablas?', '¿Con quién hablas?'), '¿Con quién hablas?');
      expect(distinctExample('das wasser', 'das Wasser'), 'das Wasser');
      expect(distinctExample('esta', 'está'), 'está');
      expect(distinctExample('كتابا', 'كتاباً'), 'كتاباً');
      // The joiners Persian and Urdu spell with are letters in all but name.
      expect(distinctExample('می روم', 'می\u200cروم'), 'می\u200cروم');
    });

    test('brackets and quotes inside a text stay part of it', () {
      expect(
        distinctExample(
          'میں نے صبح ٹی وی پر اخبار سنیں۔',
          'میں نے صبح ٹی وی پر اخبار سنیں۔ (المقصود: الأنباء)',
        ),
        isNotNull,
      );
      expect(distinctExample('«bonjour»', 'bonjour'), 'bonjour');
    });
  });

  group('absence', () {
    test('a missing or blank example shows nothing and breaks nothing', () {
      expect(distinctExample('warten auf', null), isNull);
      expect(distinctExample('warten auf', ''), isNull);
      expect(distinctExample('warten auf', '   '), isNull);
      expect(distinctExample(null, null), isNull);
    });

    test('an example beside a missing form is the only sentence there is', () {
      expect(distinctExample(null, 'Ich warte auf den Bus.'), 'Ich warte auf den Bus.');
      expect(distinctExample('', 'Ich warte auf den Bus.'), 'Ich warte auf den Bus.');
    });

    test('two absences are not a match, and a lone mark is not a text', () {
      expect(sameDisplayedText(null, null), isFalse);
      expect(sameDisplayedText('', '  '), isFalse);
      expect(sameDisplayedText('.', '.'), isFalse);
      expect(distinctExample('.', '.'), '.');
    });
  });

  test('the example comes back exactly as the record spells it', () {
    // The comparison decides; it does not edit. A card that printed the
    // normalised text would drop the full stop off every example it kept.
    const example = '  Ich warte auf den Bus.  ';
    expect(distinctExample('warten auf', example), example);
    expect(displayForm('Ich warte auf den Bus.'), 'Ich warte auf den Bus');
  });

  group('intendedMeaningNoteTag reads the note, not a constant', () {
    // The generator strips the brackets and ships the gloss language as
    // `l1`, so these witnesses carry both, as the card receives them.
    String tag(
      String note,
      String target, {
      bool arabicScript = false,
      String? gloss = 'ar',
      bool glossArabic = true,
      String? declared,
    }) => intendedMeaningNoteTag(
      note,
      targetTag: target,
      targetWritesArabicScript: arabicScript,
      glossTag: gloss,
      glossWritesArabicScript: glossArabic,
      declaredTag: declared,
    );

    test('an Arabic gloss on a language that does not write Arabic', () {
      expect(tag('المقصود: نحيف', 'af'), 'ar');
      expect(tag('في رسالة رسمية', 'de'), 'ar');
    });

    test('the 598 notes that are not Arabic keep their own direction', () {
      // The real shapes from the 2026-12-19 measurement: a hardcoded 'ar'
      // laid both of these out right to left.
      expect(tag('= real', 'ca'), 'ca');
      expect(tag('meaning: tall', 'en'), 'en');
      expect(tag('A un señor mayor desconocido', 'es'), 'es');
    });

    test('an Arabic gloss stays Arabic on an Arabic-script target', () {
      // Every one of the 165 measured notes on these targets is an Arabic
      // gloss like these, so the target tag would be a lie a font or a
      // voice would act on, even though direction alone cannot tell.
      expect(tag('المقصود: التقطت صورة', 'fa', arabicScript: true), 'ar');
      expect(tag('المقصود: الأنباء', 'ur', arabicScript: true), 'ar');
      expect(tag('المقصود: في كراستي', 'pa-Arab-PK', arabicScript: true), 'ar');
      // Arabic content glosses in English, and its one measured note is
      // Arabic, so the target is the candidate that matches the script.
      expect(
        tag('في رسالة رسمية', 'ar', arabicScript: true, gloss: 'en', glossArabic: false),
        'ar',
      );
    });

    test('a note matching neither candidate gets direction, not a guess', () {
      expect(tag('meaning: tall', 'ur', arabicScript: true), 'und');
      expect(tag('المقصود: نحيف', 'de', gloss: 'en', glossArabic: false), 'und-Arab');
      expect(tag('meaning: tall', 'ar', arabicScript: true, gloss: 'en', glossArabic: false), 'en');
    });

    test('a declared language wins over the script', () {
      expect(tag('meaning: tall', 'de', declared: 'en'), 'en');
      expect(tag('المقصود: نحيف', 'af', declared: '  '), 'ar');
    });
  });
}
