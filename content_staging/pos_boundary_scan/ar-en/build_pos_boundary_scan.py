#!/usr/bin/env python3
"""Deterministic builder: source_parts/part1..4.json -> pos_boundary_scan_174.json.

POS boundary scan (muse-agent4 task 7): 174 boundary concepts classified
verb / not_verb / forbidden. No new verb IDs are created; classification
only, pending Amal's decision. Schema v1 proposed, pending Amal approval;
the original 174-concept list is not visible in claude-dev, so overlap
with it is UNKNOWN.
"""
import json
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent


def main():
    raw = []
    for n in range(1, 5):
        raw += json.loads((HERE / "source_parts" / f"part{n}.json").read_text(encoding="utf-8"))
    records = []
    for i, r in enumerate(raw, 1):
        records.append({
            "id": f"POS-{i:03d}",
            "concept_en": r["concept_en"],
            "concept_ar": r["concept_ar"],
            "classification": r["classification"],
            "boundary_type": r["boundary_type"],
            "rationale_ar": r["rationale_ar"],
            "boundary_note_ar": r["boundary_note_ar"],
            "proprietary_safe": True,
            "native_reviewed": False,
        })
    data = {
        "section": "pos_boundary_scan",
        "language_pair": "ar-en",
        "schema_status": "proposed_v1_pending_aml_approval",
        "overlap_with_original": "UNKNOWN",
        "concept_list_origin": "editorial_boundary_list_pending_aml",
        "new_verb_ids_created": 0,
        "counts": dict(Counter(r["classification"] for r in records)),
        "total": len(records),
        "records": records,
    }
    out = HERE / "pos_boundary_scan_174.json"
    out.write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(f"BUILT pos_boundary_scan_174.json: {len(records)} concepts {data['counts']}")


if __name__ == "__main__":
    main()
