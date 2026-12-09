import os
import sys
import tempfile
import time
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import registry
import release
import schema
from ranking import dedupe, score, select
from store import ReleaseLock, Store


def rec(i, text=None, source='own_generation'):
    r = schema.new_record('de', 'de-DE', text or 'beispiel %s' % chr(97 + i % 26) * 1 + 'x' * (i // 26), 'basic', 'A1',
                          source, {'kind': 'original', 'rank': None})
    return r


def passed(r, by='native_reviewer'):
    for k in r['checks']:
        r['checks'][k] = {'result': 'pass', 'by': by}
    return r


class T(unittest.TestCase):
    def test_registry(self):
        self.assertEqual(len(registry.LANGS), 40)
        self.assertEqual(len({l[0] for l in registry.LANGS}), 40)
        self.assertTrue(all(l['production_status'] == 'PENDING' for l in registry.languages()))

    def test_unverified_sources_block(self):
        self.assertEqual(registry.source_state('tatoeba')[0], 'BLOCKED_LICENSE')
        self.assertEqual(registry.source_state('own_generation')[0], 'BLOCKED_LICENSE')   # not verified yet
        registry.SOURCES_VERIFIED['own_generation'] = {'by': 't', 'date': 'x', 'url': '-', 'license': 'owned'}
        try:
            self.assertEqual(registry.source_state('own_generation')[0], 'OK')
            self.assertEqual(registry.source_state('tatoeba')[0], 'BLOCKED_LICENSE')      # restrictive stays blocked
        finally:
            registry.SOURCES_VERIFIED.clear()

    def test_never_silently_approved(self):
        registry.SOURCES_VERIFIED['own_generation'] = {'by': 't', 'date': 'x', 'url': '-', 'license': 'owned'}
        try:
            r = rec(1)
            for s in ('CANDIDATE', 'VALIDATING', 'REVIEW_REQUIRED'):
                schema.move(r, s)
            with self.assertRaises(ValueError):
                schema.move(r, 'APPROVED')                       # no checks
            passed(r, by='model')
            with self.assertRaises(ValueError):
                schema.move(r, 'APPROVED')                       # model is not a native reviewer
            passed(r)
            schema.move(r, 'APPROVED')
            with self.assertRaises(ValueError):
                schema.move(r, 'PENDING')
        finally:
            registry.SOURCES_VERIFIED.clear()

    def test_model_estimate_rejected(self):
        r = rec(2)
        r['frequency'] = {'kind': 'model_estimate', 'rank': 5}
        self.assertTrue(any('evidence' in p for p in schema.check_record(r)))

    def test_dedupe_and_select_do_not_pad(self):
        a, b = rec(1, 'guten morgen'), rec(2, 'Guten Morgen!')
        kept, dups = dedupe([a, b])
        self.assertEqual((len(kept), len(dups)), (1, 1))
        for i, r in enumerate(kept):
            r['score'] = score({'frequency': 1})
        chosen, gap = select(kept, total=1200)
        self.assertEqual(len(chosen), 1)
        self.assertEqual(gap['total'], 1199)

    def test_release_fails_unless_exactly_1200(self):
        d = tempfile.mkdtemp()
        with self.assertRaises(RuntimeError):
            release.build_pack('de', [], d)
        registry.SOURCES_VERIFIED['own_generation'] = {'by': 't', 'date': 'x', 'url': '-', 'license': 'owned'}
        try:
            rs = []
            for i in range(1200):
                r = passed(rec(i, 'satz %d' % i if False else 'satz ' + ''.join(chr(97 + int(c)) for c in str(i))))
                r['status'] = 'APPROVED'
                rs.append(r)
            self.assertEqual(release.gate(rs), [])
            out = release.build_pack('de', rs, d)
            self.assertTrue(os.path.exists(os.path.join(out, 'checksums.sha256')))
            rs[0]['checks']['grammar'] = None
            self.assertTrue(release.gate(rs))
            self.assertTrue(release.gate(rs[:1199]))
        finally:
            registry.SOURCES_VERIFIED.clear()

    def test_queue_lease_resume_and_idempotent_put(self):
        s = Store(os.path.join(tempfile.mkdtemp(), 'q.db'))
        s.plan(['de', 'fr'])
        self.assertEqual(s.db.execute('SELECT COUNT(*) FROM tasks').fetchone()[0], 48)
        t = s.claim('w1', lease=0.01)
        s.checkpoint(t, {'done': 20})
        time.sleep(0.05)
        self.assertEqual(s.claim('w2', lease=60), t)            # expired lease is re-claimed
        self.assertEqual(s.resume(t), {'done': 20})
        self.assertFalse(s.finish(t, 'w1', 'r'))                # stale worker cannot finish
        self.assertTrue(s.finish(t, 'w2', 'r'))
        r = rec(1)
        r['status'] = 'APPROVED'
        s.put(r)
        r2 = dict(r, status='REJECTED')
        self.assertFalse(s.put(r2))                             # approved is never overwritten
        self.assertEqual(s.counts('de'), {'APPROVED': 1})

    def test_full_plan_is_960_tasks(self):
        s = Store(os.path.join(tempfile.mkdtemp(), 'q.db'))
        s.plan([l[0] for l in registry.LANGS])
        self.assertEqual(s.db.execute('SELECT COUNT(*) FROM tasks').fetchone()[0], 960)

    def test_release_lock_single_writer(self):
        p = os.path.join(tempfile.mkdtemp(), 'l')
        with ReleaseLock(p):
            with self.assertRaises(RuntimeError):
                ReleaseLock(p).__enter__()


class Ingest(unittest.TestCase):
    def test_fixes_are_real_seeds_and_pass_rules(self):
        import json
        from corrections import FIXES
        tree = json.load(open(os.path.join(os.path.dirname(__file__), '..', 'taxonomy', 'phrase_sections.json'), encoding='utf-8'))
        seeds = {p['en'] for g in tree['groups'] for s in g['sections'] for p in s['phrases']}
        for (lang, en), text in FIXES.items():
            self.assertIn(en, seeds)
            self.assertEqual(schema.check_record(schema.new_record(lang, lang, text, 'basic', 'A1', 'own_generation', {'kind': 'original', 'rank': None})), [])


if __name__ == '__main__':
    unittest.main()
