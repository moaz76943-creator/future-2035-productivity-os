#!/usr/bin/env python3
"""Mutations for the literal-text guard in check_l10n, in both directions.

    python3 tool/test_check_l10n.py

Every defect below is paired with the nearest string a reader is meant to
see, because a guard that only ever says no gets switched off. The bases are
real ARB values wherever one exists, including the two Vietnamese share
texts that shipped a literal \\n until 2026-12-19.
"""
import json, pathlib, sys, unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from check_l10n import OVERLAYS, ROOT, denominator, icu, literal_checks  # noqa: E402
from l10n_integrity import duplicate_keys, gen_staleness, stale_same_as_english, wrong_script  # noqa: E402

L10N = ROOT / 'lib' / 'l10n'
ARB = {p.stem[4:]: json.loads(p.read_text(encoding='utf-8')) for p in L10N.glob('app_*.arb')}
EN = ARB['en']

def check(loc, key, value=None, english=None):
    english = EN[key] if english is None else english
    return literal_checks(loc, key, ARB[loc][key] if value is None else value,
                          english, icu(english)[0])

class Guard(unittest.TestCase):
    def bad(self, loc, key, value=None, english=None):
        errors, _ = check(loc, key, value, english)
        self.assertTrue(errors, f'{loc} {key} {value!r} passed and should not have')
        return errors

    def good(self, loc, key, value=None, english=None):
        errors, reviews = check(loc, key, value, english)
        self.assertEqual((errors, reviews), ([], []), f'{loc} {key} {value!r}')

    def look(self, loc, key, value=None, english=None):
        errors, reviews = check(loc, key, value, english)
        self.assertEqual(errors, [], f'{loc} {key} {value!r} failed the gate')
        self.assertTrue(reviews, f'{loc} {key} {value!r} asked for no reader')

    def test_the_vietnamese_that_started_this(self):
        old = ('Vừa hoàn thành phiên tập trung {minutes} phút không xao nhãng trên '
               'Deep Focus 🎯\\nBộ hẹn giờ học offline, thẻ ghi nhớ thông minh và '
               'công cụ lập kế hoạch hằng ngày:')
        self.assertIn('literal escape', ' '.join(self.bad('vi', 'engageShareAchievement', old)))
        self.good('vi', 'engageShareAchievement')   # the same text with a real break
        self.good('vi', 'engageShareNotes')

    def test_json_escaping_is_not_the_defect(self):
        # What sits in the file. json.loads turns every one of these into the
        # character itself, so the guard must never see them as escapes.
        raw = r'"Line one\nLine \"two\", café, 100% — {count} cards"'
        value = json.loads(raw)
        self.assertNotIn('\\', value)
        self.good('en', 'deckCards', value, 'Line one\nLine two {count}')
        # Double the backslash in the file and the reader gets the two characters.
        self.bad('en', 'deckCards', json.loads(r'"Line one\\nLine two {count}"'),
                 'Line one\nLine two {count}')

    def test_every_escape_spelling(self):
        for escape in (r'\n', r'\t', r'\r', r'\"', r"\'", r'\\', r'\/', r'\b', r'\f',
                       r'\v', r'\0', r'\u00e9', r'\u{1F600}', r'\x41'):
            self.bad('de', 'actionMore', f'Mehr{escape}davon')
        self.look('de', 'actionMore', r'C:\Users\Datei')   # a path wants a reader
        self.good('de', 'actionMore', 'Mehr davon')

    def test_markup_and_foreign_format(self):
        for value in ('Tom &amp; Jerry', 'l&#39;heure', 'a&nbsp;b', '<b>Fett</b>',
                      'Zeile<br/>zwei', '<span class="x">Text</span>', '**Fett**',
                      '__Fett__', 'Tippe `TODO:` ein', 'Siehe [Hilfe](https://x.example)',
                      '## Überschrift', 'Text\n- [ ] Aufgabe', 'Text\n> Zitat',
                      '%s Karten', '%1$s von %2$s', '$count Karten', '${count} Karten'):
            self.bad('de', 'actionMore', value, 'Text' if '\n' not in value else 'A\nB')
        for value in ('$5 im Monat', '50% fertig', '1 < 2 und 3 > 2', 'x<y',
                      'Zum Beispiel https://api.example.com/v1', '24/7 bereit',
                      'Fokus/Pause', "Speel 'n oudiolêer"):
            self.good('de', 'actionMore', value)

    def test_the_markdown_the_app_means(self):
        for loc in ('en', 'ar', 'ja', 'fr'):
            for key in ('tplLectureBody', 'tplBookBody', 'tplJournalBody', 'tplWeekBody'):
                if key in ARB[loc]:
                    self.good(loc, key)
        self.good('ar', 'notesTagFilter')          # #{tag}
        self.good('ar', 'notesBacklinksEmpty')     # [[{title}]]
        self.good('ar', 'assistantExtractHint')    # a quoted "- [ ]" and TODO:
        self.good('en', 'assistantEndpointHelp')

    def test_invisible_characters(self):
        for c in ('\x07', '\x00', '\t', '\r', '\x1b', '\u202e', '\u202a',
                  '\ufeff', '\u00ad', '\ufffd', '\ud800'):
            self.bad('de', 'actionMore', f'Mehr{c}davon')
        self.look('de', 'actionMore', 'Mehr\u2060davon')
        self.look('de', 'actionMore', 'Mehr\ue000davon')
        # Joiners and marks that carry meaning here, read from the real files.
        self.good('fa', 'moduleProjects')          # zero-width non-joiner
        self.good('ar', 'importCardsHint')         # right-to-left mark
        si = next(k for k, v in ARB['si'].items() if isinstance(v, str) and '\u200d' in v)
        self.good('si', si)
        fr = next(k for k, v in ARB['fr'].items() if isinstance(v, str) and '\u202f' in v)
        self.good('fr', fr)                        # narrow no-break space before ?

    def test_space_at_the_ends(self):
        self.bad('de', 'actionMore', ' Mehr')
        self.bad('de', 'actionMore', 'Mehr ')
        self.bad('de', 'actionMore', 'Mehr\n', 'More')
        self.bad('de', 'habitsListSeparator', ',  ')
        self.bad('de', 'habitsListSeparator', ' , ')
        self.bad('en', 'tplBookBody', EN['tplBookBody'].rstrip() + ' ')
        self.good('en', 'habitsListSeparator')     # ', '
        self.good('ar', 'habitsListSeparator')     # '، '
        self.good('ja', 'habitsListSeparator')     # '、' wants no space
        self.look('de', 'actionMore', 'Mehr  davon')
        self.look('vi', 'engageShareAchievement',
                  ARB['vi']['engageShareAchievement'].replace('\n', ' '))

    def test_braces_that_hold_nothing_real(self):
        cards = EN['deckCards']
        self.bad('ar', 'deckCards', '{count} {عدد} بطاقة')     # placeholders() saw {count}
        self.bad('de', 'actionMore', 'Mehr {منها}')             # English has no brace
        # 'Mehr {davon}' is main()'s placeholder comparison, not this guard's.
        self.bad('de', 'actionMore', 'Mehr {0}')
        self.bad('de', 'actionMore', 'Mehr {}')
        self.bad('de', 'actionMore', 'Mehr }')
        self.bad('de', 'deckCards', cards.replace('plural', 'Plural'))
        self.bad('de', 'deckCards', cards.replace('plural', 'جمع'))
        self.bad('de', 'deckCards', '{count, plural}')
        self.bad('de', 'deckCards', '{count, plural, other{Karten}')
        self.bad('de', 'deckCards', '{count, plural, =1} other{Karten}}')
        self.good('ar', 'deckCards')               # six real categories
        self.good('ja', 'deckCards')

    def test_icu_must_match_english(self):
        icons, repeat = EN['projectIconName'], EN['repeatSummaryEveryN']
        self.bad('fr', 'projectIconName', icons.replace('spark{', 'etincelle{'))
        self.bad('fr', 'projectIconName', icons.replace(' other{Icon}', ''))
        self.bad('fr', 'projectIconName', '{name}')
        self.bad('de', 'deckCards', '{count} Karten')                    # plural dropped
        self.bad('de', 'deckCards', EN['deckCards'] + ' {count, plural, other{x}}')
        self.bad('de', 'deckCards', '{count, plural, other{a} other{b}}')
        self.bad('de', 'repeatSummaryEveryN',
                 repeat.replace('{count, plural, =1{Every day} other{Every {count} days}}',
                                '{count} Tage', 1))                      # one nested plural gone
        self.look('de', 'deckCards', '{count, plural, =0{} other{{count} Karten}}')
        for loc in ('ar', 'ru', 'sl', 'lv', 'fr', 'ja'):
            self.good(loc, 'repeatSummaryEveryN')
            self.good(loc, 'projectIconName')
        # A language may put two constructs the other way round.
        english = '{a, plural, other{{a} cards}} in {b, plural, other{{b} decks}}'
        self.good('de', 'deckCards',
                  '{b, plural, other{{b} Stapel}} mit {a, plural, other{{a} Karten}}', english)

    def test_two_endings_want_a_reader(self):
        # The gender pass of 2026-12-19 said these three without a gendered
        # subject, so their old texts ride here as mutations instead.
        self.look('cs', 'gameShareChallenge',
                  'V "{game}" jsem měl(a) {right} z {total}. Porazíš mě?')
        self.look('pl', 'engageShareBadge',
                  'Zdobyłem(-łam) odznakę „{badge}” w Deep Focus 🏅\n'
                  'Zbuduj nawyk skupienia za darmo:')
        self.look('sl', 'gameShareChallenge',
                  'V "{game}" sem dosegel/-a {right} od {total}. Me lahko premagaš?')
        self.good('cs', 'gameShareChallenge')
        self.good('pl', 'engageShareBadge')
        self.good('sl', 'gameShareChallenge')
        self.good('is', 'tplJournalBody')
        self.look('hu', 'soundsDeleteMix')         # a(z), a convention some accept
        self.look('ru', 'actionMore', 'Ты завершил(а) сессию')
        self.look('hr', 'actionMore', 'Upravo završio/la sesiju')
        self.good('ko', 'taskEstimateMinutes')     # 시간(분), an accepted record
        self.good('ko', 'goalsDescription')
        self.good('sr', 'engageShareAchievement')  # said without a subject

    def test_the_whole_corpus_has_no_errors(self):
        errors, reviews = [], []
        for loc, data in sorted(ARB.items()):
            for key, value in data.items():
                if key.startswith('@') or not isinstance(value, str) or key not in EN:
                    continue
                found, look = check(loc, key)
                errors += [f'{loc} {key}: {e}' for e in found]
                reviews += [(loc, key) for _ in look]
        self.assertEqual(errors, [])
        # Named so that a new one has to be read rather than absorbed.
        # What is left is convention, not gender: Hungarian a(z) before a
        # placeholder and Korean 이(가) after one. The eight gendered lines
        # this list once carried were rephrased in the 2026-12-19 gender pass.
        self.assertEqual(sorted(reviews), [
            ('hu', 'autoBackupConfirm'), ('hu', 'gameShareChallenge'),
            ('hu', 'soundsDeleteMix'), ('ko', 'flashcardsDuplicateMessage')])

class Denominator(unittest.TestCase):
    """The gate's own summary line, which taught every report a false product."""

    def counts(self):
        return {loc: len([k for k in d if not k.startswith('@')]) for loc, d in ARB.items()}

    def test_the_real_corpus_is_never_a_product(self):
        counts, keys = self.counts(), len([k for k in EN if not k.startswith('@')])
        line = denominator(counts, OVERLAYS, keys)
        self.assertIn(f"{len(counts) - len(OVERLAYS)} full x {keys:,} template keys", line)
        self.assertIn(f"{len(OVERLAYS)} deltas holding "
                      f"{sum(counts[l] for l in OVERLAYS):,} differing values", line)
        self.assertIn(f"{sum(counts.values()):,} stored values", line)
        self.assertIn(f"Not {len(counts)} x {keys:,}.", line)
        self.assertNotIn("locales x", line)
        for loc in OVERLAYS:      # each delta named with its own size
            self.assertIn(f"{loc} {counts[loc]}", line)

    def test_a_delta_that_grows_changes_the_sentence(self):
        counts, keys = self.counts(), len([k for k in EN if not k.startswith('@')])
        counts['pt_PT'] += 7
        line = denominator(counts, OVERLAYS, keys)
        self.assertIn(f"pt_PT {counts['pt_PT']}", line)
        self.assertIn(f"{sum(counts.values()):,} stored values", line)

    def test_a_full_file_that_stops_being_full_is_said_out_loud(self):
        # The old line would have printed the same product either way.
        line = denominator({'en': 10, 'de': 9, 'en_GB': 2}, {'en_GB': 'en'}, 10)
        self.assertIn("they are not all complete", line)
        self.assertNotIn("2 full x 10", line)
        self.assertIn("21 stored values, 8 inherited", line)

    def test_no_deltas_no_invention(self):
        line = denominator({'en': 10, 'de': 10}, {}, 10)
        self.assertIn("2 files = 2 full x 10 template keys; 20 stored values, 0 inherited", line)
        self.assertNotIn("deltas holding", line)


class Integrity(unittest.TestCase):
    """Mutations for the 2027-01-01 blind spots, each paired with its
    nearest legitimate string so the guard cannot learn to say no to all."""

    def test_duplicate_json_key_is_named(self):
        self.assertEqual(duplicate_keys('{"a": "1", "b": "2", "a": "3"}'), ['a'])
        self.assertEqual(duplicate_keys('{"a": "1", "b": "2"}'), [])

    def test_wrong_script_contamination(self):
        # The live defect: Arabic U+0627 inside a Georgian word.
        bad = '{count, plural, =1{ტეგი {tag} დაემატا 1 ბარათს} other{ტეგი {tag} დაემატა {count} ბარათს}}'
        self.assertTrue(wrong_script('ka', 'Geor', 'flashcardsTagAdded', bad))
        self.assertEqual(wrong_script('ka', 'Geor', 'flashcardsTagAdded',
                                      ARB['ka']['flashcardsTagAdded']), [])
        # Latin brand text is legitimate in every script; danda is shared.
        self.assertEqual(wrong_script('ar', 'Arab', 'appName', 'Deep Focus'), [])
        self.assertEqual(wrong_script('bn', 'Beng', 'x', 'শেষ।'), [])
        # Banned scripts are wrong everywhere, including in Latin locales.
        self.assertTrue(wrong_script('en', 'Latn', 'x', 'שלום'))
        self.assertTrue(wrong_script('de', 'Latn', 'x', 'ሰላም'))

    def test_uzbek_apostrophe_codepoint(self):
        self.assertTrue(wrong_script('uz', 'Latn', 'x', 'Maʼlumot'))
        self.assertEqual(wrong_script('uz', 'Latn', 'x', 'Maʻlumot'), [])

    def test_stale_allowlist_records(self):
        import tempfile
        with tempfile.TemporaryDirectory() as td:
            p = pathlib.Path(td) / 'lib' / 'l10n'
            p.mkdir(parents=True)
            (p / 'same_as_english.json').write_text(json.dumps(
                {'de': ['gone', 'nowTranslated', 'stillSame'], 'xx': ['a']}),
                encoding='utf-8')
            errors = stale_same_as_english(
                td, {'nowTranslated': 'Yes', 'stillSame': 'No'},
                {'de': {'nowTranslated': 'Ja', 'stillSame': 'No'}})
        self.assertEqual(len(errors), 3, errors)

    def test_gen_staleness(self):
        import tempfile
        with tempfile.TemporaryDirectory() as td:
            gen = pathlib.Path(td) / 'lib' / 'l10n' / 'gen'
            gen.mkdir(parents=True)
            (gen / 'app_localizations.dart').write_text(
                "abstract class AppLocalizations {\n"
                "  static const List<Locale> supportedLocales = <Locale>[\n"
                "    Locale('en'), Locale('en', 'GB'),\n"
                "    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),\n"
                "  ];\n"
                "  String get appName;\n"
                "  String navHome(String x);\n}\n", encoding='utf-8')
            self.assertEqual(gen_staleness(td, ['appName', 'navHome'],
                                           ['en', 'en_GB', 'zh_Hant']), [])
            errors = gen_staleness(td, ['appName', 'navHome', 'newKey'],
                                   ['en', 'en_GB', 'zh_Hant', 'ceb'])
            self.assertEqual(len(errors), 2, errors)

    def test_real_corpus_has_no_contamination(self):
        manifest = json.loads((L10N / 'languages.json').read_text(encoding='utf-8'))
        scripts = {row['code']: row['script'] for row in manifest}
        errors = []
        for loc, data in sorted(ARB.items()):
            raw = (L10N / f'app_{loc}.arb').read_text(encoding='utf-8')
            errors += [f'{loc} duplicate {k}' for k in duplicate_keys(raw)]
            for key, value in data.items():
                if not key.startswith('@') and isinstance(value, str):
                    errors += wrong_script(loc, scripts[loc], key, value)
        self.assertEqual(errors, [])
        self.assertEqual(stale_same_as_english(ROOT, EN, ARB), [])


if __name__ == '__main__':
    unittest.main(verbosity=2)
