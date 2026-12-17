#!/usr/bin/env python3
"""Automated QA for eu mistakes/phrases/prepositions (schema v1).

Checks counts, sequential unique ids, required fields, U+FFFD, script
leakage (Arabic fields: Arabic only; Basque fields: standard Batua
letters only, no Arabic, no IPA/romanization), tanwin-on-alef
ordering, attachment-type values for the functional preposition
equivalents (case suffixes/postpositions; Basque has no separate
prepositions), and a banned-root filter with a literal-root negative
test plus innocent look-alike words that must produce zero hits. QA
proves form/filter/counts/ids, not full semantic correctness
(native_reviewed=false).
"""
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
EXPECTED = {"mistakes": 50, "phrases": 60, "prepositions": 40}
PREFIX = {"mistakes": "EU-MIS", "phrases": "EU-PHR", "prepositions": "EU-PREP"}
AR_FIELDS = ("ar_meaning", "example_ar", "note_ar")
EU_FIELDS = {"mistakes": ("correct_eu", "example_eu"),
             "phrases": ("phrase_eu", "example_eu"),
             "prepositions": ("preposition_eu", "example_eu")}
BASQUE = set("abdefghijklmnñoprstuxz"
             "ABDEFGHIJKLMNÑOPRSTUXZ")
ATTACH = {"case_suffix_inessive", "case_suffix_allative",
          "case_suffix_ablative", "case_suffix_terminative",
          "case_suffix_directional", "case_suffix_locative_genitive",
          "case_suffix_comitative", "case_suffix_benefactive",
          "case_suffix_causal", "case_suffix_instrumental",
          "postposition_partitive", "postposition_genitive",
          "postposition_dative", "postposition_adverb",
          "postposition_inessive", "postposition_allative"}
IPA_CHARS = set("əʃʒθðŋɲɟɡɾɹɻʁχɣβɸʔɑɒɔɛɜɞɥɦɨʉʊɯɵœɶʏʌʐʑʀʙʛʜʝʟʡʢʣʤʥʦʧʨʩʪʫʬʭʮʯ")
BANNED_ROOTS = [
    "خمر", "خنزير", "قمار", "موسيقى", "غناء", "تدخين", "مخدرات", "سحر",
    "تنجيم", "أبراج", "ربا", "حضرتك",
    "wine", "beer", "pork", "gambling", "music", "tobacco", "horoscope",
    "magic", "alcohol", "drugs", "luck", "astrology",
    "ardoa", "garagardoa", "txerria", "apustua", "musika", "abestia",
    "tabakoa", "droga", "magia", "sorgina", "horoskopoa", "jainkoa",
    "eliza", "meskita", "otoitza", "bekatua", "aingerua", "santua",
    "zortea", "gabonak", "lukurua",
]
INNOCENT = ["ardura", "elikagaia", "jokoa", "denda", "twine", "قمر",
            "خميرة", "كبيرة"]
TANWIN_MISSING = ["جدا", "غدا", "مثالا", "شكرا", "لاحقا", "قليلا",
                  "عذرا", "حتما", "بعيدا", "أيضا", "مرحبا"]


def banned_hits(text):
    low = text.casefold()
    return [r for r in BANNED_ROOTS
            if re.search(r"(?<!\w)" + re.escape(r) + r"(?!\w)", low)]


def main():
    errors = []
    total = 0
    for section, expected in EXPECTED.items():
        folder = STAGING / section / "eu"
        path = folder / f"{section}.json"
        if not path.exists():
            errors.append(f"{section}: missing {path.name}")
            continue
        raw = path.read_text(encoding="utf-8")
        if "\ufffd" in raw:
            errors.append(f"{section}: U+FFFD in data")
        payload = json.loads(raw)
        records = payload.get("records", [])
        total += len(records)
        if len(records) != expected or payload.get("count") != expected:
            errors.append(f"{section}: count {len(records)} != {expected}")
        ids = [r.get("id") for r in records]
        want = [f"{PREFIX[section]}-{i:03d}" for i in range(1, expected + 1)]
        if ids != want:
            errors.append(f"{section}: ids not sequential/unique")
        examples = [r.get("example_eu") for r in records]
        if len(set(examples)) != len(examples):
            errors.append(f"{section}: duplicate example_eu")
        for r in records:
            rid = r.get("id", "?")
            for field in ("ar_meaning", "en_meaning", "example_eu",
                          "example_ar", "note_ar", "register"):
                if not str(r.get(field, "")).strip():
                    errors.append(f"{rid}: empty {field}")
            if r.get("lang") != "eu" or r.get("script") != "Latn":
                errors.append(f"{rid}: bad lang/script")
            if r.get("native_reviewed") is not False:
                errors.append(f"{rid}: native_reviewed not false")
            if r.get("proprietary_safe") is not True:
                errors.append(f"{rid}: proprietary_safe not true")
            if r.get("register") not in ("neutral", "formal", "informal"):
                errors.append(f"{rid}: bad register")
            if section == "mistakes" and r.get("wrong_eu") == r.get("correct_eu"):
                errors.append(f"{rid}: wrong == correct")
            if section == "prepositions" and r.get("governed_case") not in ATTACH:
                errors.append(f"{rid}: bad governed_case")
            for field in AR_FIELDS:
                text = str(r.get(field, ""))
                if not re.search(r"[\u0600-\u06FF]", text):
                    errors.append(f"{rid}: {field} has no Arabic")
                if re.search(r"[A-Za-zÀ-ÖØ-öø-ÿ\u0400-\u04FF]", text):
                    errors.append(f"{rid}: {field} Latin/Cyrillic leakage")
                if "ًا" in text:
                    errors.append(f"{rid}: {field} tanwin before alef")
                for m in re.finditer("ً", text):
                    if m.start() == 0 or text[m.start() - 1] not in "اةء":
                        errors.append(f"{rid}: {field} tanwin not on alef/ta")
                for word in TANWIN_MISSING:
                    if re.search(r"(?<!\w)" + word + r"(?!ً)(?!\w)", text):
                        errors.append(f"{rid}: {field} missing tanwin: {word}")
            for field in EU_FIELDS[section]:
                text = str(r.get(field, ""))
                if re.search(r"[\u0600-\u06FF]", text):
                    errors.append(f"{rid}: {field} Arabic leakage")
                if any(c in IPA_CHARS for c in text):
                    errors.append(f"{rid}: {field} IPA character")
                bad = [c for c in text if c.isalpha() and c not in BASQUE]
                if bad:
                    errors.append(f"{rid}: {field} non-Basque letters {bad}")
            if section == "mistakes":
                wrong = str(r.get("wrong_eu", ""))
                if re.search(r"[\u0600-\u06FF\u0400-\u04FF]", wrong):
                    errors.append(f"{rid}: wrong_eu Arabic/Cyrillic leakage")
                bad = [c for c in wrong if c.isalpha() and c not in BASQUE]
                if bad:
                    errors.append(f"{rid}: wrong_eu non-Basque letters {bad}")
            if re.search(r"[\u0600-\u06FF\u0400-\u04FF]",
                         str(r.get("en_meaning", ""))):
                errors.append(f"{rid}: en_meaning Arabic/Cyrillic leakage")
            for value in r.values():
                if isinstance(value, str):
                    hits = banned_hits(value)
                    if hits:
                        errors.append(f"{rid}: banned roots {hits}")
        for name in ("build_eu.py", "qa_eu.py", "SCHEMA-v1.md",
                     "LANGUAGE-CARD-eu.md", "ERRORS.md", "REPORT.md"):
            p = folder / name
            if not p.exists() or p.stat().st_size == 0:
                errors.append(f"{section}: missing/empty {name}")
            elif "\ufffd" in p.read_text(encoding="utf-8"):
                errors.append(f"{section}: U+FFFD in {name}")
        report = (folder / "REPORT.md").read_text(encoding="utf-8") \
            if (folder / "REPORT.md").exists() else ""
        for name in (f"{section}.json", "build_eu.py", "qa_eu.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-eu.md", "ERRORS.md"):
            p = folder / name
            if p.exists():
                digest = hashlib.sha256(p.read_bytes()).hexdigest()
                if digest not in report:
                    errors.append(f"{section}: REPORT hash mismatch {name}")
    neg_ok = 0
    for root in BANNED_ROOTS:
        if root in banned_hits(f"TEST {root} TEST"):
            neg_ok += 1
        else:
            errors.append(f"negative test missed root: {root}")
    innocent_hits = {w: banned_hits(w) for w in INNOCENT if banned_hits(w)}
    if innocent_hits:
        errors.append(f"innocent look-alikes hit: {innocent_hits}")
    print(f"records={total} expected=150")
    print(f"negative_test_roots_caught={neg_ok}/{len(BANNED_ROOTS)}")
    print(f"innocent_lookalikes={len(INNOCENT)} hits={len(innocent_hits)}")
    if errors:
        print(f"QA FAIL errors={len(errors)}")
        for e in errors:
            print(" -", e)
        return 1
    print("QA PASS errors=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
