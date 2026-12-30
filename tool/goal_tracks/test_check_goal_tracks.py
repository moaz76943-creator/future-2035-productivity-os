# -*- coding: utf-8 -*-
import copy, json, os, sys, unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from check_goal_tracks import check, HERE, ROOT


def load():
    manifest = json.load(open(os.path.join(HERE, "coverage_manifest.json"),
                              encoding="utf-8"))
    languages = json.load(open(os.path.join(ROOT, "lib/l10n/languages.json"),
                               encoding="utf-8"))
    return manifest, languages


class GoalTracksGuardTest(unittest.TestCase):
    def test_manifest_passes_for_all_81(self):
        manifest, languages = load()
        self.assertEqual(len(languages), 81)
        self.assertEqual(check(manifest, languages), [])

    def test_dropped_language_fails(self):
        manifest, languages = load()
        manifest = copy.deepcopy(manifest)
        del manifest["languages"]["ar"]
        self.assertTrue(check(manifest, languages))

    def test_starved_module_returning_to_zero_fails(self):
        manifest, languages = load()
        manifest = copy.deepcopy(manifest)
        manifest["languages"]["de"]["modules"]["TR6"]["after"]["sent"] = 0
        self.assertTrue(check(manifest, languages))

    def test_missing_editorial_ref_fails(self):
        manifest, languages = load()
        manifest = copy.deepcopy(manifest)
        manifest["languages"]["fa"]["missing_editorial"] = ["S2511"]
        self.assertTrue(check(manifest, languages))

    def test_specialist_dialogue_loss_fails(self):
        manifest, languages = load()
        manifest = copy.deepcopy(manifest)
        manifest["languages"]["zh_Hant"]["specialist"]["WK2"]["dialogue"] = 0
        self.assertTrue(check(manifest, languages))


if __name__ == "__main__":
    unittest.main()
