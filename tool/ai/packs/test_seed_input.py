"""Offline checks for list exports and seed validation."""
import csv
import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))
import seed_input
import rules


class SeedTests(unittest.TestCase):
    def test_pack_only_scripts(self):
        for script in ('Ethi', 'Mymr', 'Khmr'):
            self.assertTrue(rules.term_problem('garden', script))
        self.assertFalse(seed_input.wrong_script('ja', 'Tシャツ'))
        self.assertFalse(seed_input.wrong_script('fr', 'école'))
        self.assertFalse(seed_input.wrong_script('ru', 'SIM-карта'))
        self.assertTrue(seed_input.wrong_script('fr', 'φotographie'))

    def test_ignore_mismatched_and_reserved_fields(self):
        with tempfile.TemporaryDirectory() as root:
            path = Path(root) / 'packs/seed/list.csv'
            path.parent.mkdir(parents=True)
            with path.open('w', encoding='utf-8-sig', newline='') as stream:
                csv.writer(stream).writerows([
                    ['lang', 'main', 'sub', 'ar', 'target', 'pron'],
                    ['fr', 'home', 'room', 'باب', 'porte', 'legacy'],
                    ['fr', 'home', 'room', 'باب', 'дверь', ''],
                ])
            self.assertEqual(seed_input.read_seeds(root), {'fr': {('home.room', 'باب'): ('porte', '')}})

    def test_export_preserves_order_and_source(self):
        with tempfile.TemporaryDirectory() as root:
            path, out = Path(root) / 'fr.json', Path(root) / 'out.json'
            data = {'lang': 'fr', 'count': 4, 'items': [
                {'id': 1, 'target': 'porte'}, {'id': 2, 'target': 'дверь'},
                {'id': 3, 'target': 'table', 'pron': 'legacy'}, {'id': 4, 'target': 'livre'}]}
            raw = json.dumps(data)
            path.write_text(raw, encoding='utf-8')
            self.assertEqual(seed_input.stage_list(path, out), 2)
            self.assertEqual(path.read_text(encoding='utf-8'), raw)
            result = json.loads(out.read_bytes())
            self.assertEqual(result['items'], [data['items'][0], data['items'][3]])
            self.assertEqual(result['count'], 2)
            self.assertEqual(list(result), list(data))
