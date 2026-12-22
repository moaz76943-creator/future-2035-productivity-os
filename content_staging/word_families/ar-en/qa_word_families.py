#!/usr/bin/env python3
"""QA for word_families ar/en expansion WF0201-WF0400 (muse-agent4).

Checks counts/IDs, root uniqueness, member count/POS/root-first rule,
level values, flags, U+FFFD, script leakage between Arabic/English fields,
tanwin-on-alif ordering, banned-root filter (with literal-root negative
test and innocent-lookalike zero-hit test), and that each example uses the
root or a member stem.
"""
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
EXPECTED_IDS = [f"WF{n:04d}" for n in range(201, 401)]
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


def main():
    errors = []
    data = json.loads(
        (HERE / "word_families_WF0201-WF0400.json").read_text(encoding="utf-8"))
    records = data["records"]

    if data.get("schema_status") != "proposed_v1_pending_aml_approval":
        errors.append("schema_status not declared as pending Amal approval")
    if data.get("overlap_with_original") != "UNKNOWN":
        errors.append("overlap_with_original not declared UNKNOWN")
    if len(records) != 200:
        errors.append(f"count {len(records)} != 200")
    ids = [r["id"] for r in records]
    if ids != EXPECTED_IDS:
        errors.append("IDs mismatch with WF0201-WF0400 sequence")
    roots = [r["root_en"].lower() for r in records]
    if len(set(roots)) != len(roots):
        dup = [x for x, c in Counter(roots).items() if c > 1]
        errors.append(f"duplicate roots: {dup}")

    levels = Counter(r["level"] for r in records)
    total_members = 0
    pos_counter = Counter()
    for r in records:
        rid = r["id"]
        if r["level"] not in LEVELS:
            errors.append(f"{rid}: bad level {r['level']}")
        if r["proprietary_safe"] is not True or r["native_reviewed"] is not False:
            errors.append(f"{rid}: flags wrong")
        members = r["members"]
        if not 3 <= len(members) <= 5:
            errors.append(f"{rid}: members {len(members)} outside 3-5")
        total_members += len(members)
        if members and members[0]["en"].lower() != r["root_en"].lower():
            errors.append(f"{rid}: first member is not the root")
        # Same form with a different POS (conversion, e.g. challenge
        # verb/noun) is legitimate; duplicate (form, pos) pairs are not.
        member_pairs = [(m["en"].lower(), m["pos"]) for m in members]
        if len(set(member_pairs)) != len(member_pairs):
            errors.append(f"{rid}: duplicate member (form, pos) pairs")
        for m in members:
            pos_counter[m["pos"]] += 1
            if m["pos"] not in POS:
                errors.append(f"{rid}: bad pos {m['pos']}")
            if not re.fullmatch(r"[A-Za-z][A-Za-z\- ]*", m["en"]):
                errors.append(f"{rid}: member form not plain English: {m['en']}")
            if not m["ar"].strip():
                errors.append(f"{rid}: empty Arabic equivalent for {m['en']}")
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
        ar_fields = [r["root_ar"], r["example_ar"]] + [m["ar"] for m in members]
        en_fields = [r["root_en"], r["example_en"]] + [m["en"] for m in members]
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
        # Example must use the root or a member (stem-prefix match).
        example_low = r["example_en"].lower()
        # 4-char stem so irregular inflections in examples still match
        # (forgive -> forgave).
        stems = {m["en"].lower()[:4] for m in members}
        stems.add(r["root_en"].lower()[:4])
        if not any(s in example_low for s in stems):
            errors.append(f"{rid}: example uses neither root nor member")

    caught, total, innocent_hits = negative_test()
    print(f"families={len(records)} members={total_members} "
          f"levels={dict(sorted(levels.items()))} pos={dict(sorted(pos_counter.items()))}")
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
