#!/usr/bin/env python3
"""Automated QA for fr_CA mistakes/phrases/prepositions (schema v1).

Checks counts, sequential unique ids, required fields and JSON header,
U+FFFD, script leakage (Arabic fields: Arabic only; French fields:
standard Canadian French letters a-z, a a a a c e e i o o o u with
their diacritics only, no Arabic, no IPA, including wrong_fr_CA),
tanwin-on-alef ordering and missing tanwin, construction-type values
and shapes for prepositions (simple = one word, compound = contains a
space; French governs no nominal case), that each preposition form
actually occurs in its example, duplicate examples within and across
sections, wrong != correct, an intruder-form check (European forms
week-end, e-mail, shopping, parking, telephone portable,
petit-dejeuner, pull, bonnet, baskets, chaussettes, poubelle,
ferry may appear only inside wrong_fr_CA) with a literal negative
test per form and innocent Quebec forms that must produce zero hits, and a banned-root filter
(Arabic/English/French roots) with a literal-root negative test
plus innocent look-alike words (including porcelaine and vingt) that must produce
zero hits. QA proves form/filter/counts/ids, not full semantic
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
PREFIX = {"mistakes": "FRCA-MIS", "phrases": "FRCA-PHR",
          "prepositions": "FRCA-PREP"}
AR_FIELDS = ("ar_meaning", "example_ar", "note_ar")
FR_FIELDS = {"mistakes": ("correct_fr_CA", "example_fr_CA"),
             "phrases": ("phrase_fr_CA", "example_fr_CA"),
             "prepositions": ("preposition_fr_CA", "example_fr_CA")}
FR_LETTERS = set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
                 "àâäçéèêëîïôöùûüÿœæÀÂÄÇÉÈÊËÎÏÔÖÙÛÜŸŒÆ")
CONSTRUCTIONS = {"preposition_simple", "preposition_compound"}
IPA_CHARS = set("əʃʒθðŋɲɟɡɾɹɻʁχɣβɸʔɑɒɔɛɜɞɥɦɨʉʊɯɵɶʏʌʐʑʀʙʛʜʝʟʡʢʣʤʥʦʧʨʩʪʫʬʭʮʯ")
INTRUDERS = ["week-end", "e-mail", "shopping", "parking",
             "téléphone portable", "petit-déjeuner", "pull", "bonnet",
             "baskets", "chaussettes", "poubelle", "ferry"]
INNOCENT_QUEBEC = ["fin de semaine", "courriel", "magasinage",
                  "stationnement", "cellulaire", "déjeuner",
                  "chandail", "tuque", "espadrilles", "vidanges",
                  "traversier"]
BANNED_ROOTS = [
    "خمر", "خنزير", "قمار", "موسيقى", "غناء", "تدخين", "مخدرات", "سحر",
    "تنجيم", "أبراج", "ربا", "حضرتك",
    "wine", "beer", "pork", "gambling", "music", "tobacco", "horoscope",
    "magic", "alcohol", "drugs", "luck", "astrology",
    "dieu", "église", "mosquée", "prier", "saint", "bénédiction",
    "adieu", "vin", "bière", "porc", "jambon", "casino",
    "parier", "loterie", "musique", "chanson", "chanter", "guitare",
    "amoureux", "fumer", "cigarette", "drogue", "magie", "horoscope",
    "chance", "sorcière", "tuer", "guerre", "vengeance", "alcool",
    "tabac",
]
INNOCENT = ["porcelaine", "cantine", "imaginaire", "portion",
            "vingt", "twine", "قمر", "خميرة", "كبيرة"]
TANWIN_MISSING = ["جدا", "غدا", "مثالا", "شكرا", "لاحقا", "قليلا",
                  "عذرا", "حتما", "بعيدا", "أيضا", "مرحبا"]


def _hits(roots, text):
    low = text.casefold()
    return [r for r in roots
            if re.search(r"(?<!\w)" + re.escape(r) + r"(?!\w)", low)]


def banned_hits(text):
    return _hits(BANNED_ROOTS, text)


def intruder_hits(text):
    return _hits(INTRUDERS, text)


def main():
    errors = []
    total = 0
    all_examples = []
    for section, expected in EXPECTED.items():
        folder = STAGING / section / "fr_CA"
        path = folder / f"{section}.json"
        if not path.exists():
            errors.append(f"{section}: missing {path.name}")
            continue
        raw = path.read_text(encoding="utf-8")
        if "\ufffd" in raw:
            errors.append(f"{section}: U+FFFD in data")
        payload = json.loads(raw)
        header = {"lang": "fr_CA",
                  "language_name": "Canadian French",
                  "script": "Latn", "section": section,
                  "schema": "v1_proposed_pending_amal_approval",
                  "native_reviewed": False, "proprietary_safe": True,
                  "count": expected}
        for key, want in header.items():
            if payload.get(key) != want:
                errors.append(f"{section}: header {key} != {want!r}")
        records = payload.get("records", [])
        total += len(records)
        if len(records) != expected:
            errors.append(f"{section}: count {len(records)} != {expected}")
        ids = [r.get("id") for r in records]
        want = [f"{PREFIX[section]}-{i:03d}"
                for i in range(1, expected + 1)]
        if ids != want:
            errors.append(f"{section}: ids not sequential/unique")
        examples = [r.get("example_fr_CA") for r in records]
        all_examples += examples
        if len(set(examples)) != len(examples):
            errors.append(f"{section}: duplicate example_fr_CA")
        for r in records:
            rid = r.get("id", "?")
            for field in ("ar_meaning", "en_meaning", "example_fr_CA",
                          "example_ar", "note_ar", "register"):
                if not str(r.get(field, "")).strip():
                    errors.append(f"{rid}: empty {field}")
            if r.get("section") != section:
                errors.append(f"{rid}: bad section")
            if r.get("lang") != "fr_CA" or r.get("script") != "Latn":
                errors.append(f"{rid}: bad lang/script")
            if r.get("native_reviewed") is not False:
                errors.append(f"{rid}: native_reviewed not false")
            if r.get("proprietary_safe") is not True:
                errors.append(f"{rid}: proprietary_safe not true")
            if r.get("source") != "original_authored_v1":
                errors.append(f"{rid}: bad source")
            if r.get("register") not in ("neutral", "formal", "informal"):
                errors.append(f"{rid}: bad register")
            if section == "mistakes":
                if not str(r.get("wrong_fr_CA", "")).strip():
                    errors.append(f"{rid}: empty wrong_fr_CA")
                if not str(r.get("correct_fr_CA", "")).strip():
                    errors.append(f"{rid}: empty correct_fr_CA")
                if not str(r.get("error_type", "")).strip():
                    errors.append(f"{rid}: empty error_type")
                if r.get("wrong_fr_CA") == r.get("correct_fr_CA"):
                    errors.append(f"{rid}: wrong == correct")
            if section == "phrases":
                if not str(r.get("phrase_fr_CA", "")).strip():
                    errors.append(f"{rid}: empty phrase_fr_CA")
                if not str(r.get("category", "")).strip():
                    errors.append(f"{rid}: empty category")
            if section == "prepositions":
                form = str(r.get("preposition_fr_CA", ""))
                if not form.strip():
                    errors.append(f"{rid}: empty preposition_fr_CA")
                constr = r.get("governed_case")
                if constr not in CONSTRUCTIONS:
                    errors.append(f"{rid}: bad governed_case")
                elif constr == "preposition_simple" and " " in form:
                    errors.append(f"{rid}: simple form has space")
                elif constr == "preposition_compound" and \
                        " " not in form and "-" not in form and "'" not in form:
                    errors.append(
                        f"{rid}: compound form has no space/hyphen/apostrophe")
                if not re.search(
                        r"(?<!\w)" + re.escape(form.casefold()) +
                        r"(?!\w)",
                        str(r.get("example_fr_CA", "")).casefold()):
                    errors.append(f"{rid}: form absent from example")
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
                        errors.append(
                            f"{rid}: {field} tanwin not on alef/ta")
                for word in TANWIN_MISSING:
                    if re.search(r"(?<!\w)" + word + r"(?!ً)(?!\w)", text):
                        errors.append(
                            f"{rid}: {field} missing tanwin: {word}")
            es_check = list(FR_FIELDS[section])
            if section == "mistakes":
                es_check.append("wrong_fr_CA")
            for field in es_check:
                text = str(r.get(field, ""))
                if re.search(r"[\u0600-\u06FF\u0400-\u04FF]", text):
                    errors.append(
                        f"{rid}: {field} Arabic/Cyrillic leakage")
                if any(c in IPA_CHARS for c in text):
                    errors.append(f"{rid}: {field} IPA character")
                bad = [c for c in text
                       if c.isalpha() and c not in FR_LETTERS]
                if bad:
                    errors.append(
                        f"{rid}: {field} non-French letters {bad}")
            if re.search(r"[\u0600-\u06FF\u0400-\u04FF]",
                         str(r.get("en_meaning", ""))):
                errors.append(f"{rid}: en_meaning Arabic/Cyrillic leakage")
            for key, value in r.items():
                if isinstance(value, str):
                    hits = banned_hits(value)
                    if hits:
                        errors.append(f"{rid}: banned roots {hits}")
                    if key != "wrong_fr_CA":
                        ihits = intruder_hits(value)
                        if ihits:
                            errors.append(
                                f"{rid}: intruder forms outside "
                                f"wrong_fr_CA {ihits} in {key}")
        for name in ("build_fr_ca.py", "qa_fr_ca.py", "SCHEMA-v1.md",
                     "LANGUAGE-CARD-fr_CA.md", "ERRORS.md", "REPORT.md"):
            p = folder / name
            if not p.exists() or p.stat().st_size == 0:
                errors.append(f"{section}: missing/empty {name}")
            elif "\ufffd" in p.read_text(encoding="utf-8"):
                errors.append(f"{section}: U+FFFD in {name}")
        report = (folder / "REPORT.md").read_text(encoding="utf-8") \
            if (folder / "REPORT.md").exists() else ""
        for name in (f"{section}.json", "build_fr_ca.py",
                     "qa_fr_ca.py", "SCHEMA-v1.md",
                     "LANGUAGE-CARD-fr_CA.md", "ERRORS.md"):
            p = folder / name
            if p.exists():
                digest = hashlib.sha256(p.read_bytes()).hexdigest()
                if digest not in report:
                    errors.append(f"{section}: REPORT hash mismatch {name}")
    if len(set(all_examples)) != len(all_examples):
        errors.append("duplicate example_fr_CA across sections")
    neg_ok = 0
    for root in BANNED_ROOTS:
        if root in banned_hits(f"TEST {root} TEST"):
            neg_ok += 1
        else:
            errors.append(f"negative test missed root: {root}")
    intr_ok = 0
    for form in INTRUDERS:
        if form in intruder_hits(f"TEST {form} TEST"):
            intr_ok += 1
        else:
            errors.append(f"intruder negative test missed form: {form}")
    innocent_hits = {w: banned_hits(w) for w in INNOCENT if banned_hits(w)}
    if innocent_hits:
        errors.append(f"innocent look-alikes hit: {innocent_hits}")
    latin_hits = {w: intruder_hits(w) for w in INNOCENT_QUEBEC
                  if intruder_hits(w)}
    if latin_hits:
        errors.append(f"innocent Quebec forms hit: {latin_hits}")
    print(f"records={total} expected=150")
    print(f"negative_test_roots_caught={neg_ok}/{len(BANNED_ROOTS)}")
    print(f"intruder_negative_test_caught={intr_ok}/{len(INTRUDERS)}")
    print(f"innocent_lookalikes={len(INNOCENT)} hits={len(innocent_hits)}")
    print(f"innocent_quebec_forms={len(INNOCENT_QUEBEC)} "
          f"hits={len(latin_hits)}")
    if errors:
        print(f"QA FAIL errors={len(errors)}")
        for e in errors:
            print(" -", e)
        return 1
    print("QA PASS errors=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
