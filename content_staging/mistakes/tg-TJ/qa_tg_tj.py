#!/usr/bin/env python3
"""Automated QA for tg-TJ mistakes/phrases/prepositions (schema v1).

Checks counts, sequential unique ids, required fields, U+FFFD, script
leakage (Arabic fields: Arabic only; Tajik fields: Tajik Cyrillic only,
no Arabic, no Latin, no Russian ы/щ, no IPA/romanization), tanwin-on-alef
ordering, governed_case values, a banned-root filter with a literal-root
negative test plus innocent look-alikes at zero hits, and a Russian
intruder-form check (intruders allowed only in wrong_tg). QA proves
form/filter/counts/ids, not full semantic correctness
(native_reviewed=false). No paid tool used.
"""
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
LANG = "tg-TJ"
EXPECTED = {"mistakes": 50, "phrases": 60, "prepositions": 40}
PREFIX = {"mistakes": "TGTJ-MIS", "phrases": "TGTJ-PHR",
          "prepositions": "TGTJ-PREP"}
AR_FIELDS = ("ar_meaning", "example_ar", "note_ar")
TG_FIELDS = {"mistakes": ("correct_tg", "example_tg"),
             "phrases": ("phrase_tg", "example_tg"),
             "prepositions": ("preposition_tg", "example_tg")}
CASES = {"preposition_simple", "preposition_compound", "izafa_postposition"}
IPA_CHARS = set("əʃʒθðŋɲɟɡɾɹɻʁχɣβɸʔɑɒɔɛɜɞɥɦɨʉʊɯɵœɶʏʌʐʑʀʙʜʝʟʡʢʣʤʥʦʧʨʩʪʫʬʭʮʯ")
BANNED_ROOTS = [
    "خمر", "خنزير", "قمار", "موسيقى", "غناء", "تدخين", "مخدرات", "سحر",
    "تنجيم", "أبراج", "ربا", "حضرتك",
    "wine", "beer", "pork", "gambling", "music", "tobacco", "horoscope",
    "magic", "alcohol", "drugs", "luck", "astrology",
    "шароб", "арақ", "хук", "қимор", "мусиқӣ", "суруд", "тамоку",
    "сигарет", "нашъа", "ҷоду", "фол", "бахт", "рибо",
    "худо", "аллоҳ", "масҷид", "намоз", "дуо", "паёмбар", "қуръон",
    "рамазон", "ҳаҷ", "дин", "калисо",
]
INNOCENT = ["хуршед", "хушҳол", "баҳор", "духтар", "сурат", "قمر",
            "خميرة", "كبيرة"]
# Russian forms that must not appear outside wrong_tg.
INTRUDERS = ["спасибо", "пожалуйста", "здравствуйте", "хорошо", "да",
             "нет", "где", "когда", "как", "что", "кто", "почему",
             "сегодня", "завтра", "вчера", "дом", "школа", "книга",
             "вода", "хлеб", "друг", "город", "улица", "магазин",
             "рынок", "работа", "время", "деньги", "человек"]
INNOCENT_TG = ["ташаккур", "лутфан", "рӯзи", "хуб", "бале", "не",
               "куҷо", "кай", "чӣ", "кӣ", "чаро", "имрӯз", "пагоҳ",
               "дирӯз", "хона", "мактаб", "китоб", "об", "нон",
               "дӯст", "шаҳр", "кӯча", "мағоза", "бозор", "кор",
               "вақт", "пул", "одам"]
TANWIN_MISSING = ["جدا", "غدا", "مثالا", "شكرا", "لاحقا", "قليلا",
                  "عذرا", "حتما", "بعيدا", "أيضا", "مرحبا"]


def banned_hits(text):
    low = text.casefold()
    return [r for r in BANNED_ROOTS
            if re.search(r"(?<!\w)" + re.escape(r) + r"(?!\w)", low)]


def intruder_hits(text):
    low = text.casefold()
    return [r for r in INTRUDERS
            if re.search(r"(?<!\w)" + re.escape(r) + r"(?!\w)", low)]


def main():
    errors = []
    total = 0
    examples = []
    for section, expected in EXPECTED.items():
        folder = STAGING / section / LANG
        path = folder / f"{section}.json"
        if not path.exists():
            errors.append(f"{section}: missing {path.name}")
            continue
        raw = path.read_text(encoding="utf-8")
        if "\ufffd" in raw:
            errors.append(f"{section}: U+FFFD in data")
        payload = json.loads(raw)
        records = payload["records"]
        total += len(records)
        if len(records) != expected or payload["count"] != expected:
            errors.append(f"{section}: count {len(records)} != {expected}")
        if payload["lang"] != LANG or payload["script"] != "Cyrl":
            errors.append(f"{section}: lang/script header wrong")
        ids = [r["id"] for r in records]
        want = [f"{PREFIX[section]}-{i:03d}"
                for i in range(1, expected + 1)]
        if ids != want:
            errors.append(f"{section}: ids not sequential unique")
        for rec in records:
            rid = rec["id"]
            if rec["native_reviewed"] is not False:
                errors.append(f"{rid}: native_reviewed not false")
            if rec["proprietary_safe"] is not True:
                errors.append(f"{rid}: proprietary_safe not true")
            if rec["register"] not in ("neutral", "formal", "informal"):
                errors.append(f"{rid}: bad register")
            for field in AR_FIELDS:
                text = rec[field]
                if re.search(r"[A-Za-z\u0400-\u04FF]", text):
                    errors.append(f"{rid}: Latin/Cyrillic leak in {field}")
                for word in TANWIN_MISSING:
                    if re.search(r"(?<!\w)" + word + r"(?![ً\w])", text):
                        errors.append(f"{rid}: tanwin missing in {field}")
                if "اً" not in text and "ًا" in text:
                    errors.append(f"{rid}: tanwin order in {field}")
            for field in TG_FIELDS[section]:
                text = rec[field]
                if re.search(r"[A-Za-z]", text):
                    errors.append(f"{rid}: Latin leak in {field}")
                if re.search(r"[\u0600-\u06FF]", text):
                    errors.append(f"{rid}: Arabic leak in {field}")
                if re.search(r"[ыщЫЩ]", text):
                    errors.append(f"{rid}: Russian letter in {field}")
                if any(c in IPA_CHARS for c in text):
                    errors.append(f"{rid}: IPA leak in {field}")
                hits = intruder_hits(text)
                if hits:
                    errors.append(f"{rid}: Russian intruder {hits} in {field}")
            for field, text in rec.items():
                if isinstance(text, str):
                    hits = banned_hits(text)
                    if hits:
                        errors.append(f"{rid}: banned {hits} in {field}")
            examples.append(rec["example_tg"])
            if section == "prepositions":
                if rec["governed_case"] not in CASES:
                    errors.append(f"{rid}: bad governed_case")
                if rec["preposition_tg"] not in rec["example_tg"].casefold():
                    errors.append(f"{rid}: preposition absent in example")
            if section == "mistakes" and rec["wrong_tg"] == rec["correct_tg"]:
                errors.append(f"{rid}: wrong equals correct")
        report = (folder / "REPORT.md").read_text(encoding="utf-8")
        for name in (f"{section}.json", "build_tg_tj.py", "qa_tg_tj.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-tg-TJ.md",
                     "ERRORS.md"):
            digest = hashlib.sha256((folder / name).read_bytes()).hexdigest()
            if digest not in report:
                errors.append(f"{section}: stale hash for {name}")
    if len(examples) != len(set(examples)):
        errors.append("duplicate examples across sections")
    caught = sum(1 for r in BANNED_ROOTS if banned_hits(r))
    innocent_hits = sum(len(banned_hits(w)) for w in INNOCENT)
    intruder_caught = sum(1 for r in INTRUDERS if intruder_hits(r))
    innocent_tg_hits = sum(len(intruder_hits(w)) for w in INNOCENT_TG)
    print(f"records={total} expected=150")
    print(f"negative_test_roots_caught={caught}/{len(BANNED_ROOTS)}")
    print(f"innocent_lookalikes={len(INNOCENT)} hits={innocent_hits}")
    print(f"intruder_negative_caught={intruder_caught}/{len(INTRUDERS)}")
    print(f"innocent_tajik_forms={len(INNOCENT_TG)} "
          f"hits={innocent_tg_hits}")
    if caught != len(BANNED_ROOTS):
        errors.append("negative test failed")
    if innocent_hits:
        errors.append("innocent look-alikes hit")
    if intruder_caught != len(INTRUDERS):
        errors.append("intruder negative test failed")
    if innocent_tg_hits:
        errors.append("innocent Tajik forms hit")
    if errors:
        print("QA FAIL errors=" + str(len(errors)))
        for err in errors[:40]:
            print(" -", err)
        return 1
    print("QA PASS errors=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
