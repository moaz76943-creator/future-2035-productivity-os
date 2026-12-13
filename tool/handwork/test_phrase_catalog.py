"""Offline round trips for the published phrase batches."""
import csv
import io
import unittest
from unittest.mock import patch

import w5
from phrase_catalog import ROOT, catalog, modules, render, rows_for
from phrase_columns import anchored


class PhraseCatalogTests(unittest.TestCase):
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
