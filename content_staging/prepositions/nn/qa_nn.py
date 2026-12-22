#!/usr/bin/env python3
"""Automated QA for nn mistakes/phrases/prepositions (schema v1).

Checks counts, sequential unique ids, required fields, U+FFFD, script
leakage (Arabic fields: Arabic only; Nynorsk fields: standard Nynorsk
letters incl. ae/oe/aa, no Arabic, no IPA/romanization), tanwin-on-alef
ordering, governed_case values, a banned-root filter with a literal-root
negative test plus innocent look-alikes at zero hits, and a Bokmaal
intruder-form check (intruders allowed only in wrong_nn, where they are
the taught error). QA proves form/filter/counts/ids, not full semantic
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
PREFIX = {"mistakes": "NN-MIS", "phrases": "NN-PHR", "prepositions": "NN-PREP"}
AR_FIELDS = ("ar_meaning", "example_ar", "note_ar")
NN_FIELDS = {"mistakes": ("correct_nn", "example_nn"),
             "phrases": ("phrase_nn", "example_nn"),
             "prepositions": ("preposition_nn", "example_nn")}
NYNORSK = set("abcdefghijklmnopqrstuvwxyzæøåéèêô"
              "ABCDEFGHIJKLMNOPQRSTUVWXYZÆØÅÉÈÊÔ")
CASES = {"preposition_simple", "preposition_compound"}
IPA_CHARS = set("əʃʒθðŋɲɟɡɾɹɻʁχɣβɸʔɑɒɔɛɜɞɥɦɨʉʊɯɵœɶʏʌʐʑʀʙʛʜʝʟʡʢʣʤʥʦʧʨʩʪʫʬʭʮʯ")
BANNED_ROOTS = [
    "خمر", "خنزير", "قمار", "موسيقى", "غناء", "تدخين", "مخدرات", "سحر",
    "تنجيم", "أبراج", "ربا", "حضرتك",
    "wine", "beer", "pork", "gambling", "music", "tobacco", "horoscope",
    "magic", "alcohol", "drugs", "luck", "astrology",
    "vin", "øl", "alkohol", "svinekjøt", "hasardspel", "musikk", "song",
    "tobakk", "røyk", "narkotika", "magi", "trolldom", "horoskop",
    "astrologi", "hell", "gud", "kyrkje", "moské", "bøn", "synd",
    "engel", "heilag", "rente",
]
INNOCENT = ["vinne", "heller", "øy", "ven", "twine", "قمر", "خميرة", "كبيرة"]
# Bokmaal forms that must not appear outside wrong_nn.
INTRUDERS = ["jeg", "ikke", "hva", "hvem", "hvor", "hvorfor", "hvordan",
             "meget", "nå", "være", "gjøre", "spise", "gutt", "skole",
             "morgen", "uke", "måned", "penger", "hjem", "vei", "veien",
             "vann", "melk", "kaffe", "selv", "sammen", "egentlig",
             "selvfølgelig", "da", "leser", "snakker", "lest", "husene",
             "unnskyld"]
INNOCENT_NN = ["eg", "ikkje", "kva", "kvar", "kvifor", "korleis", "vera",
               "gjera", "eta", "skule", "morgon", "veke", "pengar", "heim",
               "vatn", "mjølk", "kaffi", "sjølv", "saman", "mykje", "no",
               "då"]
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
    for section, expected in EXPECTED.items():
        folder = STAGING / section / "nn"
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
        examples = [r.get("example_nn") for r in records]
        if len(set(examples)) != len(examples):
            errors.append(f"{section}: duplicate example_nn")
        for r in records:
            rid = r.get("id", "?")
            for field in ("ar_meaning", "en_meaning", "example_nn",
                          "example_ar", "note_ar", "register"):
                if not str(r.get(field, "")).strip():
                    errors.append(f"{rid}: empty {field}")
            if r.get("lang") != "nn" or r.get("script") != "Latn":
                errors.append(f"{rid}: bad lang/script")
            if r.get("native_reviewed") is not False:
                errors.append(f"{rid}: native_reviewed not false")
            if r.get("proprietary_safe") is not True:
                errors.append(f"{rid}: proprietary_safe not true")
            if r.get("register") not in ("neutral", "formal", "informal"):
                errors.append(f"{rid}: bad register")
            if section == "mistakes" and r.get("wrong_nn") == r.get("correct_nn"):
                errors.append(f"{rid}: wrong == correct")
            if section == "prepositions":
                if r.get("governed_case") not in CASES:
                    errors.append(f"{rid}: bad governed_case")
                prep = str(r.get("preposition_nn", "")).casefold()
                if prep not in str(r.get("example_nn", "")).casefold():
                    errors.append(f"{rid}: preposition not in example")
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
            for field in NN_FIELDS[section]:
                text = str(r.get(field, ""))
                if re.search(r"[\u0600-\u06FF]", text):
                    errors.append(f"{rid}: {field} Arabic leakage")
                if any(c in IPA_CHARS for c in text):
                    errors.append(f"{rid}: {field} IPA character")
                bad = [c for c in text if c.isalpha() and c not in NYNORSK]
                if bad:
                    errors.append(f"{rid}: {field} non-Nynorsk letters {bad}")
                hits = intruder_hits(text)
                if hits:
                    errors.append(f"{rid}: {field} Bokmaal intruders {hits}")
            if section == "mistakes":
                wrong = str(r.get("wrong_nn", ""))
                if re.search(r"[\u0600-\u06FF\u0400-\u04FF]", wrong):
                    errors.append(f"{rid}: wrong_nn Arabic/Cyrillic leakage")
                bad = [c for c in wrong if c.isalpha() and c not in NYNORSK]
                if bad:
                    errors.append(f"{rid}: wrong_nn non-Nynorsk letters {bad}")
            if re.search(r"[\u0600-\u06FF\u0400-\u04FF]",
                         str(r.get("en_meaning", ""))):
                errors.append(f"{rid}: en_meaning Arabic/Cyrillic leakage")
            for value in r.values():
                if isinstance(value, str):
                    hits = banned_hits(value)
                    if hits:
                        errors.append(f"{rid}: banned roots {hits}")
        for name in ("build_nn.py", "qa_nn.py", "SCHEMA-v1.md",
                     "LANGUAGE-CARD-nn.md", "ERRORS.md", "REPORT.md"):
            p = folder / name
            if not p.exists() or p.stat().st_size == 0:
                errors.append(f"{section}: missing/empty {name}")
            elif "\ufffd" in p.read_text(encoding="utf-8"):
                errors.append(f"{section}: U+FFFD in {name}")
        report = (folder / "REPORT.md").read_text(encoding="utf-8") \
            if (folder / "REPORT.md").exists() else ""
        for name in (f"{section}.json", "build_nn.py", "qa_nn.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-nn.md", "ERRORS.md"):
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
    intr_ok = 0
    for form in INTRUDERS:
        if form in intruder_hits(f"TEST {form} TEST"):
            intr_ok += 1
        else:
            errors.append(f"intruder negative test missed: {form}")
    innocent_nn_hits = {w: intruder_hits(w) for w in INNOCENT_NN
                        if intruder_hits(w)}
    if innocent_nn_hits:
        errors.append(f"innocent Nynorsk forms hit: {innocent_nn_hits}")
    print(f"records={total} expected=150")
    print(f"negative_test_roots_caught={neg_ok}/{len(BANNED_ROOTS)}")
    print(f"innocent_lookalikes={len(INNOCENT)} hits={len(innocent_hits)}")
    print(f"intruder_negative_test_caught={intr_ok}/{len(INTRUDERS)}")
    print(f"innocent_nynorsk_forms={len(INNOCENT_NN)} "
          f"hits={len(innocent_nn_hits)}")
    if errors:
        print(f"QA FAIL errors={len(errors)}")
        for e in errors:
            print(" -", e)
        return 1
    print("QA PASS errors=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
