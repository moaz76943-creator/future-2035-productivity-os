import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/blank_token.dart';

/// The 23 adposition/example pairs the apostrophe measurement of 2026-12-19
/// found losing their question when the example alone changed tool
/// (full_review/APOSTROPHE_MEASURE.md), with the blank each one shipped.
/// They are real content, not invented sentences: Catalan, both Frenches,
/// Punjabi, Swahili and Ukrainian, every one of them a form whose mark is
/// part of the spelling being taught.
const _witnesses = <(String, String, String, String, String)>[
  (
    'ca',
    'PRP0050-ca',
    'd\'acord amb',
    'Estic d\'acord amb tu en gairebé tot.',
    'Estic ___ tu en gairebé tot.',
  ),
  (
    'ca',
    'PRP0069-ca',
    'a l\'esquerra de',
    'Gira pel carrer que hi ha a l\'esquerra de la font.',
    'Gira pel carrer que hi ha ___ la font.',
  ),
  (
    'fr',
    'PRP0032-fr',
    'jusqu\'à',
    'Nous attendrons jusqu\'à demain pour décider.',
    'Nous attendrons ___ demain pour décider.',
  ),
  (
    'fr',
    'PRP0032-fr',
    'jusqu\'à',
    'Ils ont marché jusqu\'à la gare sans s\'arrêter.',
    'Ils ont marché ___ la gare sans s\'arrêter.',
  ),
  (
    'fr',
    'PRP0032-fr',
    'jusqu\'à',
    'J\'ai lu le livre jusqu\'à la page cinquante.',
    'J\'ai lu le livre ___ la page cinquante.',
  ),
  (
    'fr',
    'PRP0049-fr',
    'à l\'extérieur de',
    'Les enfants jouent à l\'extérieur de la maison.',
    'Les enfants jouent ___ la maison.',
  ),
  (
    'fr',
    'PRP0060-fr',
    'à l\'aide de',
    'Nous avons trouvé le chemin à l\'aide de la carte.',
    'Nous avons trouvé le chemin ___ la carte.',
  ),
  (
    'fr',
    'PRP0063-fr',
    'à l\'égard de',
    'Il se montre patient à l\'égard de ses élèves.',
    'Il se montre patient ___ ses élèves.',
  ),
  (
    'fr',
    'PRP0063-fr',
    'à l\'égard de',
    'L\'entreprise a des obligations à l\'égard de ses clients.',
    'L\'entreprise a des obligations ___ ses clients.',
  ),
  (
    'fr',
    'PRP0070-fr',
    'à l\'exception de',
    'Tous sont venus à l\'exception de Marie.',
    'Tous sont venus ___ Marie.',
  ),
  (
    'fr_CA',
    'PRP0032-fr_CA',
    'jusqu\'à',
    'On a roulé jusqu\'à Rimouski sans nous arrêter.',
    'On a roulé ___ Rimouski sans nous arrêter.',
  ),
  (
    'fr_CA',
    'PRP0049-fr_CA',
    'à l\'extérieur de',
    'Ils habitent à l\'extérieur de la ville, près des champs.',
    'Ils habitent ___ la ville, près des champs.',
  ),
  (
    'fr_CA',
    'PRP0060-fr_CA',
    'à l\'aide de',
    'On a traversé le champ à l\'aide de raquettes.',
    'On a traversé le champ ___ raquettes.',
  ),
  (
    'fr_CA',
    'PRP0063-fr_CA',
    'à l\'égard de',
    'Plusieurs résidents restent prudents à l\'égard de ce projet de pont.',
    'Plusieurs résidents restent prudents ___ ce projet de pont.',
  ),
  (
    'fr_CA',
    'PRP0070-fr_CA',
    'à l\'exception de',
    'Toutes les rues sont déneigées, à l\'exception de quelques ruelles.',
    'Toutes les rues sont déneigées, ___ quelques ruelles.',
  ),
  (
    'fr_CA',
    'PRP0070-fr_CA',
    'à l\'exception de',
    'Le français domine partout ici, à l\'exception de quelques quartiers.',
    'Le français domine partout ici, ___ quelques quartiers.',
  ),
  (
    'pa',
    'PRP0074-pa',
    'ਦੇ ਤੌਰ \'ਤੇ',
    'ਉਹ ਮੀਟਿੰਗ ਵਿੱਚ ਮਹਿਮਾਨ ਦੇ ਤੌਰ \'ਤੇ ਆਏ ਸਨ।',
    'ਉਹ ਮੀਟਿੰਗ ਵਿੱਚ ਮਹਿਮਾਨ ___ ਆਏ ਸਨ।',
  ),
  (
    'pa',
    'PRP0083-pa',
    'ਦੇ ਆਧਾਰ \'ਤੇ',
    'ਨਤੀਜਿਆਂ ਦੇ ਆਧਾਰ \'ਤੇ ਨਵੀਂ ਯੋਜਨਾ ਬਣਾਈ ਗਈ।',
    'ਨਤੀਜਿਆਂ ___ ਨਵੀਂ ਯੋਜਨਾ ਬਣਾਈ ਗਈ।',
  ),
  (
    'pa',
    'PRP0083-pa',
    'ਦੇ ਆਧਾਰ \'ਤੇ',
    'ਆਪਣੇ ਤਜਰਬੇ ਦੇ ਆਧਾਰ \'ਤੇ ਉਸ ਨੇ ਇਹ ਰਸਤਾ ਚੁਣਿਆ।',
    'ਆਪਣੇ ਤਜਰਬੇ ___ ਉਸ ਨੇ ਇਹ ਰਸਤਾ ਚੁਣਿਆ।',
  ),
  (
    'sw',
    'PRP0063-sw',
    'ng\'ambo ya',
    'Kijiji kingine kiko ng\'ambo ya mto.',
    'Kijiji kingine kiko ___ mto.',
  ),
  (
    'sw',
    'PRP0063-sw',
    'ng\'ambo ya',
    'Tulivuka daraja kwenda ng\'ambo ya mto.',
    'Tulivuka daraja kwenda ___ mto.',
  ),
  (
    'uk',
    'PRP0059-uk',
    'у зв\'язку з',
    'Вона часто подорожує у зв\'язку з роботою.',
    'Вона часто подорожує ___ роботою.',
  ),
  (
    'uk',
    'PRP0059-uk',
    'у зв\'язку з',
    'Бібліотека переїжджає в нове приміщення; у зв\'язку з цим видача книг тимчасово зупинена.',
    'Бібліотека переїжджає в нове приміщення; ___ цим видача книг тимчасово зупинена.',
  ),
];

const _marks = {
  0x27,
  0x2019,
  0x2018,
  0x201B,
  0x02BC,
  0x02BB,
  0x02BD,
  0x60,
  0xB4,
  0x02B9,
  0x02CA,
  0x02CB,
  0xA78C,
  0xFF07,
  0x055A,
  0x1FBD,
  0x1FBF,
};

/// The same text from another keyboard: every mark takes [to], nothing else
/// moves.
String _reencode(String s, int to) =>
    String.fromCharCodes(s.runes.map((r) => _marks.contains(r) ? to : r));

String _unmarked(String s) => String.fromCharCodes(s.runes.where((r) => !_marks.contains(r)));

void main() {
  group('blankToken and the apostrophe encoding', () {
    test('the 23 measured questions survive the example changing tool', () {
      expect(_witnesses, hasLength(23));
      for (final (lang, id, adposition, example, shipped) in _witnesses) {
        expect(blankToken(example, adposition, lang: lang), shipped, reason: id);
        // The mutation that used to lose them: the example alone re-encoded
        // to what smart quotes produce, the adposition left as it shipped.
        // What comes back is the record's own spelling outside the blank,
        // smart quotes and all, not a folded sentence nobody wrote.
        expect(
          blankToken(_reencode(example, 0x2019), adposition, lang: lang),
          _reencode(shipped, 0x2019),
          reason: '$id example alone',
        );
      }
    });

    test('either field may carry any keyboard, in both directions', () {
      for (final (lang, id, adposition, example, shipped) in _witnesses) {
        for (final kb in [0x27, 0x2019, 0x2018, 0x02BC, 0x60]) {
          expect(
            blankToken(_reencode(example, kb), adposition, lang: lang),
            _reencode(shipped, kb),
            reason: '$id example U+${kb.toRadixString(16)}',
          );
          expect(
            blankToken(example, _reencode(adposition, kb), lang: lang),
            shipped,
            reason: '$id adposition U+${kb.toRadixString(16)}',
          );
          // Decision 37 may still settle the whole content on another
          // encoding; the question does not ride on which one it picks.
          expect(
            blankToken(_reencode(example, kb), _reencode(adposition, kb), lang: lang),
            _reencode(shipped, kb),
            reason: '$id wholesale U+${kb.toRadixString(16)}',
          );
        }
      }
    });

    test('presence still counts: no mark proves no marked form', () {
      for (final (lang, id, adposition, example, _) in _witnesses) {
        expect(blankToken(_unmarked(example), adposition, lang: lang), isNull, reason: id);
      }
      expect(blankToken('пять і шість', "п'ять", lang: 'uk'), isNull);
      expect(blankToken('я пю воду', "п'ю", lang: 'uk'), isNull);
      expect(blankToken('lécole est là', "l'école", lang: 'fr'), isNull);
      // And the other way round: the unmarked word is not inside the marked
      // one waiting to be blanked.
      expect(blankToken("п'ять і шість", 'пять', lang: 'uk'), isNull);
    });

    test('the mark joins words, whatever encoded it', () {
      // The one shipped pair this changes. `від` used to be blanked inside
      // `від'їхав`, so the check asked about a verb's first letters and the
      // real preposition later in the sentence was never the question.
      const uk = 'Автобус від\'їхав від зупинки о восьмій годині.';
      for (final kb in [0x27, 0x2019, 0x02BC]) {
        expect(
          blankToken(_reencode(uk, kb), 'від', lang: 'uk'),
          _reencode('Автобус від\'їхав ___ зупинки о восьмій годині.', kb),
          reason: 'U+${kb.toRadixString(16)}',
        );
      }
      expect(blankToken("jusqu'à demain", 'à', lang: 'fr'), isNull);
      // A token that carries the mark at its own edge is still a whole token.
      expect(
        blankToken("Die kinders staan in 'n ry.", "'n", lang: 'af'),
        'Die kinders staan in ___ ry.',
      );
      expect(
        blankToken('Die kinders staan in ’n ry.', "'n", lang: 'af'),
        'Die kinders staan in ___ ry.',
      );
    });

    test('Uzbek keeps its two letters, and a typed mark finds them', () {
      // Typed with a plain apostrophe, found in the content's own letters,
      // and the sentence comes back with those letters still in it.
      expect(blankToken('Bu qoʻl bilan yozilgan.', "qo'l", lang: 'uz'), 'Bu ___ bilan yozilgan.');
      expect(blankToken('Soʻzning maʼnosi aniq.', "ma'nosi", lang: 'uz'), 'Soʻzning ___ aniq.');
      expect(blankToken('Bu qol bilan yozilgan.', 'qoʻl', lang: 'uz'), isNull);
    });

    test('the old refusals stand', () {
      expect(blankToken('im Haus', 'in', lang: 'de'), isNull);
      expect(blankToken('in einem Haus', 'in', lang: 'de'), '___ einem Haus');
      expect(blankToken('anything', ''), isNull);
      expect(blankToken('', 'in'), isNull);
    });
  });
}
