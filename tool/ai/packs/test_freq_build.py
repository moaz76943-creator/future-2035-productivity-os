import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import freq_build as fb  # noqa: E402


class FreqBuildTest(unittest.TestCase):
    def test_word_ok(self):
        self.assertIsNone(fb.word_ok('maison', 'fr'))
        self.assertIsNone(fb.word_ok('شجرة', 'ar'))
        self.assertEqual(fb.word_ok('casa2', 'es'), 'contains digits')
        self.assertEqual(fb.word_ok('house', 'ru'), 'wrong script')
        self.assertEqual(fb.word_ok('un deux trois quatre', 'fr'), 'not a short term')

    def test_build_skips_dupes_and_never_fills_other_language(self):
        p = tempfile.mkdtemp() + '/r.tsv'
        open(p, 'w', encoding='utf-8').write('river\tنهر\trío\trivière\nriver\tنهر\trío\trivière\ncloud\tسحابة\tnube\tcloud-x1\nlamp\tمصباح\t\tlampe\n')
        rows, added, rej = fb.build([p], ['es', 'fr'], 'world.common_01')
        self.assertEqual([r['en'] for r in rows], ['river', 'cloud', 'lamp'])
        self.assertEqual(rows[1]['fr'], '')
        self.assertEqual(rows[2]['es'], '')
        self.assertEqual(added['es'], 2)
        self.assertEqual(rej[('-', 'duplicate in topic')], 1)


if __name__ == '__main__':
    unittest.main()
