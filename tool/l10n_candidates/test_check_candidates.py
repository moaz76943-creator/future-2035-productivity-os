#!/usr/bin/env python3
"""Tests for the non-live candidate gate (check_candidates.py)."""
import copy
import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import check_candidates as cc  # noqa: E402


class CandidateGateTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data, cls.live, cls.support = cc.load()

    def mutated(self, fn):
        data = copy.deepcopy(self.data)
        fn(data)
        return cc.problems(data, self.live, self.support)

    def test_staging_file_passes(self):
        self.assertEqual(cc.problems(self.data, self.live, self.support), [])

    def test_live_scope_is_untouched_81(self):
        self.assertEqual(len(self.live), 81)
        live_codes = {l["code"] for l in self.live}
        for c in self.data["candidates"]:
            self.assertNotIn(c["code"], live_codes)
            self.assertFalse(c["live"])

    def test_complete_approved_list_present(self):
        if not self.data.get("complete_list"):
            # Pilot stage: a strict subset of the approved list, nothing else.
            bases = {cc.base_code(c["code"]) for c in self.data["candidates"]
                     if c["kind"] == "new_language"}
            self.assertTrue(bases and bases <= cc.APPROVED_NEW)
            return
        bases = {cc.base_code(c["code"]) for c in self.data["candidates"]
                 if c["kind"] == "new_language"}
        deltas = {c["code"] for c in self.data["candidates"]
                  if c["kind"] == "regional_delta"}
        self.assertEqual(bases, cc.APPROVED_NEW)
        self.assertEqual(deltas, cc.APPROVED_DELTAS)

    def test_banned_language_is_rejected(self):
        def add_banned(data):
            bad = copy.deepcopy(data["candidates"][0])
            bad.update(code="he", tag="he-IL", english="Hebrew")
            data["candidates"].append(bad)
        errs = self.mutated(add_banned)
        self.assertTrue(any("banned" in e for e in errs), errs)

    def test_unapproved_language_is_rejected(self):
        def add_unapproved(data):
            bad = copy.deepcopy(data["candidates"][0])
            bad.update(code="ig", tag="ig-NG", english="Igbo", script="Latn")
            data["candidates"].append(bad)
        errs = self.mutated(add_unapproved)
        self.assertTrue(any("not on the approved" in e for e in errs), errs)

    def test_live_candidate_is_rejected(self):
        errs = self.mutated(lambda d: d["candidates"][0].update(live=True))
        self.assertTrue(any("live must be false" in e for e in errs), errs)

    def test_direction_must_match_script(self):
        errs = self.mutated(lambda d: d["candidates"][0].update(direction="rtl"))
        self.assertTrue(any("runs ltr" in e for e in errs), errs)

    def test_gate_overclaim_is_rejected(self):
        def overclaim(data):
            for c in data["candidates"]:
                if not cc.derived_gates(c, self.support)["material_texts"]:
                    c["gates"]["material_texts"] = True
                    return
            data["candidates"][0]["gates"]["intl_dates"] = False
        errs = self.mutated(overclaim)
        self.assertTrue(any("repo sources say" in e for e in errs), errs)

    def test_missing_gate_needs_named_blocker(self):
        def strip_blockers(data):
            for c in data["candidates"]:
                c["blockers"] = [b for b in c["blockers"]
                                 if "material_texts" not in b]
        errs = self.mutated(strip_blockers)
        if any(not cc.derived_gates(c, self.support)["material_texts"]
               for c in self.data["candidates"]):
            self.assertTrue(any("material_texts is missing" in e for e in errs), errs)
        else:
            self.assertEqual(errs, [])

    def test_blocked_register_needs_blocker(self):
        def block_register(data):
            c = data["candidates"][0]
            c["register"] = {"status": "blocked", "note": "choice pending"}
            c["blockers"] = []
        errs = self.mutated(block_register)
        self.assertTrue(any("no blocker names why" in e for e in errs), errs)

    def test_tts_must_stay_unknown(self):
        errs = self.mutated(
            lambda d: d["candidates"][0]["tts"].update(status="available"))
        self.assertTrue(any("unknown_device_dependent" in e for e in errs), errs)

    def test_no_content_claims(self):
        errs = self.mutated(
            lambda d: d["candidates"][0].update(content_status="drafted"))
        self.assertTrue(any("not_started" in e for e in errs), errs)


if __name__ == "__main__":
    unittest.main()
