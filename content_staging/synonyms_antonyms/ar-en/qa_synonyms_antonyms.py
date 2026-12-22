#!/usr/bin/env python3
"""QA for synonyms_antonyms ar/en expansion SA0301-SA0600 (muse-agent4).

Checks counts/IDs, type distribution, pair uniqueness (including reversed
duplicates), base-word uniqueness, POS/level values, flags, U+FFFD, script
leakage between Arabic/English fields, tanwin-on-alif ordering, banned-root
filter (with literal-root negative test and innocent-lookalike zero-hit
test), and that each example uses both words of the pair (stem match).
"""
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
EXPECTED_IDS = [f"SA{n:04d}" for n in range(301, 601)]
TYPES = {"synonym", "antonym"}
POS = {"verb", "noun", "adjective", "adverb"}
LEVELS = {"A2", "B1", "B2"}

BANNED_EN = [
    "god", "church", "mosque", "prayer", "religion", "alcohol", "wine",
    "beer", "pork", "gambling", "casino", "music", "song", "dating",
    "cigarette", "smoking", "magic", "horoscope", "astrology", "luck",
    "lucky", "interest loan", "usury",
]
BANNED_AR = [
    "خمر", "خنزير", "قمار", "موسيقى", "غناء", "تدخين", "سحر", "أبراج",
    "تنجيم", "مسجد", "كنيسة", "صلاة", "ربا", "حضرتك",
]
# Innocent tokens that merely contain a banned-looking substring.
INNOCENT_AR = {"كبيرة", "كهرباء", "لحظة", "محرج",
               "التسربات", "تسربات", "التسرب", "تسرب"}
INNOCENT_EN = [
    "The class drank water from a glass in the passage.",
    "A classic songbird sat near the classroom window.",
]


def banned_hits_en(text):
    low = text.lower()
    return [w for w in BANNED_EN if re.search(r"\b" + re.escape(w) + r"\b", low)]


def banned_hits_ar(text):
    hits = []
    for token in re.findall(r"[\u0600-\u06FF]+", text):
        if token in INNOCENT_AR:
            continue
        for root in BANNED_AR:
            if root in token:
                hits.append((root, token))
    return hits


def negative_test():
    """Literal banned roots must be caught; innocent lookalikes must not."""
    caught = 0
    total = 0
    for w in BANNED_EN:
        total += 1
        if banned_hits_en(f"sample {w} sample"):
            caught += 1
    for root in BANNED_AR:
        total += 1
        if banned_hits_ar(f"عينة {root} عينة"):
            caught += 1
    innocent_hits = sum(len(banned_hits_en(s)) for s in INNOCENT_EN)
    innocent_hits += len(banned_hits_ar("كبيرة كهرباء لحظة محرج"))
    return caught, total, innocent_hits


def stem(word):
    """Short stem so inflections in examples still match (carry -> carried)."""
    w = word.lower()
    if w.endswith("e") and len(w) > 4:
        w = w[:-1]
    return w[: max(4, len(w) - 2)] if len(w) > 5 else w


# Irregular inflections a stem match cannot catch (flee -> fled).
IRREGULAR = {"flee": "fled", "build": "built", "choose": "chose",
             "break": "broke", "catch": "caught", "teach": "taught",
             "buy": "bought", "bring": "brought", "think": "thought",
             "grow": "grew", "throw": "threw", "wear": "wore",
             "write": "wrote", "drive": "drove", "speak": "spoke",
             "forget": "forgot", "begin": "began", "swim": "swam",
             "rise": "rose", "fall": "fell", "feel": "felt",
             "keep": "kept", "leave": "left", "lose": "lost",
             "meet": "met", "pay": "paid", "say": "said",
             "sell": "sold", "send": "sent", "spend": "spent",
             "stand": "stood", "understand": "understood", "win": "won"}


def main():
    errors = []
    data = json.loads(
        (HERE / "synonyms_antonyms_SA0301-SA0600.json").read_text(encoding="utf-8"))
    records = data["records"]

    if data.get("schema_status") != "proposed_v1_pending_aml_approval":
        errors.append("schema_status not declared as pending Amal approval")
    if data.get("overlap_with_original") != "UNKNOWN":
        errors.append("overlap_with_original not declared UNKNOWN")
    if len(records) != 300:
        errors.append(f"count {len(records)} != 300")
    ids = [r["id"] for r in records]
    if ids != EXPECTED_IDS:
        errors.append("IDs mismatch with SA0301-SA0600 sequence")

    # Pair uniqueness, order-insensitive (no reversed duplicates), and the
    # same unordered pair may not appear once as synonym and once as antonym.
    pair_keys = [tuple(sorted((r["word_en"].lower(), r["pair_en"].lower())))
                 for r in records]
    if len(set(pair_keys)) != len(pair_keys):
        dup = [x for x, c in Counter(pair_keys).items() if c > 1]
        errors.append(f"duplicate/reversed pairs: {dup}")
    base_words = [r["word_en"].lower() for r in records]
    if len(set(base_words)) != len(base_words):
        dup = [x for x, c in Counter(base_words).items() if c > 1]
        errors.append(f"duplicate base words: {dup}")

    types = Counter(r["type"] for r in records)
    levels = Counter(r["level"] for r in records)
    pos_counter = Counter(r["pos"] for r in records)
    if types.get("synonym", 0) != 150 or types.get("antonym", 0) != 150:
        errors.append(f"type distribution {dict(types)} != 150/150")

    for r in records:
        rid = r["id"]
        if r["type"] not in TYPES:
            errors.append(f"{rid}: bad type {r['type']}")
        if r["pos"] not in POS:
            errors.append(f"{rid}: bad pos {r['pos']}")
        if r["level"] not in LEVELS:
            errors.append(f"{rid}: bad level {r['level']}")
        if r["proprietary_safe"] is not True or r["native_reviewed"] is not False:
            errors.append(f"{rid}: flags wrong")
        if r["word_en"].lower() == r["pair_en"].lower():
            errors.append(f"{rid}: word equals pair")
        for field in ("word_en", "pair_en"):
            if not re.fullmatch(r"[A-Za-z][A-Za-z\-]*", r[field]):
                errors.append(f"{rid}: {field} not a single English word: {r[field]}")
        for field in ("word_ar", "pair_ar", "nuance_ar", "example_ar"):
            if not r[field].strip():
                errors.append(f"{rid}: empty {field}")
        if not r["tags"] or len(r["tags"]) > 3:
            errors.append(f"{rid}: tags count {len(r['tags'])} outside 1-3")
        for t in r["tags"]:
            if not re.fullmatch(r"[a-z][a-z_]*", t):
                errors.append(f"{rid}: bad tag {t}")

        blob = json.dumps(r, ensure_ascii=False)
        if "\ufffd" in blob:
            errors.append(f"{rid}: U+FFFD present")
        if "حضرتك" in blob:
            errors.append(f"{rid}: banned حضرتك present")
        if "\u064b\u0627" in blob:  # tanwin before alif (wrong order)
            errors.append(f"{rid}: tanwin not on alif")
        ar_fields = [r["word_ar"], r["pair_ar"], r["nuance_ar"], r["example_ar"]]
        en_fields = [r["word_en"], r["pair_en"], r["example_en"]]
        for f in ar_fields:
            if re.search(r"[A-Za-z]", f):
                errors.append(f"{rid}: Latin leakage in Arabic field: {f[:40]}")
        for f in en_fields:
            if re.search(r"[\u0600-\u06FF]", f):
                errors.append(f"{rid}: Arabic leakage in English field: {f[:40]}")
        for f in en_fields:
            hits = banned_hits_en(f)
            if hits:
                errors.append(f"{rid}: banned EN roots {hits}")
        for f in ar_fields:
            hits = banned_hits_ar(f)
            if hits:
                errors.append(f"{rid}: banned AR roots {hits}")
        # Example must use both words of the pair (stem match).
        example_low = r["example_en"].lower()
        for field in ("word_en", "pair_en"):
            w = r[field].lower()
            if stem(w) not in example_low and IRREGULAR.get(w, "\0") not in example_low:
                errors.append(f"{rid}: example does not use {field} {r[field]}")

    caught, total, innocent_hits = negative_test()
    print(f"pairs={len(records)} types={dict(sorted(types.items()))} "
          f"levels={dict(sorted(levels.items()))} "
          f"pos={dict(sorted(pos_counter.items()))}")
    print(f"negative_test_roots_caught={caught}/{total} innocent_hits={innocent_hits}")
    if caught != total:
        errors.append(f"negative test caught {caught}/{total}")
    if innocent_hits != 0:
        errors.append(f"innocent lookalikes produced {innocent_hits} hits")

    if errors:
        print(f"QA FAILED: {len(errors)} errors")
        for e in errors[:60]:
            print(" -", e)
        return 1
    print("QA PASSED: 0 errors")
    return 0


if __name__ == "__main__":
    sys.exit(main())
