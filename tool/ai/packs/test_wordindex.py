import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import wordindex as wi  # noqa: E402


class WordIndexTest(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        os.makedirs(self.root + '/packs/hand')
        os.makedirs(self.root + '/packs/seed')
        open(self.root + '/packs/hand/a.csv', 'w', encoding='utf-8').write(
            'branch,en,ar,es,de\nhome.x,table,طاولة,mesa,der Tisch\nhome.x,lamp,مصباح,,Lampe\n')
        open(self.root + '/packs/seed/s.csv', 'w', encoding='utf-8').write(
            'lang,id,lvl,pos,main,sub,ar,target,pron\nes,es_1,1,n,home,x,كرسي,la silla,\n')
        self.n = wi.build(self.root)
        self.db = wi.connect(self.root)

    def test_norm_strips_articles_and_marks(self):
        self.assertEqual(wi.norm('Der Tisch'), 'tisch')
        self.assertEqual(wi.norm('la silla'), 'silla')
        self.assertEqual(wi.norm('طَاوِلَة'), 'طاولة')

    def test_has_and_new(self):
        self.assertTrue(wi.has(self.db, 'de', 'Tisch'))
        self.assertTrue(wi.has(self.db, 'es', 'silla'))
        self.assertFalse(wi.has(self.db, 'es', 'lámpara'))
        self.assertEqual(wi.new_words(self.db, 'es', ['mesa', 'lámpara', '']), ['lámpara'])

    def test_gaps_and_find(self):
        self.assertEqual(wi.gaps(self.db, 'es'), ['lamp'])
        self.assertTrue(any(r[1] == 'مصباح' for r in wi.find(self.db, 'lamp')))


if __name__ == '__main__':
    unittest.main()
