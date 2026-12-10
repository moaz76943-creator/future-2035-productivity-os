import os
import sys
import tempfile
import time
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import wordindex as wi  # noqa: E402
import wordindex_reports as rep  # noqa: E402


def write(root, rel, text):
    path = os.path.join(root, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)


class WordIndexTest(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        write(self.root, 'lib/l10n/languages.json',
              '[{"code":"es","script":"Latn"},{"code":"de","script":"Latn"},{"code":"ar","script":"Arab"},{"code":"yo","script":"Latn"}]')
        write(self.root, 'packs/hand/a.csv',
              'branch,en,ar,es,de,reason\nhome.x,table,طاولة,mesa,der Tisch,junk\nhome.x,lamp,مصباح,,Lampe,\n')
        write(self.root, 'packs/seed/s.csv',
              'lang,id,lvl,pos,main,sub,ar,target,pron\nes,es_1,1,n,home,x,كرسي,la silla,\n')
        self.db = wi.connect(self.root)

    def test_norm_fold_and_articles(self):
        self.assertEqual(wi.norm('Der Tisch'), 'tisch')
        self.assertEqual(wi.norm('طَاوِلَة'), 'طاولة')
        self.assertEqual(wi.fold('Lámpara'), 'lampara')
        self.assertEqual(wi.fold('Straße'), 'strasse')
        self.assertEqual(wi.fold('हिन्दी'), wi.norm('हिन्दी'))   # other scripts keep their marks

    def test_has_exact_near_and_new(self):
        self.assertTrue(wi.has(self.db, 'de', 'Tisch'))
        self.assertTrue(wi.has(self.db, 'es', 'silla'))
        near = wi.has(self.db, 'es', 'mésa')
        self.assertTrue(near and near[0][0].startswith('~'))
        self.assertEqual(wi.new_words(self.db, 'es', ['mesa', 'lámpara', '']), ['lámpara'])

    def test_only_language_codes_are_columns(self):
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM words WHERE lang='reason'").fetchone()[0], 0)

    def test_plan_uses_pivot_of_old_lists(self):
        write(self.root, 'packs/hand/b.csv', 'branch,en,ar\nhome.x,chair,كرسي\nhome.x,bed,سرير\n')
        db = wi.connect(self.root)
        got = [en for en, _ in wi.plan(db, 'es')]
        self.assertIn('lamp', got)
        self.assertIn('bed', got)
        self.assertNotIn('chair', got)    # es already has "silla" through the old list's Arabic pivot
        self.assertNotIn('table', got)

    def test_auto_refresh_on_change_and_remove(self):
        self.assertFalse(wi.has(self.db, 'yo', 'ilé'))
        time.sleep(0.01)
        write(self.root, 'packs/hand/c.csv', 'branch,en,ar,yo\nhome.x,house,بيت,ilé\n')
        db = wi.connect(self.root)               # no explicit build: the new file is picked up
        self.assertTrue(wi.has(db, 'yo', 'ilé'))
        os.remove(os.path.join(self.root, 'packs/hand/c.csv'))
        self.assertFalse(wi.has(wi.connect(self.root), 'yo', 'ilé'))

    def test_coverage_lists_every_language_and_dupes(self):
        rows = {c: (u, k, left) for c, u, k, left in rep.coverage(self.root, self.db, 10)}
        self.assertEqual(rows['yo'], (0, 0, 10))
        write(self.root, 'packs/hand/d.csv', 'branch,en,ar,es\nhome.x,desk,مكتب,mesa\n')
        self.assertEqual(len(rep.dupes(wi.connect(self.root), 'es')), 1)


if __name__ == '__main__':
    unittest.main()
