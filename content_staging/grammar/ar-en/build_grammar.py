#!/usr/bin/env python3
"""Build grammar expansion G0061-G0160 from source_parts. Deterministic."""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
PARTS = [
    "part1_G0061-G0085.json",
    "part2_G0086-G0110.json",
    "part3_G0111-G0135.json",
    "part4_G0136-G0160.json",
]
OUT = HERE / "grammar_G0061-G0160.json"


def main():
    cards = []
    for name in PARTS:
        part = json.loads((HERE / "source_parts" / name).read_text(encoding="utf-8"))
        assert isinstance(part, list) and len(part) == 25, f"{name}: {len(part)}"
        for card in part:
            card = dict(card)
            card["proprietary_safe"] = True
            card["native_reviewed"] = False
            card["vocabulary_links"] = []
            card["link_status"] = "topic_tags_only"
            cards.append(card)
    ids = [c["id"] for c in cards]
    assert ids == [f"G{61 + i:04d}" for i in range(100)], ids[:3]
    doc = {
        "schema_version": "grammar_v1",
        "schema_status": "proposed_v1_pending_aml_approval",
        "section": "grammar",
        "lang_pair": "ar-en",
        "agent": "muse-agent4",
        "range": "G0061-G0160",
        "expansion_note": "Cards 61-160 expanding a 60-card core that is not "
                          "visible in claude-dev; overlap with G0001-G0060 "
                          "is UNKNOWN until Amal checks.",
        "link_status": "topic_tags_only",
        "proprietary_safe": True,
        "native_reviewed": False,
        "cards": cards,
    }
    OUT.write_text(json.dumps(doc, ensure_ascii=False, indent=2,
                              sort_keys=True) + "\n", encoding="utf-8")
    print(f"BUILT grammar_G0061-G0160.json: {len(cards)} cards")


if __name__ == "__main__":
    main()
