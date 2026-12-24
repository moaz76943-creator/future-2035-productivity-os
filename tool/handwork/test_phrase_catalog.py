"""Offline round trips for the published phrase batches."""
import csv
import io
import sys
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import Mock
from unittest.mock import patch

import w5
from phrase_catalog import ROOT, catalog, modules, render, rows_for
from phrase_columns import anchored

sys.path.insert(0, str(ROOT / 'tool/ai/packs'))
import hand
import quality
import rules


class PhraseCatalogTests(unittest.TestCase):
    def test_phrase_limits_do_not_relax_words_or_hide_unsafe_suffixes(self):
        sentence = 'We are planning a picnic in the park tomorrow afternoon'
        self.assertTrue(rules.term_problem(sentence, 'Latn'))
        self.assertTrue(quality.word_problems(sentence, 'en', 'Latn')[0])
        self.assertFalse(rules.term_problem(sentence, 'Latn', phrase=True))
        self.assertFalse(quality.word_problems(sentence, 'en', 'Latn', phrase=True)[0])
        for invalid in (sentence + '<', 'x' * 121):
            self.assertTrue(rules.term_problem(invalid, 'Latn', phrase=True))
            self.assertTrue(quality.word_problems(invalid, 'en', 'Latn', phrase=True)[0])
        pack = {'items': {'phrases.home.example': sentence, 'home.room.example': sentence}}
        errors = quality.audit_pack(pack, 'en', 'Latn', set(pack['items']))['errors']
        self.assertEqual([key for key, _ in errors], ['home.room.example'])

    def test_hand_import_preserves_long_sentences_only_for_phrases(self):
        en = 'We are planning a picnic in the park tomorrow afternoon'
        fr = 'Nous prévoyons un pique-nique au parc demain après-midi'
        with TemporaryDirectory() as root:
            folder = Path(root) / 'packs/hand'
            folder.mkdir(parents=True)
            with (folder / 'phrases_test.csv').open('w', encoding='utf8', newline='') as f:
                writer = csv.writer(f)
                writer.writerow(['branch', 'en', 'ar', 'fr'])
                for topic in ('phrases.home', 'home.room'):
                    writer.writerow([topic, en, 'نخطط لنزهة في الحديقة غدا بعد الظهر', fr])
            agent = Mock(src=root, concepts={})
            pack = {'items': {}}
            agent.load_pack.return_value = pack
            self.assertEqual(hand.import_concepts(agent), 1)
            self.assertEqual(agent.concepts['phrases.home'][hand.concept_id(en)]['en'], en)
            self.assertEqual(hand.run(agent, {'code': 'fr'}), 1)
            self.assertEqual(pack['items'], {'phrases.home.' + hand.concept_id(en): fr})

    def test_nonempty_hand_cells_pass_import_validation(self):
        index = catalog()
        for module in modules():
            scripts = {'ar': 'Arab', **module.SCRIPT}
            for i, row in enumerate(rows_for(module, index), 2):
                for code, text in zip(['ar', *module.CODES], row[2:]):
                    if not text:
                        continue
                    script = scripts[code]
                    word = quality.normalize(text, code, script)
                    reason = (rules.term_problem(word, script, phrase=True)
                              or quality.word_problems(word, code, script, phrase=True)[0])
                    self.assertFalse(reason, f'{module.__name__}:{i} {code} {reason}')

    def test_all_sources_match_csv_and_regenerate(self):
        index = catalog()
        found = set()
        for module in modules():
            name = module.__name__[7:-5]
            path = ROOT / 'packs/hand' / f'phrases_{name}.csv'
            with self.subTest(name=name):
                original = path.read_bytes()
                rows = rows_for(module, index)
                data = render(module.CODES, rows)
                parsed = list(csv.reader(io.StringIO(data.decode('utf8'), newline=''), strict=True))
                expected = list(csv.reader(io.StringIO(original.decode('utf-8-sig'), newline=''),
                                           strict=True))
                self.assertEqual(parsed[0], expected[0])
                self.assertEqual(len(parsed), len(expected))
                for i, (a, b) in enumerate(zip(parsed, expected), 1):
                    self.assertEqual(a, b, f'{path.name} record {i}')
                self.assertEqual(render(module.CODES, rows, original), original)
                found.add(path)
        self.assertEqual(found, set((ROOT / 'packs/hand').glob('phrases_[0-9]*.csv')))

    def test_grammar_is_not_degenerate_text(self):
        # The 2026-12-16 review corrected these cells and the import gates
        # then refused every one of them, so the correction could not reach
        # a pack.  Each line is ordinary grammar in its own language.
        good = [
            ('sq', 'Latn', 'Do të të dërgoj mesazh'),            # subjunctive + clitic
            ('sq', 'Latn', 'A mund të të bëj një pyetje të shpejtë'),
            ('uz', 'Latn', 'Yomgʻir yogʻayapti'),                # oʻ/gʻ are U+02BB
            ('fr', 'Latn', 'La régularité est la clé de la forme'),
            ('es', 'Latn', 'Asegúrate de hacer una copia de seguridad de tus archivos'),
            ('ar', 'Arab', 'لنذهب في نزهة مشي في الطبيعة في عطلة نهاية الأسبوع'),
            ('it', 'Latn', 'Posso prendere in prestito i tuoi appunti'),
            ('fa', 'Arab', 'شارژری داری که بتوانم قرض بگیرم'),
        ]
        for code, script, text in good:
            self.assertFalse(rules.term_problem(text, script, phrase=True), text)
            self.assertFalse(quality.word_problems(text, code, script, phrase=True)[0], text)
        # The context is narrow: a loan is still a loan, and degenerate
        # repetition still fails in the same languages.
        self.assertTrue(rules.finance_term('prestito'))
        self.assertTrue(rules.finance_term('قرض'))
        for code, script, text in [('sq', 'Latn', 'Do të të të dërgoj mesazh'),
                                   ('fr', 'Latn', 'la forme forme forme'),
                                   ('es', 'Latn', 'copia de copia de copia'),
                                   ('uz', 'Latn', 'дождь идёт')]:
            self.assertTrue(rules.term_problem(text, script, phrase=True)
                            or quality.word_problems(text, code, script, phrase=True)[0], text)

    def test_both_layouts_and_drift(self):
        self.assertEqual(w5.seeds(74, 154), w5.seeds(80, 160))
        self.assertEqual(len(w5.seeds(0, 74)), 74)
        self.assertEqual(len(w5.seeds(0, 80)), 80)
        self.assertNotIn('first of all', w5.listing(0, 74))
        self.assertIn('first of all', w5.listing(0, 80))
        with patch.object(w5, 'ALL', list(reversed(w5.ALL))):
            with self.assertRaises(ValueError):
                w5.build({}, 74, 154)
        with self.assertRaises(ValueError):
            w5.build({'ar': '002 مثال'}, 0, 1)

    def test_keyed_rows_reject_misplaced_values(self):
        def build(lang):
            return {'home': 'cup=livre'}
        for raw in ('book=livre', 'book=livre|', 'book=livre\nbook=livre'):
            with self.assertRaises(ValueError):
                anchored(['fr'], raw, build)

    def test_preserve_quotes_delimiters_and_endings(self):
        raw = ('\ufeffbranch,en,ar,fr\r\nphrases.home,book,كتاب,"livre"\n'
               'phrases.home,cup,كوب,tasse').encode()
        rows = [['phrases.home', 'book', 'كتاب', 'un "livre"'],
                ['phrases.home', 'cup', 'كوب', 'tasse']]
        self.assertEqual(render(['fr'], rows, raw), raw.replace(b'livre', b'un ""livre""'))
        rows[1][3] = 'tasse, café'
        with self.assertRaises(ValueError):
            render(['fr'], rows, raw)
        rows[1][1] = 'different'
        with self.assertRaises(ValueError):
            render(['fr'], rows, raw)
