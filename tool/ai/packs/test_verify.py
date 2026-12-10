import os
import sys
import tempfile
import unittest
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import freq_build  # noqa: E402
import verify  # noqa: E402
import verify_local  # noqa: E402
import verify_translate as vt  # noqa: E402


class DecisionTest(unittest.TestCase):
    def test_decide_by_ability_class(self):
        self.assertEqual(verify.decide('es', 'ok')[0], 'accept')          # A: a known word is enough
        self.assertEqual(verify.decide('es', 'none')[0], 'accept')        # A with no checker: Claude is reliable here
        self.assertEqual(verify.decide('es', 'doubt')[0], 'hold')
        self.assertEqual(verify.decide('nb', 'none')[0], 'accept')        # B: owner decision, languages Claude writes well
        self.assertEqual(verify.decide('nb', 'none', True)[0], 'accept')
        self.assertEqual(verify.decide('ta', 'ok')[0], 'hold')            # C: local alone is not enough
        self.assertEqual(verify.decide('ta', 'ok', True)[0], 'accept')
        self.assertEqual(verify.decide('ta', 'ok', False)[0], 'hold')
        self.assertIn('unverified', verify.decide('ky', 'none')[1])

    def test_translator_agreement(self):
        self.assertTrue(vt.agrees('The table', 'table'))
        self.assertTrue(vt.agrees('bath soap', 'soap'))
        self.assertFalse(vt.agrees('chair', 'table'))
        self.assertFalse(vt.agrees('', 'table'))

    def test_back_check_never_raises(self):
        def broken(texts, lang):
            raise OSError('no key')
        self.assertEqual(vt.back_check('es', [('mesa', 'table')], post=broken), {'mesa': None})
        self.assertEqual(vt.back_check('es', [('mesa', 'table'), ('silla', 'table')], post=lambda t, l: ['table', 'chair']),
                         {'mesa': True, 'silla': False})


class VerifyRowsTest(unittest.TestCase):
    def test_hold_words_the_checks_cannot_accept(self):
        rows = [{'en': 'table', 'ta': 'மேசை', 'es': 'mesa'}, {'en': 'chair', 'ta': 'நாற்காலி', 'es': 'sillaa'}]
        fake_local = {('ta', 'மேசை'): 'ok', ('ta', 'நாற்காலி'): 'ok', ('es', 'mesa'): 'ok', ('es', 'sillaa'): 'doubt'}
        with mock.patch.object(verify_local, 'local_check', side_effect=lambda root, lg, w: fake_local[(lg, w)]):
            held = verify.verify_rows(rows, ['ta', 'es'], '.', translate=lambda lg, pairs: {w: w == 'மேசை' for w, _ in pairs})
        got = {(r['en'], lg): why for r, lg, w, why in held}
        self.assertEqual(set(got), {('chair', 'ta'), ('chair', 'es')})
        self.assertIn('differs', got[('chair', 'ta')])
        self.assertIn('spelling', got[('chair', 'es')])

    def test_build_with_verify_leaves_cell_empty_and_holds_it(self):
        root = tempfile.mkdtemp()
        os.makedirs(root + '/packs/hand')
        p = root + '/r.tsv'
        with open(p, 'w', encoding='utf-8') as f:
            f.write('table\tطاولة\tmesa\ntable2x\tطاولة٢\tx\n'.replace('table2x', 'chair').replace('طاولة٢', 'كرسي').replace('\tx\n', '\tsillaa\n'))
        held = []
        with mock.patch.object(verify_local, 'local_check', side_effect=lambda r, lg, w: 'doubt' if w == 'sillaa' else 'ok'):
            rows, added, rej = freq_build.build([p], ['es'], 'home.x', root, held, verify_words=True)
        self.assertEqual({r['en']: r['es'] for r in rows}, {'table': 'mesa', 'chair': ''})
        self.assertEqual(added['es'], 1)
        self.assertEqual(held[0]['word'], 'sillaa')


if __name__ == '__main__':
    unittest.main()
