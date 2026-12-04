#!/usr/bin/env python3
import json, pathlib, sys, subprocess

if len(sys.argv) < 4:
    print('Usage: dfl10n <keyName> "English text" "النص العربي"')
    sys.exit(1)

key, en_val, ar_val = sys.argv[1], sys.argv[2], sys.argv[3]
l10n_dir = pathlib.Path("lib/l10n")
arb_files = sorted(l10n_dir.glob("*.arb"))
if not arb_files:
    print("No ARB files found in lib/l10n")
    sys.exit(1)

updated = 0
for arb in arb_files:
    data = json.loads(arb.read_text(encoding="utf-8"))
    if arb.name == "app_ar.arb":
        data[key] = ar_val
    elif arb.name == "app_en.arb":
        data[key] = en_val
        data[f"@{key}"] = {"description": f"UI label for {key}"}
    else:
        data.setdefault(key, en_val)
    arb.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    updated += 1

print(f"L10N_ADDED '{key}' across {updated} locale files.")
subprocess.run(["bash", "tool/check_all.sh"], check=True)
