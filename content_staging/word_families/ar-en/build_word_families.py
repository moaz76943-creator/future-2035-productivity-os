#!/usr/bin/env python3
"""Builder for word_families ar/en expansion WF0201-WF0400 (muse-agent4).

Reads the four authored source parts, expands compact member triples into
objects, stamps section/flags/schema metadata, and writes the delivery JSON
deterministically (same bytes on every rebuild).
"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
PARTS = [
    "part1_WF0201-WF0250.json",
    "part2_WF0251-WF0300.json",
    "part3_WF0301-WF0350.json",
    "part4_WF0351-WF0400.json",
]
OUT = HERE / "word_families_WF0201-WF0400.json"


def main():
    records = []
    for name in PARTS:
        part = json.loads((HERE / "source_parts" / name).read_text(encoding="utf-8"))
        for r in part:
            records.append({
                "id": r["id"],
                "section": "word_families",
                "lang_pair": "ar-en",
                "root_en": r["root_en"],
                "root_ar": r["root_ar"],
                "level": r["level"],
                "register": "neutral",
                "members": [
                    {"en": en, "pos": pos, "ar": ar}
                    for en, pos, ar in r["members"]
                ],
                "example_en": r["example_en"],
                "example_ar": r["example_ar"],
                "tags": r["tags"],
                "vocabulary_links": [],
                "proprietary_safe": True,
                "native_reviewed": False,
            })
    records.sort(key=lambda r: r["id"])
    payload = {
        "schema_version": "word_families_v1",
        "schema_status": "proposed_v1_pending_aml_approval",
        "section": "word_families",
        "lang_pair": "ar-en",
        "agent": "muse-agent4",
        "range": "WF0201-WF0400",
        "overlap_with_original": "UNKNOWN",
        "overlap_note": (
            "The original 200-family core (WF0001-WF0200) is not present in "
            "claude-dev, so root overlap with the core is UNKNOWN until Amal "
            "compares. Roots here are editorially chosen derivational families."
        ),
        "proprietary_safe": True,
        "native_reviewed": False,
        "count": len(records),
        "records": records,
    }
    OUT.write_text(
        json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"BUILT {OUT.name}: {len(records)} families")


if __name__ == "__main__":
    main()
