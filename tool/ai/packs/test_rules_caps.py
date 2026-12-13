import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import freq_build  # noqa: E402
import levels  # noqa: E402
import rules  # noqa: E402


class CapsTest(unittest.TestCase):
    def test_caps_follow_ability_and_stay_in_range(self):
        self.assertEqual(levels.lang_cap('fr')['max_items'], 6000)
        self.assertEqual(levels.lang_cap('uk')['max_items'], 5500)
        self.assertEqual(levels.lang_cap('ta')['max_items'], 5000)
        self.assertEqual(levels.lang_cap('ky')['max_items'], 4000)
        self.assertEqual(levels.lang_cap('fr_CA')['max_items'], 2500)
        self.assertEqual(levels.lang_cap('xx')['max_items'], 2500)    # unknown language: most careful cap
        self.assertEqual(levels.lang_class('pt-BR'), 'A')
        self.assertTrue(all(c['max_items'] <= 6000 for c in levels.cfg()['ability_classes'].values()))

    def test_one_rules_file_has_every_app_language_with_specifics(self):
        import json
        with open(os.path.join(levels.HERE, '..', '..', '..', 'lib', 'l10n', 'languages.json'), encoding='utf-8') as stream:
            codes = {l['code'] for l in json.load(stream)}
        langs = levels.cfg()['languages']
        self.assertEqual(codes - set(langs), set())
        for code, e in langs.items():
            self.assertTrue(e['rules'], code)
            self.assertIn(e['ability'], levels.cfg()['ability_classes'])


class FilterTest(unittest.TestCase):
    def test_owner_topics_are_held(self):
        for w in ('cigarette', 'tobacco', 'nicotine', 'wine', 'bank', 'tax', 'loan', 'insurance', 'debt', 'church', 'incense', 'doll', 'soldier'):
            self.assertTrue(rules.concept_problem('x_' + w, {'en': w}), w)
        for w in ('table', 'navy', 'colon', 'river bank', 'plate', 'doctor'):
            self.assertIsNone(rules.concept_problem('x_' + w.replace(' ', '_'), {'en': w}), w)

    def test_translated_tobacco_cells(self):
        for w in ('سيجارة', 'sigara', 'cigarro', '香烟', 'сигарета'):
            self.assertEqual(rules.cell_screen(w), 'haram', w)
        self.assertIsNone(rules.cell_screen('tabak'))     # Turkish: a plate

    def test_build_holds_rejects_with_reason_and_never_drops_silently(self):
        root = tempfile.mkdtemp()
        os.makedirs(root + '/packs/hand')
        p = root + '/r.tsv'
        with open(p, 'w', encoding='utf-8') as f:
            f.write('cigarette\tسيجارة\tcigarro\tcigarette\n'
                    'table\tطاولة\tmesa\ttable\n')
        held = []
        rows, _, _ = freq_build.build([p], ['es', 'fr'], 'home.x', root, held)
        self.assertEqual([r['en'] for r in rows], ['table'])
        self.assertEqual(held[0]['en'], 'cigarette')
        self.assertTrue(held[0]['reason'].startswith('screen'))


if __name__ == '__main__':
    unittest.main()
