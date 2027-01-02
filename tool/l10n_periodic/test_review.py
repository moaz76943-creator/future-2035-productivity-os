#!/usr/bin/env python3
"""Negative-mutation tests: every blocker class must be caught.

    python3 -m unittest discover -s tool/l10n_periodic -p 'test_*.py'
"""
import gzip
import json
import pathlib
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import review  # noqa: E402

EN = {"@@locale": "en", "home": "Home", "cards": "{count} cards",
      "days": "{count, plural, =1{day} other{days}}"}
AR = {"@@locale": "ar", "home": "الرئيسية", "cards": "{count} بطاقة",
      "days": "{count, plural, one{يوم} other{أيام}}"}
LANGS = [{"code": "en", "script": "Latn", "direction": "ltr"},
         {"code": "ar", "script": "Arab", "direction": "rtl"}]


def make_root(tmp, ar=None, en=None):
    root = pathlib.Path(tmp)
    (root / "lib/l10n").mkdir(parents=True)
    (root / "lib/l10n/app_en.arb").write_text(
        json.dumps(en or EN, ensure_ascii=False), encoding="utf-8")
    (root / "lib/l10n/app_ar.arb").write_text(
        json.dumps(ar or AR, ensure_ascii=False), encoding="utf-8")
    return root


def arb_blockers(root):
    rep = review.Report()
    rep.all_codes = {"en", "ar"}
    review.review_arb(rep, root, LANGS)
    return [d for _, d in rep.blockers]


class ArbMutations(unittest.TestCase):
    def run_case(self, mutate):
        with tempfile.TemporaryDirectory() as tmp:
            ar = dict(AR)
            mutate(ar)
            return arb_blockers(make_root(tmp, ar))

    def test_clean_passes(self):
        with tempfile.TemporaryDirectory() as tmp:
            self.assertEqual(arb_blockers(make_root(tmp)), [])

    def test_missing_key_blocked(self):
        self.assertTrue(any("missing keys" in d for d in
                            self.run_case(lambda a: a.pop("home"))))

    def test_extra_key_blocked(self):
        self.assertTrue(any("not in template" in d for d in
                            self.run_case(lambda a: a.update(x="س"))))

    def test_placeholder_drop_blocked(self):
        self.assertTrue(any("placeholder" in d for d in
                            self.run_case(lambda a: a.update(cards="بطاقات"))))

    def test_icu_branch_body_is_not_a_placeholder(self):
        # other{أيام} vs other{days}: branch text, never an argument.
        self.assertEqual(self.run_case(lambda a: None), [])

    def test_banned_form_blocked(self):
        self.assertTrue(any("حضرتك" in d for d in
                            self.run_case(lambda a: a.update(home="حضرتك"))))

    def test_ipa_blocked(self):
        self.assertTrue(any("IPA" in d for d in
                            self.run_case(lambda a: a.update(home="həʊm"))))

    def test_empty_blocked(self):
        self.assertTrue(any("empty" in d for d in
                            self.run_case(lambda a: a.update(home=" "))))

    def test_unbalanced_icu_blocked(self):
        self.assertTrue(any("unbalanced" in d for d in
                            self.run_case(lambda a: a.update(cards="{count"))))


def make_pack(tmp, sentences):
    folder = pathlib.Path(tmp) / "ar"
    folder.mkdir(parents=True)
    for name in review.CONTENT_FILES:
        rows = sentences if name == "sentences" else (
            [{"id": "W1", "value": "كتاب"}] if name == "words" else
            [{"verb_id": "V0001"}] if name == "verbs_index" else
            [{"id": f"{name}1"}])
        with gzip.open(folder / f"{name}.jsonl.gz", "wt",
                       encoding="utf-8") as fh:
            for row in rows:
                fh.write(json.dumps(row, ensure_ascii=False) + "\n")
    return pathlib.Path(tmp)


def good_sentences():
    return [{"sentence_id": f"S{i:04d}", "text": "جملة", "register": "neutral",
             "verb_links": []} for i in range(1, 5001)]


class ContentMutations(unittest.TestCase):
    def run_case(self, sentences):
        with tempfile.TemporaryDirectory() as tmp:
            rep = review.Report()
            review.review_content(rep, make_pack(tmp, sentences),
                                  [LANGS[1]])
            return [d for _, d in rep.blockers]

    def test_clean_pack_passes(self):
        self.assertEqual(self.run_case(good_sentences()), [])

    def test_sentence_gap_blocked(self):
        rows = good_sentences()[:-1]
        self.assertTrue(any("sentence ids" in d
                            for d in self.run_case(rows)))

    def test_duplicate_sentence_blocked(self):
        rows = good_sentences()
        rows[1] = dict(rows[0])
        self.assertTrue(any("duplicate" in d for d in self.run_case(rows)))

    def test_bad_register_blocked(self):
        rows = good_sentences()
        rows[0] = {**rows[0], "register": "royal"}
        self.assertTrue(any("register" in d for d in self.run_case(rows)))

    def test_empty_sentence_blocked(self):
        rows = good_sentences()
        rows[0] = {**rows[0], "text": ""}
        self.assertTrue(any("empty sentence" in d
                            for d in self.run_case(rows)))


if __name__ == "__main__":
    unittest.main()
