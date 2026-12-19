"""Consistency checks for the section taxonomy: python3 -m unittest discover -s tool/taxonomy"""
from pathlib import Path
import json, os, unittest

HERE = os.path.dirname(os.path.abspath(__file__))
TREE = json.loads(Path(f'{HERE}/sections.json').read_text(encoding='utf-8'))
ALIAS = json.loads(Path(f'{HERE}/alias.json').read_text(encoding='utf-8'))


def sections():
    return {s['id']: (g['id'], s) for g in TREE['groups'] for s in g['sections']}


def remap(key):
    """Old 'life.kitchen.bowl' -> new 'home.kitchen.bowl' (mirror of the app's logic)."""
    branch, _, cid = key.rpartition('.')
    if branch not in ALIAS['defaults']:
        return key
    sec = ALIAS['split'].get(branch, {}).get(cid, ALIAS['defaults'][branch])
    return f'{sections()[sec][0]}.{sec}.{cid}'


def titles():
    words = {g['en'] for g in TREE['groups']} | {s['en'] for g in TREE['groups'] for s in g['sections']}
    phrases = json.loads(Path(os.path.join(HERE, '..', '..', 'assets', 'taxonomy', 'phrases.json')).read_text(encoding='utf-8'))
    return words | {g['en'] for g in phrases['groups']} | {s['en'] for g in phrases['groups'] for s in g['sections']}


class TaxonomyTest(unittest.TestCase):
    def test_two_levels_ids_unique_and_sized(self):
        ids = [s['id'] for g in TREE['groups'] for s in g['sections']]
        self.assertEqual(len(ids), len(set(ids)))
        for g in TREE['groups']:
            self.assertGreater(len(g['sections']), 1, g['id'])  # a group of one section has no middle level
            for s in g['sections']:
                self.assertNotIn('leaves', s)
                self.assertGreaterEqual(s['n'], 25, s['id'])
                self.assertLessEqual(s['n'], 110, s['id'])
                self.assertTrue(s['en'] and s['emoji'])

    def test_alias_points_at_real_sections(self):
        known = sections()
        for b, sec in ALIAS['defaults'].items():
            self.assertIn(sec, known, b)
        for b, m in ALIAS['split'].items():
            self.assertIn(b, ALIAS['defaults'])
            for cid, sec in m.items():
                self.assertIn(sec, known, f'{b}.{cid}')
        for leaf, sec in ALIAS['leaves'].items():  # old leaf ids (card tags sec_<leaf>) -> section
            self.assertIn(sec, known, leaf)
        for old, g in ALIAS['oldSections'].items():
            self.assertIn(g, {x['id'] for x in TREE['groups']}, old)

    def test_every_section_is_reachable(self):
        used = set(ALIAS['defaults'].values())
        for m in ALIAS['split'].values():
            used |= set(m.values())
        self.assertEqual(used, set(sections()))

    def test_name_files_use_known_titles(self):
        import glob
        for path in glob.glob(f'{HERE}/../../assets/taxonomy/names/*.json'):
            names = json.loads(Path(path).read_text(encoding='utf-8'))
            self.assertLessEqual(set(names), titles(), path)
            self.assertTrue(all(v.strip() for v in names.values()), path)

    def test_every_app_language_has_all_titles(self):
        # Every language of the app (regional variants use their base language) ships a full set of
        # titles; English is the source of the titles and needs no file.
        langs = json.loads(Path(f'{HERE}/../../lib/l10n/languages.json').read_text(encoding='utf-8'))
        for lang in langs:
            code = lang['code']
            if lang.get('base') or code == 'en':
                continue
            path = f'{HERE}/../../assets/taxonomy/names/{code}.json'
            self.assertTrue(os.path.exists(path), f'missing titles for {code}')
            names = json.loads(Path(path).read_text(encoding='utf-8'))
            self.assertEqual(titles() - set(names), set(), f'{code} lacks titles')

    def test_title_refresh_preserves_translations_and_phrase_labels(self):
        import shutil
        import tempfile
        from unittest.mock import patch
        import names_new

        with tempfile.TemporaryDirectory() as folder:
            here = Path(folder) / 'tool/taxonomy'
            assets = Path(folder) / 'assets/taxonomy'
            here.mkdir(parents=True)
            (assets / 'names').mkdir(parents=True)
            shutil.copy(Path(HERE) / 'sections.json', here)
            shutil.copy(Path(HERE) / '../../assets/taxonomy/phrases.json', assets)
            path = assets / 'names/es.json'
            names = {key: 'Texto' for key in titles()}
            names['Shades'] = 'Tonos de color'
            path.write_text(json.dumps(names), encoding='utf-8')
            with patch.object(names_new, 'HERE', str(here)):
                names_new.main()
            self.assertEqual(json.loads(path.read_text(encoding='utf-8')), names)

    def test_title_refresh_refuses_a_language_it_has_never_heard_of(self):
        # ceb, nn, pa_Arab and tg shipped English titles because the refresh
        # only walked files that already existed.  It reads the registry now
        # and writes nothing while a language is missing.
        import shutil
        import tempfile
        from unittest.mock import patch
        import names_new

        with tempfile.TemporaryDirectory() as folder:
            here = Path(folder) / 'tool/taxonomy'
            assets = Path(folder) / 'assets/taxonomy'
            (assets / 'names').mkdir(parents=True)
            here.mkdir(parents=True)
            (Path(folder) / 'lib/l10n').mkdir(parents=True)
            shutil.copy(Path(HERE) / 'sections.json', here)
            shutil.copy(Path(HERE) / '../../assets/taxonomy/phrases.json', assets)
            (Path(folder) / 'lib/l10n/languages.json').write_text(
                json.dumps([{'code': 'es'}, {'code': 'ceb'}, {'code': 'en'},
                            {'code': 'en_GB', 'base': 'en'}]), encoding='utf-8')
            path = assets / 'names/es.json'
            path.write_text(json.dumps({key: 'Texto' for key in titles()}), encoding='utf-8')
            before = path.read_bytes()
            with patch.object(names_new, 'HERE', str(here)):
                with self.assertRaises(SystemExit) as caught:
                    names_new.main()
            self.assertIn('no title file for ceb', str(caught.exception))
            self.assertEqual(path.read_bytes(), before)

    def test_assets_match_tool_output(self):
        for f in ('sections.json', 'alias.json'):
            a = Path(f'{HERE}/{f}').read_text(encoding='utf-8')
            b = Path(f'{HERE}/../../assets/taxonomy/{f}').read_text(encoding='utf-8')
            self.assertEqual(a, b, f'copy tool/taxonomy/{f} to assets/taxonomy/')

    def test_remap_and_old_leaf_ids(self):
        self.assertEqual(remap('home.kitchen.bowl'), 'home.kitchen.bowl')
        self.assertEqual(remap('life.body_health.heart'), 'body.body.heart')
        self.assertEqual(remap('study.core_verbs.new_unlisted_verb'), 'verbs.verbs_work.new_unlisted_verb')
        self.assertEqual(remap('study_and_work.career_and_travel.x'), 'work.jobs.x')
        self.assertEqual(remap('unknown_list.branch.x'), 'unknown_list.branch.x')
        self.assertIn('bathroom', sections())  # split out of the old 'bedroom & bathroom' section
        self.assertEqual(ALIAS['leaves']['devices_gadgets'], 'appliances')
        self.assertEqual(ALIAS['leaves']['kitchen_dishes'], 'kitchen')


if __name__ == '__main__':
    unittest.main()
