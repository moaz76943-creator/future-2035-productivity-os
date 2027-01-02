#!/usr/bin/env python3
"""Build collocations C0601-C1000 from source_parts (deterministic)."""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
PARTS = [
    "part1_C0601-C0700.json", "part2_C0701-C0800.json",
    "part3_C0801-C0900.json", "part4_C0901-C1000.json",
]
OUT = HERE / "collocations_C0601-C1000.json"


def main():
    items = []
    for name in PARTS:
        data = json.loads((HERE / "source_parts" / name).read_text(encoding="utf-8"))
        assert isinstance(data, list) and len(data) == 100, (name, len(data))
        items.extend(data)
    assert len(items) == 400, len(items)
    collocations = []
    for i, it in enumerate(items):
        rec = {"id": f"C{601 + i:04d}"}
        rec.update(it)
        rec["proprietary_safe"] = True
        rec["native_reviewed"] = False
        rec["link_status"] = "topic_tags_only"
        rec["vocabulary_links"] = []
        collocations.append(rec)
    doc = {
        "schema_version": "1.0",
        "schema_status": "proposed_v1_pending_aml_approval",
        "section": "collocations",
        "lang_pair": "ar-en",
        "agent": "muse-agent4",
        "range": "C0601-C1000",
        "link_status": "topic_tags_only",
        "link_note": "Vocabulary links UNKNOWN; no invented IDs.",
        "proprietary_safe": True,
        "native_reviewed": False,
        "collocations": collocations,
    }
    OUT.write_text(json.dumps(doc, ensure_ascii=False, indent=1, sort_keys=True) + "\n",
                   encoding="utf-8")
    print(f"BUILT {OUT.name}: {len(collocations)} collocations")


if __name__ == "__main__":
    main()
