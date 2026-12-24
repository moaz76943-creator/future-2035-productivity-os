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

    def test_a_language_never_inherits_its_neighbour(self):
        # The 2026-12-18 defect: _entry fell back to the base code, so
        # Shahmukhi pa_Arab got the Gurmukhi script and 'never Shahmukhi'.
        for spelling in ('pa_Arab', 'pa-Arab-PK', 'pa_Arab_PK', 'pa-arab'):
            self.assertEqual(levels.resolve_code(spelling), 'pa_Arab', spelling)
            self.assertEqual(levels.lang_script(spelling), 'Arab', spelling)
        self.assertEqual(levels.lang_script('pa'), 'Guru')
        self.assertEqual(levels.resolve_code('tg-TJ'), 'tg')
        self.assertEqual(levels.resolve_code('pt-BR'), 'pt')       # the manifest says pt IS Brazilian
        self.assertEqual(levels.resolve_code('zh-TW'), 'zh_Hant')
        self.assertEqual(levels.resolve_code('fr-CA'), 'fr_CA')
        # An undeclared variant of a known language raises rather than
        # borrowing the base: these are the variants a future round is
        # most likely to ask for before registering them.
        for variant in ('fr-BE', 'en-IN', 'de-CH', 'zh-HK', 'pa-Guru-PK', 'pt-AO'):
            with self.assertRaises(LookupError, msg=variant):
                levels.lang_rules(variant)
            with self.assertRaises(LookupError, msg=variant):
                levels.lang_cap(variant)
        # A wholly unknown historical seed code claims no neighbour, so
        # it keeps the careful default instead of breaking the CSVs.
        self.assertIsNone(levels.resolve_code('bo'))
        self.assertEqual(levels.lang_cap('cy')['max_items'], 2500)
        self.assertEqual(levels.lang_rules('dv'), '')

    def test_a_registered_language_without_an_entry_raises(self):
        # Simulate the day the ten additions were registered without
        # entries: drop pa_Arab from the cached rules and ask again.
        langs = levels.cfg()['languages']
        saved, aliases = langs.pop('pa_Arab'), levels._ALIASES
        levels._ALIASES = None
        try:
            with self.assertRaises(LookupError):
                levels.lang_script('pa_Arab')
        finally:
            langs['pa_Arab'], levels._ALIASES = saved, aliases

    def test_every_declared_spelling_resolves_to_its_own_language(self):
        import json
        with open(os.path.join(levels.HERE, '..', '..', '..', 'lib', 'l10n', 'languages.json'), encoding='utf-8') as stream:
            manifest = json.load(stream)
        for row in manifest:
            for field in ('code', 'tag', 'intl'):
                if row.get(field):
                    self.assertEqual(levels.resolve_code(row[field]), row['code'], row[field])
            self.assertEqual(levels.lang_script(row['code']), row['script'], row['code'])
            # lang_rules truncates at 1,500, so a longer entry loses its
            # tail in silence on the way to a writer's prompt.
            entry = levels.cfg()['languages'][row['code']]
            self.assertLessEqual(len(' '.join(entry['rules'])), 1500, row['code'])

    def test_shahmukhi_keeps_its_own_pack(self):
        import master_rows
        # pack_code truncated at the hyphen, so pa-arab landed in the
        # Gurmukhi pack and validate_item rejected its words as script.
        self.assertEqual(master_rows.pack_code('pa-arab'), 'pa_Arab')
        self.assertEqual(master_rows.pack_code('fr-CA'), 'fr_CA')
        self.assertEqual(master_rows.pack_code('pt-BR'), 'pt')
        self.assertEqual(master_rows.pack_code('bo'), 'bo')
        self.assertTrue(master_rows.validate_item('pa-arab', 'پانی', '')[0])
        self.assertTrue(master_rows.validate_item('pa', 'ਪਾਣੀ', '')[0])
        with self.assertRaises(LookupError):
            master_rows.pack_code('fr-BE')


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
