#!/usr/bin/env python3
"""Tests for native-review packs. Synthetic decisions only: these prove
the plumbing, never that a native speaker reviewed anything."""
import json
import pathlib
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from coverage_report import coverage
from import_decisions import apply_arb, validate
from review_lib import (arb_context, build_items, items_to_csv, load_arb,
                        load_languages, pack_digest, parse_doubtful,
                        read_decisions, replacement_problems)

LANGS = {l["code"]: l for l in load_languages()}
EN, CONTEXT = load_arb("en"), arb_context()


def pack_for(code, cap=30, doubtful=()):
    items = build_items(LANGS[code], EN, CONTEXT, list(doubtful), cap)
    return {"lang": LANGS[code], "digest": pack_digest(items),
            "items": items}


class ExportTest(unittest.TestCase):
    def test_all_81_locales_build_packs(self):
        self.assertEqual(len(LANGS), 81)
        for code in LANGS:
            items = build_items(LANGS[code], EN, CONTEXT, [], cap=10)
            self.assertEqual(len(items), 10, code)
            self.assertTrue(all(not i["decision"] for i in items))

    def test_priority_order_and_determinism(self):
        doubtful = [{"key": "W00001", "branch": "basics", "lang": "de",
                     "source_en": "thanks", "current": "danke / vielen Dank"}]
        first = build_items(LANGS["de"], EN, CONTEXT, doubtful, cap=50)
        second = build_items(LANGS["de"], EN, CONTEXT, doubtful, cap=50)
        self.assertEqual([i["item_id"] for i in first],
                         [i["item_id"] for i in second])
        self.assertEqual(first[0]["kind"], "doubtful")
        self.assertEqual(first[0]["priority"], 1)
        priorities = [i["priority"] for i in first]
        self.assertEqual(priorities, sorted(priorities))

    def test_cap_mixes_priorities_not_only_placeholders(self):
        items = build_items(LANGS["de"], EN, CONTEXT, [], cap=200)
        priorities = {i["priority"] for i in items}
        self.assertIn(2, priorities)
        self.assertIn(4, priorities)  # sample survives the 237 P2 keys
        self.assertEqual(len(items), 200)

    def test_variant_reviews_inherited_text(self):
        items = build_items(LANGS["pt_PT"], EN, CONTEXT, [], cap=0)
        self.assertTrue(any("inherited from pt" in i["reason"]
                            for i in items))
        self.assertTrue(all(i["tag"] == "pt-PT" for i in items))

    def test_rtl_direction_from_script(self):
        for code in ("ar", "fa", "ur", "pa_Arab"):
            self.assertEqual(LANGS[code]["direction"], "rtl", code)
        self.assertEqual(LANGS["tg"]["direction"], "ltr")
        self.assertEqual(LANGS["tg"]["script"], "Cyrl")

    def test_doubtful_parser_skips_non_live_and_religious(self):
        text = ("| W00453 | home | prayer mat |\n"
                "| W00149 | ideas | limit | id | batas / maksimum |\n"
                "| W00018 | greet | thanks | jv | matur nuwun / suwun |\n")
        with tempfile.TemporaryDirectory() as tmp:
            path = pathlib.Path(tmp) / "DOUBTFUL_WORDS.md"
            path.write_text(text, "utf-8")
            rows, skipped = parse_doubtful(path, set(LANGS))
        self.assertEqual([r["lang"] for r in rows], ["id"])
        self.assertEqual(skipped, 1)  # jv not live; prayer row has no lang


class GuardTest(unittest.TestCase):
    def problems(self, code, source, current, replacement, note=""):
        return replacement_problems(LANGS[code], source, current,
                                    replacement, note)

    def test_placeholder_loss_and_invention_rejected(self):
        self.assertTrue(self.problems("de", "{count} cards", "x", "Karten"))
        self.assertTrue(self.problems(
            "de", "Cards", "Karten", "{count} Karten"))

    def test_icu_plural_branch_text_is_not_a_placeholder(self):
        source = "{count, plural, =1{Review 1 card} other{Review {count} cards}}"
        good = "{count, plural, =1{1 Karte} other{{count} Karten}}"
        self.assertFalse(self.problems("de", source, good, good))
        renamed = "{count, plural, =1{1 Karte} sonst{{count} Karten}}"
        self.assertTrue(self.problems("de", source, good, renamed))
        # Arabic plural categories differ from English and must be kept.
        ar_source = "{days, plural, =1{1 day} other{{days} days}}"
        ar_current = ("{days, plural, zero{اليوم} one{يوم} two{يومان} "
                      "few{{days} أيام} many{{days} يوماً} "
                      "other{{days} يوم}}")
        self.assertFalse(self.problems(
            "ar", ar_source, ar_current, ar_current))

    def test_ipa_rejected_but_azerbaijani_schwa_allowed(self):
        self.assertTrue(self.problems("de", "Home", "Start", "həʊm"))
        self.assertFalse(self.problems("az", "Home", "Ana", "Əsas səhifə"))

    def test_transliteration_and_fallback_rejected(self):
        self.assertTrue(self.problems("ar", "Home", "الرئيسية", "al-bayt"))
        self.assertTrue(self.problems("fr", "Home", "Accueil", "Home"))
        self.assertFalse(self.problems(
            "fr", "Deep Focus", "Deep Focus", "Deep Focus",
            note="identical-ok brand name"))

    def test_clean_filter_and_banned_arabic(self):
        self.assertTrue(self.problems("de", "Drink", "Getränk", "beer"))
        self.assertTrue(self.problems("ar", "Please", "يرجى", "حضرتك"))


class ImportTest(unittest.TestCase):
    def test_round_trip_csv_and_decisions(self):
        pack = pack_for("de")
        rows = read_decisions_from_text(items_to_csv(pack["items"]))
        rows[0]["decision"] = "accept"
        ui = next(r for r in rows[1:] if r["kind"] == "ui")
        ui["decision"] = "replace"
        # Synthetic replacement that preserves every {placeholder}.
        ui["replacement"] = ui["current"] + " (Test)"
        problems, decided = validate(pack, rows)
        self.assertEqual(problems, [])
        self.assertEqual(len(decided), 2)

    def test_stale_pack_and_unknown_item_rejected(self):
        pack = pack_for("de")
        rows = [{"item_id": pack["items"][0]["item_id"],
                 "decision": "accept", "current": "tampered",
                 "source_en": pack["items"][0]["source_en"]},
                {"item_id": "de:ui:nope", "decision": "accept"}]
        problems, _ = validate(pack, rows)
        self.assertEqual(len(problems), 2)

    def test_reject_needs_note_replace_needs_text(self):
        pack = pack_for("fr")
        rows = [{"item_id": pack["items"][0]["item_id"],
                 "decision": "reject"},
                {"item_id": pack["items"][1]["item_id"],
                 "decision": "replace", "replacement": ""}]
        problems, _ = validate(pack, rows)
        self.assertEqual(len(problems), 2)

    def test_apply_arb_writes_delta_only(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            (root / "lib/l10n").mkdir(parents=True)
            arb = root / "lib/l10n/app_pt_PT.arb"
            arb.write_text(json.dumps(
                {"@@locale": "pt_PT", "navHome": "Início"}), "utf-8")
            decided = [{"kind": "ui", "decision": "replace",
                        "lang": "pt_PT", "key": "navTasks",
                        "replacement": "Tarefas"},
                       {"kind": "doubtful", "decision": "replace",
                        "lang": "pt_PT", "key": "W00001",
                        "replacement": "obrigado"}]
            self.assertEqual(apply_arb(decided, root), 1)
            data = json.loads(arb.read_text("utf-8"))
            self.assertEqual(data["navTasks"], "Tarefas")
            self.assertNotIn("W00001", data)


class CoverageTest(unittest.TestCase):
    def test_coverage_covers_81_and_claims_no_review(self):
        rows = coverage()
        self.assertEqual(len(rows), 81)
        self.assertTrue(all(r["naturalness"] == "UNKNOWN" for r in rows))
        pt = next(r for r in rows if r["code"] == "pt_PT")
        self.assertGreater(pt["ui_keys_inherited"], 0)
        self.assertEqual(pt["ui_keys_own"] + pt["ui_keys_inherited"],
                         pt["ui_keys_total"])


def read_decisions_from_text(csv_text):
    with tempfile.TemporaryDirectory() as tmp:
        path = pathlib.Path(tmp) / "filled.csv"
        path.write_text(csv_text, "utf-8")
        return read_decisions(path)


if __name__ == "__main__":
    unittest.main()
