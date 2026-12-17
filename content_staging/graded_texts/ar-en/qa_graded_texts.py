#!/usr/bin/env python3
"""QA for graded_texts ar/en batch GT002 + GT021-GT050 (muse-agent4).

Checks counts/IDs, level distribution, English word-count ranges per level,
vocabulary/question structure with documented answers, flags, U+FFFD,
script leakage between Arabic/English fields, tanwin-on-alif ordering,
banned-root filter (with literal-root negative test and innocent-lookalike
zero-hit test).
"""
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
EXPECTED_IDS = ["GT002"] + [f"GT{n:03d}" for n in range(21, 51)]
EXPECTED_LEVELS = {"A1": 8, "A2": 9, "B1": 8, "B2": 6}
WORD_RANGES = {"A1": (50, 75), "A2": (60, 90), "B1": (80, 100), "B2": (90, 120)}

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


def main():
    errors = []
    data = json.loads(
        (HERE / "graded_texts_GT002_GT021-GT050.json").read_text(encoding="utf-8"))
    records = data["records"]

    if data.get("schema_status") != "proposed_v1_pending_aml_approval":
        errors.append("schema_status not declared as pending Amal approval")
    if data.get("overlap_with_original") != "UNKNOWN":
        errors.append("overlap_with_original not declared UNKNOWN")
    if len(records) != 31:
        errors.append(f"count {len(records)} != 31")
    ids = [r["id"] for r in records]
    if ids != EXPECTED_IDS:
        errors.append(f"IDs mismatch: {ids}")
    if len(set(ids)) != len(ids):
        errors.append("duplicate IDs")
    levels = Counter(r["level"] for r in records)
    if dict(levels) != EXPECTED_LEVELS:
        errors.append(f"level distribution {dict(levels)} != {EXPECTED_LEVELS}")

    total_questions = 0
    total_vocab = 0
    for r in records:
        rid = r["id"]
        wc = len(re.findall(r"[A-Za-z']+", r["text_en"]))
        lo, hi = WORD_RANGES[r["level"]]
        if not lo <= wc <= hi:
            errors.append(f"{rid}: word count {wc} outside {lo}-{hi}")
        if r["word_count_en"] != wc:
            errors.append(f"{rid}: stored word_count_en {r['word_count_en']} != {wc}")
        if r["proprietary_safe"] is not True or r["native_reviewed"] is not False:
            errors.append(f"{rid}: flags wrong")
        if len(r["vocabulary"]) != 6:
            errors.append(f"{rid}: vocabulary {len(r['vocabulary'])} != 6")
        if len(r["questions"]) != 4:
            errors.append(f"{rid}: questions {len(r['questions'])} != 4")
        total_vocab += len(r["vocabulary"])
        total_questions += len(r["questions"])
        for v in r["vocabulary"]:
            if not v["en"].strip() or not v["ar"].strip():
                errors.append(f"{rid}: empty vocabulary entry")
        for q in r["questions"]:
            for key in ("question_en", "question_ar", "answer_en", "answer_ar"):
                if not q[key].strip():
                    errors.append(f"{rid}: empty {key}")
            if not q["question_en"].strip().endswith("?"):
                errors.append(f"{rid}: English question lacks '?'")
            if not q["question_ar"].strip().endswith("؟"):
                errors.append(f"{rid}: Arabic question lacks '؟'")
        if not r["tags"]:
            errors.append(f"{rid}: no tags")

        blob = json.dumps(r, ensure_ascii=False)
        if "\ufffd" in blob:
            errors.append(f"{rid}: U+FFFD present")
        if "حضرتك" in blob:
            errors.append(f"{rid}: banned حضرتك present")
        if "\u064b\u0627" in blob:  # tanwin before alif (wrong order)
            errors.append(f"{rid}: tanwin not on alif")
        # Script leakage: Arabic fields must have no Latin, English no Arabic.
        ar_fields = [r["title_ar"], r["text_ar"]] + \
            [v["ar"] for v in r["vocabulary"]] + \
            [q["question_ar"] for q in r["questions"]] + \
            [q["answer_ar"] for q in r["questions"]]
        en_fields = [r["title_en"], r["text_en"]] + \
            [v["en"] for v in r["vocabulary"]] + \
            [q["question_en"] for q in r["questions"]] + \
            [q["answer_en"] for q in r["questions"]]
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

    caught, total, innocent_hits = negative_test()
    print(f"texts={len(records)} levels={dict(sorted(levels.items()))} "
          f"questions={total_questions} vocabulary={total_vocab}")
    print(f"negative_test_roots_caught={caught}/{total} "
          f"innocent_hits={innocent_hits}")
    if caught != total:
        errors.append(f"negative test caught {caught}/{total}")
    if innocent_hits != 0:
        errors.append(f"innocent lookalikes hit {innocent_hits} times")

    if errors:
        print(f"QA FAILED: {len(errors)} errors")
        for e in errors:
            print(" -", e)
        return 1
    print("QA PASSED: 0 errors")
    return 0


if __name__ == "__main__":
    sys.exit(main())
