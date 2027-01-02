import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/story_episode_display.dart';

/// What the end of an episode shows, with witnesses from the built packs.
///
/// The interesting cases are not invented ones. An Afrikaans episode
/// glosses its words in Arabic, an Arabic episode glosses in English, a
/// Belarusian hook also stands inside its own body, and every series
/// ending ships without a hook at all. A rule that tidied any of those
/// away would read as a success in a count and lose something on screen.
void main() {
  group('storyWords', () {
    test('keeps the author order and the Arabic gloss with its tag', () {
      final words = storyWords({
        'target_words': [
          {'word': 'rooibos', 'meaning_ar': 'رويبوس'},
          {'word': 'oes', 'meaning_ar': 'حصاد'},
          {'word': 'sekel', 'meaning_ar': 'منجل'},
        ],
      }, 'ar');
      expect(words.map((w) => w.word), ['rooibos', 'oes', 'sekel']);
      expect(words.first.meaning, (text: 'رويبوس', tag: 'ar'));
    });

    test('an Arabic story glosses in English, and says so in the tag', () {
      // The only language whose target words carry meaning_en. Reading it
      // as Arabic would lay the gloss out right to left and hand it to an
      // Arabic voice on the study card.
      final words = storyWords({
        'target_words': [
          {'word': 'ورشة', 'meaning_en': 'workshop'},
        ],
      }, 'ar');
      expect(words.single.meaning, (text: 'workshop', tag: 'en'));
    });

    test('a meaning language the data does not have still shows the gloss', () {
      final words = storyWords({
        'target_words': [
          {'word': 'sekel', 'meaning_ar': 'منجل'},
        ],
      }, 'de');
      expect(words.single.meaning, (text: 'منجل', tag: 'ar'));
    });

    test('a lemma the body only uses inflected is not dropped', () {
      // 782 of the 3,782 built target words do not stand verbatim in their
      // body. There is no body check here on purpose, and this pins that.
      final words = storyWords({
        'body': 'Die blare het in die son gedroog.',
        'target_words': [
          {'word': 'droog', 'meaning_ar': 'يجفّف'},
        ],
      }, 'ar');
      expect(words.single.word, 'droog');
    });

    test('an exact repeat keeps one card, a glossless word keeps its row', () {
      final words = storyWords({
        'target_words': [
          {'word': 'oes', 'meaning_ar': 'حصاد'},
          {'word': 'oes', 'meaning_ar': 'حصاد'},
          {'word': 'sekel'},
          {'word': '  '},
          {'meaning_ar': 'بلا كلمة'},
        ],
      }, 'ar');
      expect(words.map((w) => w.word), ['oes', 'sekel']);
      expect(words.last.meaning, isNull);
    });

    test('a record without target words shows none', () {
      expect(storyWords({'body': 'نص'}, 'ar'), isEmpty);
      expect(storyWords({'target_words': 'oes'}, 'ar'), isEmpty);
    });
  });

  group('storyCliffhanger', () {
    test('returns the hook, trimmed', () {
      expect(
        storyCliffhanger({'cliffhanger': '  Die kleur is nog nêrens te sien nie. '}),
        'Die kleur is nog nêrens te sien nie.',
      );
    });

    test('a hook that also stands in the body is a refrain, not a repeat', () {
      // be ST-BE-A1-01 episode 2: the line is said partway through and the
      // author chose it as the hook. Nineteen built episodes do this.
      const line = 'Мы робім вясну ў скрынцы.';
      expect(
        storyCliffhanger({'body': 'Ён сказаў: $line Потым пайшоў.', 'cliffhanger': line}),
        line,
      );
    });

    test('a series ending has no hook, and none is invented', () {
      expect(storyCliffhanger({'episode': 5, 'body': 'النهاية.'}), isNull);
      expect(storyCliffhanger({'cliffhanger': '   '}), isNull);
      expect(storyCliffhanger({'cliffhanger': 3}), isNull);
    });
  });
}
