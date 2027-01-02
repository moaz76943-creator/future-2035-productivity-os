"""Scope, conflict and checkpoint tests using isolated files."""
import csv
import io
import json
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from unittest.mock import patch

import run
from tool.audit.coverage import Coverage, phrase_conflicts, show


class CoverageTest(unittest.TestCase):
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.root = Path(work.name)
        self.hand = self.root / 'packs/hand'
        self.hand.mkdir(parents=True)
        self.out = self.root / '.audit'
        (self.out / 'cache').mkdir(parents=True)

    def write(self, name, entry):
        f = self.hand / (name + '.csv')
        f.write_text('branch,en,ar,fr\n' + entry + '\n', encoding='utf-8-sig')
        return f

    def test_conflicts_match_section_and_key(self):
        one = self.write('first', 'phrases.class,read,اقرأ,lire')
        two = self.write('second', 'phrases.class,read,اكتب,')
        self.write('other', 'phrases.library,read,مطالعة,')
        self.write('ignored', 'phrases.class,read,,')
        result = phrase_conflicts(self.root)
        self.assertEqual(set(result), {one, two})
        self.assertEqual(result[two], [[2, 'ar', 'vocabulary', 'phrase-hint-conflict']])
        self.write('second', 'phrases.class,read,اقرأ,')
        self.assertFalse(phrase_conflicts(self.root))

    def test_independent_status_and_coverage(self):
        stats = Coverage()
        for folder in ('backup', 'hand', 'held'):
            name = f'packs/{folder}/x.csv'
            stats.file(name, ['example'])
            stats.chunk(name, 'flagged', 'reviewed')
            stats.chunk(name, 'passed', 'pending')
        stats.write(self.out)
        with (self.out / 'coverage.csv').open(encoding='utf8') as f:
            rows = list(csv.DictReader(f))
        self.assertEqual(len(rows), 3)
        for row in rows:
            self.assertEqual(row['chunks'], '2')
            self.assertEqual(row['passed_chunks'], '1')
            self.assertEqual(row['reviewed_chunks'], '1')
            self.assertEqual(row['pending_chunks'], '1')
        with redirect_stdout(io.StringIO()) as display:
            show(self.out)
        self.assertIn('packs/held', display.getvalue())

    def test_recovery_and_cross_file_invalidation(self):
        one = self.write('one', 'phrases.class,book,كتاب,livre')
        two = self.write('two', 'phrases.class,book,كتاب,')
        ledger = self.root / 'reviews.tsv'
        content = run.Content()
        with patch.multiple(run, ROOT=self.root, OUT=self.out, REVIEWS=ledger,
                            inputs=lambda: [one, two]), redirect_stdout(io.StringIO()):
            self.assertFalse(run.report(content, 'v1', False))
            cached, hit = run.cached(one, content, 'v1', False)
            self.assertTrue(hit)
            name = one.relative_to(self.root).as_posix()
            token = cached['hashes'][0]
            ledger.write_text(f'{name}\t1\t{token}\n', encoding='utf8')
            self.write('two', 'phrases.class,book,قلم,')
            self.assertTrue(run.report(content, 'v1', False))
            with (self.out / 'progress.csv').open(encoding='utf8') as stream:
                first = next(csv.DictReader(stream))
            self.assertEqual((first['machine'], first['meaning']), ('flagged', 'reviewed'))
            self.write('one', 'phrases.class,book,قلم,livre')
            self.assertTrue(run.report(content, 'v1', False))
            totals = json.loads((self.out / 'summary.json').read_bytes())['totals']
            self.assertEqual(totals['stale_reviews'], 1)
            ledger.unlink()
            self.assertFalse(run.report(content, 'v1', False))
            checkpoint = self.out / 'cache' / (run.digest(name.encode()) + '.json')
            for damaged in (b'{"signature":', b'{"count":2}', b'null'):
                checkpoint.write_bytes(damaged)
                self.assertFalse(run.cached(one, content, 'v1', False)[1])
            self.assertFalse(run.cached(one, content, 'v2', False)[1])

    def test_invalid_documents_and_plurals(self):
        c = run.Content()
        for name, raw in [('x.json', b'{"score":NaN}'),
                          ('built/en.json', b'{"lang":"fr","count":0,"items":[]}'),
                          ('built/en.json', b'{"lang":"en","count":1,"items":[false]}')]:
            self.assertEqual(run.scan(Path(name), raw, c)['findings'][0][2], 'format')
        s = b'{"@@locale":"en_GB","repeatUnitDays":"{count, plural, one{day}}"}'
        issues = run.scan(Path('app_en_GB.arb'), s, c)['findings']
        self.assertIn('plural-fallback', [i[-1] for i in issues])
