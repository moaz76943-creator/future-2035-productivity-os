#!/usr/bin/env python3
"""Build collocations C0251-C0600 from source_parts (deterministic)."""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
PARTS = [
    "part1_C0251-C0320.json", "part2_C0321-C0390.json",
    "part3_C0391-C0460.json", "part4_C0461-C0530.json",
    "part5_C0531-C0600.json",
]
OUT = HERE / "collocations_C0251-C0600.json"


def main():
    items = []
    for name in PARTS:
        data = json.loads((HERE / "source_parts" / name).read_text(encoding="utf-8"))
        assert isinstance(data, list) and len(data) == 70, (name, len(data))
        items.extend(data)
    assert len(items) == 350, len(items)
    collocations = []
    for i, it in enumerate(items):
        rec = {"id": f"C{251 + i:04d}"}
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
        "range": "C0251-C0600",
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
