#!/usr/bin/env python3
"""Builder for muse-agent4 conversations D0121-D0240 (schema v1, pending Aml approval).

Reads authored source parts, applies documented permanent fixes (tanwin-on-alef
normalization for a closed adverb list), and writes the deterministic delivery
JSON. Corrections live here / in source parts, never as hand patches to output.
"""
import json
import re
import sys
from pathlib import Path

BASE = Path(__file__).resolve().parent
PARTS = [
    BASE / "source_parts" / "part1_D0121-D0150.json",
    BASE / "source_parts" / "part2_D0151-D0180.json",
    BASE / "source_parts" / "part3_D0181-D0210.json",
    BASE / "source_parts" / "part4_D0211-D0240.json",
]
OUT = BASE / "conversations_D0121-D0240.json"

# Closed list: bare adverb -> tanwin-on-alef form (permanent fix, logged in ERRORS.md).
TANWIN_FIXES = {
    "جدا": "جداً", "غدا": "غداً", "أيضا": "أيضاً", "ايضا": "أيضاً",
    "مثالا": "مثالاً", "قريبا": "قريباً", "سريعا": "سريعاً", "كثيرا": "كثيراً",
    "قليلا": "قليلاً", "جيدا": "جيداً", "تماما": "تماماً", "أحيانا": "أحياناً",
    "احيانا": "أحياناً", "دائما": "دائماً", "أبدا": "أبداً", "ابدا": "أبداً",
    "فورا": "فوراً", "معا": "معاً", "صباحا": "صباحاً", "ليلا": "ليلاً",
    "نهارا": "نهاراً", "حالا": "حالاً", "تقريبا": "تقريباً", "خاصة": "خاصةً",
}
# Wrong-order tanwin (fathatan before alef) -> correct order.
WRONG_ORDER = re.compile(r"ًا(?=[\s،؛؟!.…]|$)")


def fix_arabic(text: str) -> str:
    text = WRONG_ORDER.sub("اً", text)
    for bare, fixed in TANWIN_FIXES.items():
        text = re.sub(rf"(?<![\w؀-ۿ]){re.escape(bare)}(?![\w؀-ۿ])", fixed, text)
    return text


def walk(obj):
    if isinstance(obj, dict):
        return {k: walk(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [walk(v) for v in obj]
    if isinstance(obj, str) and re.search(r"[؀-ۿ]", obj):
        return fix_arabic(obj)
    return obj


def main() -> int:
    conversations = []
    for part in PARTS:
        if not part.exists():
            print(f"MISSING part: {part}", file=sys.stderr)
            return 1
        data = json.loads(part.read_text(encoding="utf-8"))
        if not isinstance(data, list):
            print(f"NOT A LIST: {part}", file=sys.stderr)
            return 1
        conversations.extend(data)
    conversations = walk(conversations)
    conversations.sort(key=lambda c: c["id"])
    ids = [c["id"] for c in conversations]
    expected = [f"D{n:04d}" for n in range(121, 241)]
    if ids != expected:
        print(f"ID SEQUENCE MISMATCH: got {len(ids)} ids, first diff at "
              f"{next((i for i, (a, b) in enumerate(zip(ids, expected)) if a != b), 'length')}",
              file=sys.stderr)
        return 1
    payload = {
        "schema_version": "conversations-ar-en-v1",
        "schema_status": "proposed_v1_pending_aml_approval",
        "section": "conversations",
        "lang_pair": "ar-en",
        "agent": "muse-agent4",
        "range": {"from": "D0121", "to": "D0240", "count": len(conversations)},
        "link_status": "topic_tags_only",
        "link_note": "No vocabulary-ID links: D0001-D0030 plans/schema were not present "
                     "in claude-dev at production time; topic_tags only, no invented IDs.",
        "proprietary_safe": True,
        "native_reviewed": False,
        "conversations": conversations,
    }
    OUT.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    turns = sum(len(c["turns"]) for c in conversations)
    print(f"BUILT {OUT.name}: {len(conversations)} conversations, {turns} turns")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
