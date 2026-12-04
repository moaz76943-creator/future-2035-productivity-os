#!/usr/bin/env bash
set -euo pipefail
[ -f "tool/config.env" ] && source "tool/config.env"
MAX_LINES="${MAX_LINES:-400}"

echo "=== DEEP FOCUS 10-POINT AUDIT ==="

branch=$(git branch --show-current)
echo "[1/10] Branch: $branch"
[ "$branch" != "claude-dev" ] && echo "  WARN: Switch to claude-dev before editing!"

secrets=$(git status --porcelain | awk '{print $NF}' | grep -E '\.(jks|keystore|p12|pem)$|key\.properties|google-services\.json|\.env$' || true)
if [ -n "$secrets" ]; then
  echo "[2/10] FAIL Secret files detected: $secrets"
  exit 1
fi
echo "[2/10] Secrets guard: OK"

oversized=$(find lib android -type f \( -name "*.dart" -o -name "*.kt" -o -name "*.java" \) \
  ! -name "*.g.dart" ! -name "*.freezed.dart" ! -path "*/gen/*" \
  -exec awk -v max="$MAX_LINES" 'FNR>max {print FILENAME ":" FNR; nextfile}' {} + 2>/dev/null || true)
if [ -n "$oversized" ]; then
  echo "[3/10] FAIL Over $MAX_LINES lines:"
  echo "$oversized"
  exit 1
fi
echo "[3/10] File size <= $MAX_LINES lines: OK"

bad_lifecycle=$(python3 - << 'LC_EOF'
import pathlib
bad = []
for f in pathlib.Path("lib").rglob("*.dart"):
    txt = f.read_text(encoding="utf-8", errors="ignore")
    if "part of " in txt and ("void initState(" in txt or "void dispose(" in txt):
        bad.append(str(f))
print("\n".join(bad))
LC_EOF
)
if [ -n "$bad_lifecycle" ]; then
  echo "[4/10] FAIL initState/dispose inside part file:"
  echo "$bad_lifecycle"
  exit 1
fi
echo "[4/10] Lifecycle centralization: OK"

dark_hits=$(git diff -U0 HEAD -- 'lib/*.dart' ':!*.g.dart' ':!*.freezed.dart' ':!*/gen/*' 2>/dev/null \
  | grep -E '^\+[^+]' \
  | grep -E '(darkTheme[[:space:]]*:|ThemeMode\.dark|ThemeData\.dark[[:space:]]*\(|brightness[[:space:]]*:[[:space:]]*Brightness\.dark|Colors\.black([[:space:],;\)]|$))' || true)
if [ -n "$dark_hits" ]; then
  echo "[5/10] FAIL Dark theme added:"
  echo "$dark_hits"
  exit 1
fi
echo "[5/10] Light Futuristic UI guard: OK"

phonetic_hits=$(git diff -U0 HEAD -- 'lib/*.dart' ':!*.g.dart' ':!*.freezed.dart' ':!*/gen/*' 2>/dev/null \
  | grep -E '^\+[^+]' \
  | grep -iE '(phonetic|transliteration|ipaText)' || true)
if [ -n "$phonetic_hits" ]; then
  echo "[6/10] FAIL Phonetic text forbidden under translations:"
  echo "$phonetic_hits"
  exit 1
fi
echo "[6/10] No written phonetics guard: OK"

python3 - << 'JSON_EOF'
import json, pathlib, sys
for root in [pathlib.Path("lib/l10n"), pathlib.Path("packs")]:
    if not root.exists(): continue
    for jf in sorted(root.rglob("*.json")):
        data = json.loads(jf.read_text(encoding="utf-8"))
        if not data:
            print(f"EMPTY_JSON: {jf}")
            sys.exit(1)
JSON_EOF
echo "[7/10] JSON & L10n packs syntax: OK"

bash tool/check_all.sh >/dev/null
python3 tool/check_parts.py >/dev/null
echo "[8/10] Guardrails & part files: OK"

bad_sounds=$(python3 - << 'IMG_EOF'
import pathlib, struct
bad = []
assets = pathlib.Path("assets")
if assets.exists():
    for p in assets.rglob("*.png"):
        if "sound" in str(p).lower():
            b = p.read_bytes()
            if len(b) >= 24 and b[:8] == b'\x89PNG\r\n\x1a\n':
                w, h = struct.unpack('>II', b[16:24])
                if w != h:
                    bad.append(f"{p} ({w}x{h})")
print("\n".join(bad))
IMG_EOF
)
if [ -n "$bad_sounds" ]; then
  echo "[9/10] FAIL Sound image must be 1:1 square:"
  echo "$bad_sounds"
  exit 1
fi
echo "[9/10] Sound imagery 1:1 ratio: OK"

echo "[10/10] GitHub Cloud Status:"
if command -v gh >/dev/null 2>&1; then
  gh run list --limit 4 --json workflowName,headBranch,status,conclusion,databaseId \
    --jq '.[] | "  - [\(.status)/\(.conclusion // "running")] \(.workflowName) (\(.headBranch)) #\(.databaseId)"'
fi
echo "=== DEEP_AUDIT_PASSED ==="
