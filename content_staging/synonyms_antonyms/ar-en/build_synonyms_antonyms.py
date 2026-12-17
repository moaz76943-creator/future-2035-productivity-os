#!/usr/bin/env python3
"""Builder for synonyms_antonyms ar/en expansion SA0301-SA0600 (muse-agent4).

Reads the four authored source parts, stamps section/flags/schema metadata,
and writes the delivery JSON deterministically (same bytes on every rebuild).
"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
PARTS = [
    "part1_SA0301-SA0375.json",
    "part2_SA0376-SA0450.json",
    "part3_SA0451-SA0525.json",
    "part4_SA0526-SA0600.json",
]
OUT = HERE / "synonyms_antonyms_SA0301-SA0600.json"


def main():
    records = []
    for name in PARTS:
        part = json.loads((HERE / "source_parts" / name).read_text(encoding="utf-8"))
        for r in part:
            records.append({
                "id": r["id"],
                "section": "synonyms_antonyms",
                "lang_pair": "ar-en",
                "type": r["type"],
                "word_en": r["word_en"],
                "word_ar": r["word_ar"],
                "pair_en": r["pair_en"],
                "pair_ar": r["pair_ar"],
                "pos": r["pos"],
                "nuance_ar": r["nuance_ar"],
                "example_en": r["example_en"],
                "example_ar": r["example_ar"],
                "level": r["level"],
                "register": "neutral",
                "tags": r["tags"],
                "vocabulary_links": [],
                "proprietary_safe": True,
                "native_reviewed": False,
            })
    records.sort(key=lambda r: r["id"])
    payload = {
        "schema_version": "synonyms_antonyms_v1",
        "schema_status": "proposed_v1_pending_aml_approval",
        "section": "synonyms_antonyms",
        "lang_pair": "ar-en",
        "agent": "muse-agent4",
        "range": "SA0301-SA0600",
        "overlap_with_original": "UNKNOWN",
        "overlap_note": (
            "The original 300-pair core (SA0001-SA0300) is not present in "
            "claude-dev, so pair overlap with the core is UNKNOWN until Amal "
            "compares. Pairs here are editorially chosen mid-level vocabulary, "
            "avoiding the most elementary pairs likely to sit in the core."
        ),
        "proprietary_safe": True,
        "native_reviewed": False,
        "count": len(records),
        "records": records,
    }
    OUT.write_text(
        json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"BUILT {OUT.name}: {len(records)} pairs")


if __name__ == "__main__":
    main()
