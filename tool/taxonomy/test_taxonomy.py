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

    def test_name_files_use_known_titles(self):
        import glob
        titles = {g['en'] for g in TREE['groups']}
        titles |= {s['en'] for g in TREE['groups'] for s in g['sections']}
        titles |= {l['en'] for g in TREE['groups'] for s in g['sections'] for l in s['leaves']}
        for path in glob.glob(f'{HERE}/../../assets/taxonomy/names/*.json'):
            names = json.load(open(path, encoding='utf-8'))
            self.assertLessEqual(set(names), titles, path)
            self.assertTrue(all(v.strip() for v in names.values()), path)

    def test_every_app_language_has_all_titles(self):
        # Every language of the app (regional variants use their base language) ships a full set of
        # titles; English is the source of the titles and needs no file.
        titles = {g['en'] for g in TREE['groups']}
        titles |= {s['en'] for g in TREE['groups'] for s in g['sections']}
        titles |= {l['en'] for g in TREE['groups'] for s in g['sections'] for l in s['leaves']}
        langs = json.load(open(f'{HERE}/../../lib/l10n/languages.json', encoding='utf-8'))
        for lang in langs:
            code = lang['code']
            if lang.get('base') or code == 'en':
                continue
            path = f'{HERE}/../../assets/taxonomy/names/{code}.json'
            self.assertTrue(os.path.exists(path), f'missing titles for {code}')
            names = json.load(open(path, encoding='utf-8'))
            self.assertEqual(titles - set(names), set(), f'{code} lacks titles')

    def test_assets_match_tool_output(self):
        for f in ('sections.json', 'alias.json'):
            a = open(f'{HERE}/{f}', encoding='utf-8').read()
            b = open(f'{HERE}/../../assets/taxonomy/{f}', encoding='utf-8').read()
            self.assertEqual(a, b, f'copy tool/taxonomy/{f} to assets/taxonomy/')

    def test_remap(self):
        self.assertEqual(remap('home.kitchen.bowl'), 'home.kitchen_dishes.bowl')
        self.assertEqual(remap('life.body_health.heart'), 'body.body_organs.heart')
        self.assertEqual(remap('study.core_verbs.new_unlisted_verb'), 'language.verbs_manage.new_unlisted_verb')
        self.assertEqual(remap('study_and_work.career_and_travel.x'), 'study_and_work.career_and_travel.x')


if __name__ == '__main__':
    unittest.main()
