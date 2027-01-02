#!/usr/bin/env python3
"""QA for POS boundary scan ar/en, 174 concepts (muse-agent4).

Checks counts/IDs/classification distribution, concept uniqueness, flags,
U+FFFD, script leakage, tanwin-on-alif ordering, absence of any new verb
ID pattern in data and source parts, and the banned-root filter with a
literal-root negative test plus innocent-lookalike zero-hit test.

Filter semantics for this section: a forbidden-classification record must
name the banned concept in order to exclude it, so banned roots are
permitted ONLY inside forbidden records (concept/rationale/note). Any
banned root in a verb or not_verb record is an error, and every forbidden
record must actually match the filter or a documented filter category.
"""
import json
import re
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
EXPECTED_IDS = [f"POS-{n:03d}" for n in range(1, 175)]
CLASSES = {"verb": 78, "not_verb": 62, "forbidden": 34}

BANNED_EN = [
    "god", "church", "mosque", "prayer", "pray", "worship", "preach",
    "bless", "confess", "religion", "alcohol", "wine", "beer", "brew", "distill",
    "pork", "gambling", "gamble", "bet", "wager", "casino", "music",
    "song", "sing", "dance", "dating", "flirt", "kiss", "cigarette",
    "smoking", "smoke", "vape", "drugs", "magic", "spell", "horoscope",
    "astrology", "luck", "interest", "usury", "kill", "murder",
    "torture", "revenge",
]
BANNED_AR = [
    "خمر", "خنزير", "قمار", "موسيقى", "غناء", "يغني", "يرقص", "تدخين",
    "يدخن", "مخدرات", "سحر", "تعويذة", "أبراج", "تنجيم", "الحظ", "مسجد",
    "كنيسة", "صلاة", "ديني", "يصلي", "يعبد", "يعظ", "يبارك", "ربا", "بفائدة",
    "يقتل", "يعذب", "ثأر", "نابية", "يغازل", "يواعد", "حضرتك",
]
# Innocent tokens that merely contain a banned-looking substring.
INNOCENT_AR = {"كبيرة", "كهرباء", "لحظة", "محرج", "التسربات", "تسربات",
               "التسرب", "تسرب"}
INNOCENT_EN = [
    "The class drank water from a glass in the passage.",
    "A classic songbird sat near the classroom window.",
    "The skilled worker finished the task quickly.",
]
# Forbidden categories whose concept wording may not literally contain a
# banned root (documented filter categories, still excluded by rule).
FORBIDDEN_TYPES = {"religious", "alcohol_pork", "gambling", "music",
                   "dating", "interest", "smoking_drugs",
                   "magic_astrology_luck", "severe_violence", "profanity"}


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
    caught = total = 0
    for w in BANNED_EN:
        total += 1
        if banned_hits_en(f"sample {w} sample"):
            caught += 1
    for root in BANNED_AR:
        total += 1
        if banned_hits_ar(f"عينة {root} عينة"):
            caught += 1
    innocent = sum(len(banned_hits_en(s)) for s in INNOCENT_EN)
    innocent += len(banned_hits_ar("كبيرة كهرباء لحظة محرج"))
    return caught, total, innocent


def main():
    errors = []
    data = json.loads((HERE / "pos_boundary_scan_174.json").read_text(encoding="utf-8"))
    records = data["records"]

    if data.get("schema_status") != "proposed_v1_pending_aml_approval":
        errors.append("schema_status not declared as pending Amal approval")
    if data.get("overlap_with_original") != "UNKNOWN":
        errors.append("overlap_with_original not declared UNKNOWN")
    if data.get("new_verb_ids_created") != 0:
        errors.append("new_verb_ids_created must be 0")
    if len(records) != 174:
        errors.append(f"count {len(records)} != 174")
    if [r["id"] for r in records] != EXPECTED_IDS:
        errors.append("IDs mismatch with POS-001..POS-174 sequence")
    dist = Counter(r["classification"] for r in records)
    if dict(dist) != CLASSES:
        errors.append(f"classification distribution {dict(dist)} != {CLASSES}")

    concepts = [r["concept_en"].lower() for r in records]
    if len(set(concepts)) != len(concepts):
        dup = [x for x, c in Counter(concepts).items() if c > 1]
        errors.append(f"duplicate concepts: {dup}")

    # No new verb ID pattern anywhere in data or source parts.
    verb_id = re.compile(r"\bV\d{4}\b")
    if verb_id.search(json.dumps(data, ensure_ascii=False)):
        errors.append("verb ID pattern found in data")
    for part in sorted((HERE / "source_parts").glob("*.json")):
        if verb_id.search(part.read_text(encoding="utf-8")):
            errors.append(f"verb ID pattern found in {part.name}")

    for r in records:
        rid = r["id"]
        if r["proprietary_safe"] is not True or r["native_reviewed"] is not False:
            errors.append(f"{rid}: flags wrong")
        for field in ("concept_en", "concept_ar", "boundary_type",
                      "rationale_ar", "boundary_note_ar"):
            if not str(r.get(field, "")).strip():
                errors.append(f"{rid}: empty {field}")
        blob = json.dumps(r, ensure_ascii=False)
        if "\ufffd" in blob:
            errors.append(f"{rid}: U+FFFD present")
        # Script leakage: English concept Latin only; Arabic fields Arabic only
        # (boundary_type tag and classification are Latin metadata, exempt).
        if re.search(r"[\u0600-\u06FF]", r["concept_en"]):
            errors.append(f"{rid}: Arabic in concept_en")
        for field in ("concept_ar", "rationale_ar", "boundary_note_ar"):
            if re.search(r"[A-Za-z]", r[field]):
                errors.append(f"{rid}: Latin leakage in {field}")
            # Tanwin al-fath must sit on alif: flag ًا wrong order and bare اً ok.
            if "ًا" in r[field]:
                errors.append(f"{rid}: tanwin before alif in {field}")
        en_hits = banned_hits_en(r["concept_en"])
        ar_hits = (banned_hits_ar(r["concept_ar"]) + banned_hits_ar(r["rationale_ar"])
                   + banned_hits_ar(r["boundary_note_ar"]))
        if r["classification"] == "forbidden":
            if r["boundary_type"] not in FORBIDDEN_TYPES:
                errors.append(f"{rid}: forbidden with undocumented type {r['boundary_type']}")
            if not en_hits and not ar_hits:
                errors.append(f"{rid}: forbidden concept matches no filter root")
        else:
            if en_hits:
                errors.append(f"{rid}: banned EN root in non-forbidden record {en_hits}")
            if ar_hits:
                errors.append(f"{rid}: banned AR root in non-forbidden record {ar_hits}")

    caught, total, innocent = negative_test()
    print(f"concepts={len(records)} classes={dict(dist)}")
    print(f"negative_test_roots_caught={caught}/{total} innocent_hits={innocent}")
    if caught != total:
        errors.append(f"negative test {caught}/{total}")
    if innocent != 0:
        errors.append(f"innocent lookalike hits {innocent}")
    if errors:
        print("QA FAILED:")
        for e in errors:
            print(" -", e)
        raise SystemExit(1)
    print("QA PASSED: 0 errors")


if __name__ == "__main__":
    main()
