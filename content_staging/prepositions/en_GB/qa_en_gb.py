#!/usr/bin/env python3
"""Automated QA for en_GB mistakes/phrases/prepositions (schema v1).

Checks counts, sequential unique ids, required fields, U+FFFD, script
leakage (Arabic fields: Arabic only; English fields: standard British
English letters a-z only, no Arabic, no IPA), tanwin-on-alef ordering,
construction-type values and shapes for prepositions (simple = one
word, compound = contains a space; English governs no nominal case),
that each preposition form actually occurs in its example, a
banned-root filter with a literal-root negative test plus innocent
look-alike words that must produce zero hits, and an American-spelling
filter: a documented US spelling/vocabulary list is banned from every
correct/example/phrase/preposition/gloss field (it may appear only in
the wrong field of mistakes, where it is the error taught), with its
own negative test and British innocent forms that must not be flagged.
QA proves form/filter/counts/ids/spelling, not full semantic
correctness (native_reviewed=false).
"""
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
EXPECTED = {"mistakes": 50, "phrases": 60, "prepositions": 40}
PREFIX = {"mistakes": "ENGB-MIS", "phrases": "ENGB-PHR",
          "prepositions": "ENGB-PREP"}
AR_FIELDS = ("ar_meaning", "example_ar", "note_ar")
EN_FIELDS = {"mistakes": ("correct_en_gb", "example_en_gb"),
             "phrases": ("phrase_en_gb", "example_en_gb"),
             "prepositions": ("preposition_en_gb", "example_en_gb")}
EN_LETTERS = set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ")
CONSTRUCTIONS = {"preposition_simple", "preposition_compound"}
IPA_CHARS = set("əʃʒθðŋɲɟɡɾɹɻʁχɣβɸʔɑɒɔɛɜɞɥɦɨʉʊɯɵœɶʏʌʐʑʀʙʛʜʝʟʡʢʣʤʥʦʧʨʩʪʫʬʭʮʯ")
BANNED_ROOTS = [
    "خمر", "خنزير", "قمار", "موسيقى", "غناء", "تدخين", "مخدرات", "سحر",
    "تنجيم", "أبراج", "ربا", "حضرتك",
    "wine", "beer", "whisky", "vodka", "alcohol", "pork", "ham",
    "bacon", "gambling", "betting", "casino", "music", "song",
    "singing", "guitar", "tobacco", "smoking", "cigarette", "drugs",
    "horoscope", "astrology", "magic", "witch", "ghost", "luck",
    "dating", "boyfriend", "girlfriend", "usury", "kill", "murder",
    "gun", "bomb", "god", "church", "mosque", "prayer", "pray",
    "angel", "devil", "heaven", "hell", "bless", "holy", "priest",
    "sin",
]
INNOCENT = ["twine", "plucky", "since", "single", "begun", "passage",
            "class", "angle", "warm", "قمر", "خميرة", "كبيرة"]
# American spellings/vocabulary banned outside the wrong field.
# Deliberately excluded as valid British too: check (verb), program
# (computing), meter (device), story (tale), draft (bank/air sense
# aside), fall (verb), line (general sense).
US_SPELLINGS = [
    "color", "colors", "favorite", "flavor", "behavior", "neighbor",
    "honor", "labor", "humor", "organize", "organized", "realize",
    "center", "theater", "traveled", "traveling", "gray", "mom",
    "vacation", "apartment", "elevator", "sidewalk", "soccer",
    "math", "gotten", "license", "practice", "tire", "curb",
    "jewelry", "pajamas", "airplane", "catalog", "dialog", "defense",
    "offense", "fiber", "liter", "faucet", "flashlight", "sneakers",
    "candy", "cookie", "cookies", "fries", "trash", "garbage",
    "truck", "cellphone", "pants",
]
US_INNOCENT = ["colour", "favourite", "organise", "centre", "grey",
               "mum", "holiday", "flat", "lift", "pavement",
               "football", "maths", "cheque", "licence", "practise",
               "trousers", "bill", "queue", "chemist", "fortnight"]
TANWIN_MISSING = ["جدا", "غدا", "مثالا", "شكرا", "لاحقا", "قليلا",
                  "عذرا", "حتما", "بعيدا", "أيضا", "مرحبا"]


def word_hits(roots, text):
    low = text.casefold()
    return [r for r in roots
            if re.search(r"(?<!\w)" + re.escape(r) + r"(?!\w)", low)]


def banned_hits(text):
    return word_hits(BANNED_ROOTS, text)


def us_hits(text):
    return word_hits(US_SPELLINGS, text)


def main():
    errors = []
    total = 0
    all_examples = []
    for section, expected in EXPECTED.items():
        folder = STAGING / section / "en_GB"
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
        want = [f"{PREFIX[section]}-{i:03d}"
                for i in range(1, expected + 1)]
        if ids != want:
            errors.append(f"{section}: ids not sequential/unique")
        examples = [r.get("example_en_gb") for r in records]
        all_examples += examples
        if len(set(examples)) != len(examples):
            errors.append(f"{section}: duplicate example_en_gb")
        for r in records:
            rid = r.get("id", "?")
            for field in ("ar_meaning", "en_meaning", "example_en_gb",
                          "example_ar", "note_ar", "register"):
                if not str(r.get(field, "")).strip():
                    errors.append(f"{rid}: empty {field}")
            if r.get("lang") != "en_GB" or r.get("script") != "Latn":
                errors.append(f"{rid}: bad lang/script")
            if r.get("native_reviewed") is not False:
                errors.append(f"{rid}: native_reviewed not false")
            if r.get("proprietary_safe") is not True:
                errors.append(f"{rid}: proprietary_safe not true")
            if r.get("register") not in ("neutral", "formal",
                                          "informal"):
                errors.append(f"{rid}: bad register")
            if section == "mistakes":
                if r.get("wrong_en_gb") == r.get("correct_en_gb"):
                    errors.append(f"{rid}: wrong == correct")
                etype = str(r.get("error_type", ""))
                if not (etype.startswith("gb_") or
                        etype.startswith("core_")):
                    errors.append(f"{rid}: error_type not gb_/core_")
            if section == "prepositions":
                form = str(r.get("preposition_en_gb", ""))
                constr = r.get("governed_case")
                if constr not in CONSTRUCTIONS:
                    errors.append(f"{rid}: bad governed_case")
                elif constr == "preposition_simple" and " " in form:
                    errors.append(f"{rid}: simple form has space")
                elif constr == "preposition_compound" and \
                        " " not in form and "-" not in form:
                    errors.append(f"{rid}: compound form has no space")
                if not re.search(r"(?<!\w)" + re.escape(form) +
                                 r"(?!\w)",
                                 str(r.get("example_en_gb", ""))
                                 .casefold()):
                    errors.append(f"{rid}: form absent from example")
            for field in AR_FIELDS:
                text = str(r.get(field, ""))
                if not re.search(r"[\u0600-\u06FF]", text):
                    errors.append(f"{rid}: {field} has no Arabic")
                if re.search(r"[A-Za-zÀ-ÖØ-öø-ÿ\u0400-\u04FF]", text):
                    errors.append(f"{rid}: {field} Latin/Cyrillic leak")
                if "ًا" in text:
                    errors.append(f"{rid}: {field} tanwin before alef")
                for m in re.finditer("ً", text):
                    if m.start() == 0 or \
                            text[m.start() - 1] not in "اةء":
                        errors.append(
                            f"{rid}: {field} tanwin not on alef/ta")
                for word in TANWIN_MISSING:
                    if re.search(r"(?<!\w)" + word + r"(?!ً)(?!\w)",
                                 text):
                        errors.append(
                            f"{rid}: {field} missing tanwin: {word}")
            for field in EN_FIELDS[section] + ("en_meaning",):
                text = str(r.get(field, ""))
                if re.search(r"[\u0600-\u06FF\u0400-\u04FF]", text):
                    errors.append(f"{rid}: {field} Arabic/Cyrillic leak")
                if any(c in IPA_CHARS for c in text):
                    errors.append(f"{rid}: {field} IPA character")
                bad = [c for c in text
                       if c.isalpha() and c not in EN_LETTERS]
                if bad:
                    errors.append(f"{rid}: {field} non-English {bad}")
                hits = us_hits(text)
                if hits:
                    errors.append(f"{rid}: {field} US spelling {hits}")
            if section == "mistakes":
                wrong = str(r.get("wrong_en_gb", ""))
                if re.search(r"[\u0600-\u06FF\u0400-\u04FF]", wrong):
                    errors.append(f"{rid}: wrong Arabic/Cyrillic leak")
                bad = [c for c in wrong
                       if c.isalpha() and c not in EN_LETTERS]
                if bad:
                    errors.append(f"{rid}: wrong non-English {bad}")
            for value in r.values():
                if isinstance(value, str):
                    hits = banned_hits(value)
                    if hits:
                        errors.append(f"{rid}: banned roots {hits}")
        for name in ("build_en_gb.py", "qa_en_gb.py", "SCHEMA-v1.md",
                     "LANGUAGE-CARD-en_GB.md", "ERRORS.md",
                     "REPORT.md"):
            p = folder / name
            if not p.exists() or p.stat().st_size == 0:
                errors.append(f"{section}: missing/empty {name}")
            elif "\ufffd" in p.read_text(encoding="utf-8"):
                errors.append(f"{section}: U+FFFD in {name}")
        report = (folder / "REPORT.md").read_text(encoding="utf-8") \
            if (folder / "REPORT.md").exists() else ""
        for name in (f"{section}.json", "build_en_gb.py", "qa_en_gb.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-en_GB.md",
                     "ERRORS.md"):
            p = folder / name
            if p.exists():
                digest = hashlib.sha256(p.read_bytes()).hexdigest()
                if digest not in report:
                    errors.append(f"{section}: REPORT hash mismatch "
                                  f"{name}")
    if len(set(all_examples)) != len(all_examples):
        errors.append("duplicate example_en_gb across sections")
    neg_ok = 0
    for root in BANNED_ROOTS:
        if root in banned_hits(f"TEST {root} TEST"):
            neg_ok += 1
        else:
            errors.append(f"negative test missed root: {root}")
    innocent_hits = {w: banned_hits(w) for w in INNOCENT
                     if banned_hits(w)}
    if innocent_hits:
        errors.append(f"innocent look-alikes hit: {innocent_hits}")
    us_neg_ok = 0
    for word in US_SPELLINGS:
        if word in us_hits(f"TEST {word} TEST"):
            us_neg_ok += 1
        else:
            errors.append(f"US negative test missed: {word}")
    us_innocent_hits = {w: us_hits(w) for w in US_INNOCENT
                        if us_hits(w)}
    if us_innocent_hits:
        errors.append(f"British forms flagged as US: "
                      f"{us_innocent_hits}")
    print(f"records={total} expected=150")
    print(f"negative_test_roots_caught={neg_ok}/{len(BANNED_ROOTS)}")
    print(f"innocent_lookalikes={len(INNOCENT)} "
          f"hits={len(innocent_hits)}")
    print(f"us_spelling_negative_caught={us_neg_ok}/"
          f"{len(US_SPELLINGS)}")
    print(f"british_innocent={len(US_INNOCENT)} "
          f"hits={len(us_innocent_hits)}")
    if errors:
        print(f"QA FAIL errors={len(errors)}")
        for e in errors:
            print(" -", e)
        return 1
    print("QA PASS errors=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
