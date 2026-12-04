#!/usr/bin/env python3
import json, pathlib, sys

heavy = []
if pathlib.Path("assets").exists():
    for f in sorted(pathlib.Path("assets").rglob("*")):
        if f.is_file() and f.stat().st_size > 500 * 1024:
            heavy.append(f"{f} ({f.stat().st_size // 1024} KB)")

bad_packs = []
if pathlib.Path("packs").exists():
    for jf in sorted(pathlib.Path("packs").rglob("*.json")):
        txt = jf.read_text(encoding="utf-8")
        json.loads(txt)
        low = txt.lower()
        if '"phonetic"' in low or '"transliteration"' in low or '"ipa"' in low:
            bad_packs.append(str(jf))

if bad_packs:
    print("PACKS_PHONETIC_FORBIDDEN:", bad_packs)
    sys.exit(1)

print(f"PACKS_AUDIT_OK | Heavy assets (>500KB): {len(heavy)}")
for h in heavy[:10]:
    print("  - WARN heavy asset:", h)
