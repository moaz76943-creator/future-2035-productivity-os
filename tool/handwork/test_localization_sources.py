"""Offline, isolated tests of localization and phrase source updates."""
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import phrase_seed_io

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import en_strings


class SourcesTest(unittest.TestCase):
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.root = Path(work.name)
        self.part = self.root / 'tool/handwork'
        self.table = self.root / 'tool/taxonomy/phrase_rows.json'
        self.part.mkdir(parents=True)
        self.table.parent.mkdir()
        self.wave = self.part / 'w5_seeds.json'
        raw = json.dumps({'intro': ['A1|hello']}, indent=0).encode()
        self.wave.write_bytes(raw)
        self.table.write_bytes(raw + b'\n')

    def test_noop_and_preserve_order(self):
        self.write({})
        self.assertTrue(self.wave.read_bytes().endswith(b'}'))
        self.write({'intro': ['A1|hi']})
        self.write({'intro': ['A1|hi']})
        for path in [self.wave, self.table]:
            self.assertEqual(json.loads(path.read_bytes()), {'intro': ['A1|hello', 'A1|hi']})
        with self.assertRaises(ValueError):
            self.write({'other': ['A2|hi']})
        self.assertTrue(self.table.read_bytes().endswith(b'\n'))

    def write(self, rows):
        phrase_seed_io.append_rows(self.root, 'w5', rows)

    def test_roll_back_if_second_replace_fails(self):
        original = self.table.read_bytes(), self.wave.read_bytes()
        swap = phrase_seed_io.os.replace

        def fail_wave(src, dst):
            if dst == self.wave:
                raise OSError('test failure')
            swap(src, dst)

        with patch.object(phrase_seed_io.os, 'replace', fail_wave), self.assertRaises(OSError):
            self.write({'intro': ['A2|good day']})
        self.assertEqual((self.table.read_bytes(), self.wave.read_bytes()), original)

    def test_append_english_only_and_keep_unknown_metadata(self):
        path = self.root / 'app_en.arb'
        current = b'\xef\xbb\xbf{\r\n  "@@locale": "en",\r\n  "label": "Now",\r\n  "@label": {"note":"keep"}\r\n}\r\n'
        path.write_bytes(current)
        parts = self.root / 'strings'
        parts.mkdir()
        entries = {'label': {'text': 'Old'}, 'cardsCount': {
            'text': '{n} cards', 'desc': 'Study cards', 'placeholders': {'n': 'int'}}}
        (parts / 'cards.json').write_text(json.dumps(entries))
        merged = en_strings.generate(path, parts)
        self.assertEqual(merged['label'], 'Now')
        self.assertEqual(merged['@cardsCount']['placeholders']['n']['type'], 'int')
        after = path.read_bytes()
        self.assertTrue(after.startswith(current[:-5]))
        self.assertNotIn(b'\n', after.replace(b'\r\n', b''))
        en_strings.generate(path, parts)
        self.assertEqual(path.read_bytes(), after)
        (parts / 'other.json').write_text(json.dumps(entries))
        with self.assertRaises(ValueError):
            en_strings.generate(path, parts)
        self.assertEqual(path.read_bytes(), after)

    def test_new_beginner_seed_cannot_move_published_rows(self):
        for batch in ('w5', 'w6'):
            path = Path(__file__).with_name(f'{batch}_seeds.json')
            data = json.loads(path.read_bytes())
            before = phrase_seed_io.ordered_seeds(batch, data)
            data['intro'].append('A1|new example')
            self.assertEqual(before, phrase_seed_io.ordered_seeds(batch, data)[:-1])
            data['intro'].reverse()
            with self.assertRaises(ValueError):
                phrase_seed_io.ordered_seeds(batch, data)

    def test_current_app_keys_retained(self):
        current = json.loads(en_strings.ARB.read_bytes())
        result = en_strings.merge(current, en_strings.FRAGMENTS)
        self.assertEqual(current, result)
        self.assertEqual(len(en_strings.S), len([k for k in current if not k.startswith('@')]))
