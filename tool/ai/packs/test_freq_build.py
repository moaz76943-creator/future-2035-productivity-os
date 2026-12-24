import os
import shutil
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import freq_build as fb  # noqa: E402


def empty_root():
    """A throwaway repository root: no packs, but the real language table.

    build() defaults to this repository, and the repository root means
    wordindex.connect() -- a full index of every pack before the first
    assertion.  Measured 2026-12-19: the cold index passed 165 MB and
    had still not committed after half an hour of shared-machine wall
    time (68s of CPU), for a test whose whole input is four invented
    rows.  It also made the result depend on the corpus, because a real
    'río' landing in world.common_01 one day would empty a cell this
    test expects filled, and the red would look like a code defect.
    Every other caller in the tree already passes a temporary root;
    this one test was the exception.  packs/ exists but stays empty so
    the database path still runs, and languages.json comes across for
    real so the script checks keep their teeth.
    """
    root = tempfile.mkdtemp()
    os.makedirs(os.path.join(root, 'packs', 'hand'))
    os.makedirs(os.path.join(root, 'lib', 'l10n'))
    shutil.copy(os.path.join(fb.REPO, 'lib', 'l10n', 'languages.json'),
                os.path.join(root, 'lib', 'l10n', 'languages.json'))
    return root


class FreqBuildTest(unittest.TestCase):
    def test_word_ok(self):
        self.assertIsNone(fb.word_ok('maison', 'fr'))
        self.assertIsNone(fb.word_ok('شجرة', 'ar'))
        self.assertTrue(fb.word_ok('casa2', 'es'))
        self.assertIn('script', fb.word_ok('house', 'ru'))
        self.assertEqual(fb.word_ok('un deux trois quatre', 'fr'), 'not a short term')

    def test_build_skips_dupes_and_never_fills_other_language(self):
        p = tempfile.mkdtemp() + '/r.tsv'
        with open(p, 'w', encoding='utf-8') as stream:
            stream.write('quuxriver\tنهر\trío\trivière\nquuxriver\tنهر\trío\trivière\nquuxcloud\tسحابة\tnube\tcloud-x1\nquuxlamp\tمصباح\t\tlampe\n')
        rows, added, rej = fb.build([p], ['es', 'fr'], 'world.common_01', empty_root())
        self.assertEqual([r['en'] for r in rows], ['quuxriver', 'quuxcloud', 'quuxlamp'])
        self.assertEqual(rows[1]['fr'], '')
        self.assertEqual(rows[2]['es'], '')
        self.assertEqual(added['es'], 2)
        self.assertEqual(rej[('-', 'duplicate in topic')], 1)

    def test_same_word_for_another_concept_in_topic_is_left_empty(self):
        root = empty_root()
        with open(root + '/packs/hand/a.csv', 'w', encoding='utf-8') as f:
            f.write('branch,en,ar,es\nsport.x,coach,مدرب,entrenador\n')
        p = root + '/r.tsv'
        with open(p, 'w', encoding='utf-8') as f:
            f.write('trainer\tمدرب لياقة\tentrenador\tentraîneur\tsport.x\n')
        rows, added, rej = fb.build([p], ['es', 'fr'], 'sport.x', root)
        self.assertEqual(rows[0]['es'], '')
        self.assertEqual(rows[0]['fr'], 'entraîneur')
        self.assertEqual(rej[('es', 'same word as another concept in the topic')], 1)


if __name__ == '__main__':
    unittest.main()
