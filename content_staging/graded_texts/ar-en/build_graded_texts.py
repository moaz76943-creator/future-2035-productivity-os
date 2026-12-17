#!/usr/bin/env python3
"""Builder for graded_texts ar/en batch GT002 + GT021-GT050 (muse-agent4).

Reads source_parts/*.json, enriches each record with schema fields and
measured counts, and writes graded_texts_GT002_GT021-GT050.json
deterministically (sorted keys, stable order).
"""
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
EXPECTED_IDS = ["GT002"] + [f"GT{n:03d}" for n in range(21, 51)]
WORD_RANGES = {"A1": (50, 75), "A2": (60, 90), "B1": (80, 100), "B2": (90, 120)}


def word_count(text):
    return len(re.findall(r"[A-Za-z']+", text))


def main():
    records = []
    for part in sorted((HERE / "source_parts").glob("*.json")):
        records.extend(json.loads(part.read_text(encoding="utf-8")))
    records.sort(key=lambda r: EXPECTED_IDS.index(r["id"]))
    ids = [r["id"] for r in records]
    assert ids == EXPECTED_IDS, f"ID mismatch: {ids}"

    out_records = []
    for r in records:
        wc = word_count(r["text_en"])
        lo, hi = WORD_RANGES[r["level"]]
        assert lo <= wc <= hi, f"{r['id']} word count {wc} outside {lo}-{hi}"
        out_records.append({
            "id": r["id"],
            "section": "graded_texts",
            "lang_pair": "ar-en",
            "level": r["level"],
            "register": "neutral",
            "title_en": r["title_en"],
            "title_ar": r["title_ar"],
            "text_en": r["text_en"],
            "text_ar": r["text_ar"],
            "word_count_en": wc,
            "vocabulary": [
                {"en": en, "ar": ar} for en, ar in r["vocabulary"]
            ],
            "questions": [
                {"question_en": q[0], "question_ar": q[1],
                 "answer_en": q[2], "answer_ar": q[3]}
                for q in r["questions"]
            ],
            "tags": r["tags"],
            "proprietary_safe": True,
            "native_reviewed": False,
        })

    payload = {
        "schema_version": "graded_texts_v1_proposed",
        "schema_status": "proposed_v1_pending_aml_approval",
        "section": "graded_texts",
        "lang_pair": "ar-en",
        "agent": "muse-agent4",
        "range": "GT002,GT021-GT050",
        "overlap_with_original": "UNKNOWN",
        "overlap_note": (
            "Original graded_texts (GT001, GT003-GT020) are not present in "
            "claude-dev; topic/level overlap with the original batch cannot "
            "be verified and is declared UNKNOWN pending Amal's review."
        ),
        "word_ranges_en": {k: list(v) for k, v in WORD_RANGES.items()},
        "proprietary_safe": True,
        "native_reviewed": False,
        "count": len(out_records),
        "records": out_records,
    }
    target = HERE / "graded_texts_GT002_GT021-GT050.json"
    target.write_text(
        json.dumps(payload, ensure_ascii=False, indent=2, sort_keys=True) + "\n",
        encoding="utf-8",
    )
    print(f"BUILT {target.name}: {len(out_records)} texts")


if __name__ == "__main__":
    main()
