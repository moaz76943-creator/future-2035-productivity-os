"""Consistency checks for the section taxonomy: python3 -m unittest discover -s tool/taxonomy"""
import json, os, unittest

HERE = os.path.dirname(os.path.abspath(__file__))
TREE = json.load(open(f'{HERE}/sections.json', encoding='utf-8'))
ALIAS = json.load(open(f'{HERE}/alias.json', encoding='utf-8'))


def leaves():
    return {l['id']: (g['id'], s['id'], l) for g in TREE['groups'] for s in g['sections'] for l in s['leaves']}


def remap(key):
    """Old 'life.kitchen.bowl' -> new 'home.kitchen_dishes.bowl' (mirror of the app's logic)."""
    branch, _, cid = key.rpartition('.')
    if branch not in ALIAS['defaults']:
        return key
    leaf = ALIAS['split'].get(branch, {}).get(cid, ALIAS['defaults'][branch])
    return f'{leaves()[leaf][0]}.{leaf}.{cid}'


class TaxonomyTest(unittest.TestCase):
    def test_ids_unique_and_nonempty(self):
        ids = [l['id'] for g in TREE['groups'] for s in g['sections'] for l in s['leaves']]
        self.assertEqual(len(ids), len(set(ids)))
        for g in TREE['groups']:
            self.assertTrue(g['sections'])
            for s in g['sections']:
                self.assertTrue(s['leaves'])
                for l in s['leaves']:
                    self.assertGreaterEqual(l['n'], 5, l['id'])
                    self.assertLessEqual(l['n'], 60, l['id'])
                    self.assertTrue(l['en'] and l['emoji'])

    def test_alias_points_at_real_leaves(self):
        known = leaves()
        for b, leaf in ALIAS['defaults'].items():
            self.assertIn(leaf, known, b)
        for b, m in ALIAS['split'].items():
            self.assertIn(b, ALIAS['defaults'])
            for cid, leaf in m.items():
                self.assertIn(leaf, known, f'{b}.{cid}')

    def test_every_leaf_is_reachable(self):
        used = set(ALIAS['defaults'].values())
        for m in ALIAS['split'].values():
            used |= set(m.values())
        self.assertEqual(used, set(leaves()))

    def test_remap(self):
        self.assertEqual(remap('home.kitchen.bowl'), 'home.kitchen_dishes.bowl')
        self.assertEqual(remap('life.body_health.heart'), 'body.body_organs.heart')
        self.assertEqual(remap('study.core_verbs.new_unlisted_verb'), 'language.verbs_manage.new_unlisted_verb')
        self.assertEqual(remap('study_and_work.career_and_travel.x'), 'study_and_work.career_and_travel.x')


if __name__ == '__main__':
    unittest.main()
