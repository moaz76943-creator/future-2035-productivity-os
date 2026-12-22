#!/usr/bin/env python3
"""Automated QA for ceb mistakes/phrases/prepositions (schema v1).

Checks counts, sequential unique ids, required fields, U+FFFD, script
leakage (Arabic fields: Arabic only; Cebuano fields: standard Cebuano
Latin letters only, no Arabic, no IPA), tanwin-on-alef ordering,
construction-type values and shapes for prepositions (simple = one
word, compound = contains a space; Cebuano governs no nominal case),
that each preposition form actually occurs in its example, Tagalog
intruder forms confined to wrong_ceb (negative test per intruder,
zero hits on innocent Cebuano/shared forms), and a banned-root
filter with a literal-root negative test plus innocent look-alike
words that must produce zero hits. QA proves form/filter/counts/ids,
not full semantic correctness (native_reviewed=false).
"""
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
EXPECTED = {"mistakes": 50, "phrases": 60, "prepositions": 40}
PREFIX = {"mistakes": "CEB-MIS", "phrases": "CEB-PHR",
          "prepositions": "CEB-PREP"}
AR_FIELDS = ("ar_meaning", "example_ar", "note_ar")
CEB_FIELDS = {"mistakes": ("correct_ceb", "example_ceb"),
              "phrases": ("phrase_ceb", "example_ceb"),
              "prepositions": ("preposition_ceb", "example_ceb")}
CEBUANO = set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZñÑ")
CONSTRUCTIONS = {"preposition_simple", "preposition_compound"}
IPA_CHARS = set("əʃʒθðŋɲɟɡɾɹɻʁχɣβɸʔɑɒɔɛɜɞɥɦɨʉʊɯɵœɶʏʌʐʑʀʙʛʜʝʟʡʢʣʤʥʦʧʨʩʪʫʬʭʮʯ")
BANNED_ROOTS = [
    "خمر", "خنزير", "قمار", "موسيقى", "غناء", "تدخين", "مخدرات", "سحر",
    "تنجيم", "أبراج", "ربا", "حضرتك",
    "wine", "beer", "pork", "gambling", "music", "tobacco", "horoscope",
    "magic", "alcohol", "drugs", "luck", "astrology",
    "ginoo", "diyos", "simbahan", "ampo", "anghel", "demonyo",
    "impiyerno", "balaan", "pari", "bibliya", "langit", "sala",
    "bino", "serbesa", "tuba", "hubog", "baboy", "lechon", "sugal",
    "lotto", "musika", "kanta", "awit", "sayaw", "gitara", "uyab",
    "gugma", "halok", "interes", "sigarilyo", "tabako", "droga",
    "shabu", "swerte", "malas", "madyik", "patay", "gubat", "pusil",
    "yawa", "pisti",
]
INNOCENT = ["kantidad", "tubag", "paris", "salapi", "salamat",
            "interesante", "twine", "قمر", "خميرة", "كبيرة"]
INTRUDERS = [
    "bahay", "pagkain", "kanin", "gulay", "palengke", "paaralan",
    "kaibigan", "kapatid", "upuan", "damit", "saan", "bakit",
    "kailan", "paano", "magkano", "hindi", "ngayon", "bukas",
    "kahapon", "mesa", "aklat", "sasakyan", "pera", "guro", "babae",
    "po", "opo", "ng",
]
INNOCENT_FORMS = ["lamesa", "kumusta", "tubig", "trabaho", "tindahan",
                  "balay", "pagkaon", "kan-on", "utanon", "merkado",
                  "eskwelahan", "higala", "igsoon", "lingkuranan",
                  "sinina"]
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
    all_examples = []
    for section, expected in EXPECTED.items():
        folder = STAGING / section / "ceb"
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
        examples = [r.get("example_ceb") for r in records]
        all_examples += examples
        if len(set(examples)) != len(examples):
            errors.append(f"{section}: duplicate example_ceb")
        for r in records:
            rid = r.get("id", "?")
            for field in ("ar_meaning", "en_meaning", "example_ceb",
                          "example_ar", "note_ar", "register"):
                if not str(r.get(field, "")).strip():
                    errors.append(f"{rid}: empty {field}")
            if r.get("lang") != "ceb" or r.get("script") != "Latn":
                errors.append(f"{rid}: bad lang/script")
            if r.get("native_reviewed") is not False:
                errors.append(f"{rid}: native_reviewed not false")
            if r.get("proprietary_safe") is not True:
                errors.append(f"{rid}: proprietary_safe not true")
            if r.get("register") not in ("neutral", "formal", "informal"):
                errors.append(f"{rid}: bad register")
            if section == "mistakes" and \
                    r.get("wrong_ceb") == r.get("correct_ceb"):
                errors.append(f"{rid}: wrong == correct")
            if section == "prepositions":
                form = str(r.get("preposition_ceb", ""))
                constr = r.get("governed_case")
                if constr not in CONSTRUCTIONS:
                    errors.append(f"{rid}: bad governed_case")
                elif constr == "preposition_simple" and " " in form:
                    errors.append(f"{rid}: simple form has space")
                elif constr == "preposition_compound" and \
                        " " not in form and "-" not in form:
                    errors.append(f"{rid}: compound form has no space/hyphen")
                if not re.search(r"(?<!\w)" + re.escape(form) + r"(?!\w)",
                                 str(r.get("example_ceb", "")).casefold()):
                    errors.append(f"{rid}: form absent from example")
            for field in AR_FIELDS:
                text = str(r.get(field, ""))
                if not re.search(r"[؀-ۿ]", text):
                    errors.append(f"{rid}: {field} has no Arabic")
                if re.search(r"[A-Za-zÀ-ÖØ-öø-ÿЀ-ӿ]", text):
                    errors.append(f"{rid}: {field} Latin/Cyrillic leakage")
                if "ًا" in text:
                    errors.append(f"{rid}: {field} tanwin before alef")
                for m in re.finditer("ً", text):
                    if m.start() == 0 or text[m.start() - 1] not in "اةء":
                        errors.append(f"{rid}: {field} tanwin not on alef/ta")
                for word in TANWIN_MISSING:
                    if re.search(r"(?<!\w)" + word + r"(?!ً)(?!\w)", text):
                        errors.append(f"{rid}: {field} missing tanwin: {word}")
            for field in CEB_FIELDS[section]:
                text = str(r.get(field, ""))
                if re.search(r"[؀-ۿ]", text):
                    errors.append(f"{rid}: {field} Arabic leakage")
                if any(c in IPA_CHARS for c in text):
                    errors.append(f"{rid}: {field} IPA character")
                bad = [c for c in text if c.isalpha() and c not in CEBUANO]
                if bad:
                    errors.append(f"{rid}: {field} non-Cebuano letters {bad}")
                hits = intruder_hits(text)
                if hits:
                    errors.append(f"{rid}: {field} Tagalog intruders {hits}")
            if section == "mistakes":
                wrong = str(r.get("wrong_ceb", ""))
                if re.search(r"[؀-ۿЀ-ӿ]", wrong):
                    errors.append(f"{rid}: wrong_ceb Arabic/Cyrillic leakage")
                bad = [c for c in wrong if c.isalpha() and c not in CEBUANO]
                if bad:
                    errors.append(f"{rid}: wrong_ceb non-Cebuano letters {bad}")
            if re.search(r"[؀-ۿЀ-ӿ]", str(r.get("en_meaning", ""))):
                errors.append(f"{rid}: en_meaning Arabic/Cyrillic leakage")
            for value in r.values():
                if isinstance(value, str):
                    hits = banned_hits(value)
                    if hits:
                        errors.append(f"{rid}: banned roots {hits}")
        for name in ("build_ceb.py", "qa_ceb.py", "SCHEMA-v1.md",
                     "LANGUAGE-CARD-ceb.md", "ERRORS.md", "REPORT.md"):
            p = folder / name
            if not p.exists() or p.stat().st_size == 0:
                errors.append(f"{section}: missing/empty {name}")
            elif "\ufffd" in p.read_text(encoding="utf-8"):
                errors.append(f"{section}: U+FFFD in {name}")
        report = (folder / "REPORT.md").read_text(encoding="utf-8") \
            if (folder / "REPORT.md").exists() else ""
        for name in (f"{section}.json", "build_ceb.py", "qa_ceb.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-ceb.md", "ERRORS.md"):
            p = folder / name
            if p.exists():
                digest = hashlib.sha256(p.read_bytes()).hexdigest()
                if digest not in report:
                    errors.append(f"{section}: REPORT hash mismatch {name}")
    if len(set(all_examples)) != len(all_examples):
        errors.append("duplicate example_ceb across sections")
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
    form_hits = {w: intruder_hits(w) for w in INNOCENT_FORMS
                 if intruder_hits(w)}
    if form_hits:
        errors.append(f"innocent Cebuano forms hit: {form_hits}")
    print(f"records={total} expected=150")
    print(f"negative_test_roots_caught={neg_ok}/{len(BANNED_ROOTS)}")
    print(f"innocent_lookalikes={len(INNOCENT)} hits={len(innocent_hits)}")
    print(f"intruder_negative_caught={intr_ok}/{len(INTRUDERS)}")
    print(f"innocent_cebuano_forms={len(INNOCENT_FORMS)} "
          f"hits={len(form_hits)}")
    if errors:
        print(f"QA FAIL errors={len(errors)}")
        for e in errors:
            print(" -", e)
        return 1
    print("QA PASS errors=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
