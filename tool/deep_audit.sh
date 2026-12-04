#!/usr/bin/env bash
set -euo pipefail
[ -f "tool/config.env" ] && source "tool/config.env"
MAX_LINES="${MAX_LINES:-400}"

echo "=== DEEP FOCUS 14-POINT AUDIT ==="

branch=$(git branch --show-current)
echo "[1/14] Branch: $branch"

secrets=$(git status --porcelain | awk '{print $NF}' \
  | grep -E '\.(jks|keystore|p12|pem)$|key\.properties|google-services\.json|\.env$' || true)
[ -n "$secrets" ] && { echo "[2/14] FAIL Secrets: $secrets"; exit 1; }
echo "[2/14] Secrets guard: OK"

oversized=$(find lib android -type f \( -name "*.dart" -o -name "*.kt" -o -name "*.java" \) \
  ! -name "*.g.dart" ! -name "*.freezed.dart" ! -path "*/gen/*" \
  -exec awk -v max="$MAX_LINES" 'FNR>max {print FILENAME ":" FNR; nextfile}' {} + 2>/dev/null || true)
[ -n "$oversized" ] && { echo "[3/14] FAIL >$MAX_LINES lines:"; echo "$oversized"; exit 1; }
echo "[3/14] File size <= $MAX_LINES lines: OK"

bad_lc=$(python3 - << 'EOF'
import pathlib
bad = []
for f in pathlib.Path("lib").rglob("*.dart"):
    t = f.read_text(encoding="utf-8", errors="ignore")
    if "part of " in t and "extension " in t and "State<" not in t:
        if "void initState(" in t or "void dispose(" in t:
            bad.append(str(f))
print("\n".join(bad))
EOF
)
[ -n "$bad_lc" ] && { echo "[4/14] FAIL Lifecycle in extension part:"; echo "$bad_lc"; exit 1; }
echo "[4/14] Lifecycle centralization: OK"

diff_dart=$(git diff -U0 HEAD -- 'lib/*.dart' ':!*.g.dart' ':!*.freezed.dart' ':!*/gen/*' 2>/dev/null \
  | grep -E '^\+[^+]' || true)

if printf "%s" "$diff_dart" | grep -Eq '(darkTheme[[:space:]]*:|ThemeMode\.dark|ThemeData\.dark|Brightness\.dark|Colors\.black|0xFF000000|0xFF121212)'; then
  echo "[5/14] FAIL Dark theme/color added in diff"
  exit 1
fi
echo "[5/14] Light Futuristic UI guard: OK"

if printf "%s" "$diff_dart" | grep -iEq '(phonetic|transliteration|ipaText)'; then
  echo "[6/14] FAIL Written phonetics forbidden under translations"
  exit 1
fi
echo "[6/14] No written phonetics guard: OK"

if printf "%s" "$diff_dart" | grep -Eq "supportedLocales[[:space:]]*:[[:space:]]*\["; then
  echo "[7/14] FAIL Hardcoded supportedLocales list forbidden"
  exit 1
fi
echo "[7/14] Dynamic L10n allowlist guard: OK"

python3 - << 'EOF'
import json, pathlib, sys
for root in [pathlib.Path("lib/l10n"), pathlib.Path("packs")]:
    if not root.exists(): continue
    for jf in sorted(root.rglob("*.json")):
        d = json.loads(jf.read_text(encoding="utf-8"))
        if not d:
            print(f"EMPTY_JSON: {jf}")
            sys.exit(1)
EOF
echo "[8/14] JSON & L10n packs syntax: OK"

bash tool/check_all.sh >/dev/null
echo "[9/14] Project guardrails & L10n keys: OK"

python3 tool/check_parts.py >/dev/null
echo "[10/14] Part / part-of integrity: OK"

bad_img=$(python3 - << 'EOF'
import pathlib, struct
bad = []
if pathlib.Path("assets").exists():
    for p in pathlib.Path("assets").rglob("*.png"):
        if "sounds" in p.parts and "home_banners" not in p.parts:
            b = p.read_bytes()
            if len(b) >= 24 and b[:8] == b'\x89PNG\r\n\x1a\n':
                w, h = struct.unpack('>II', b[16:24])
                if w != h: bad.append(f"{p} ({w}x{h})")
print("\n".join(bad))
EOF
)
[ -n "$bad_img" ] && { echo "[11/14] FAIL Non-square sound PNG:"; echo "$bad_img"; exit 1; }
echo "[11/14] Sound imagery 1:1 ratio: OK"

echo "[12/14] Modified files count: $(git status --porcelain | wc -l | tr -d ' ')"
echo "[13/14] Local AI Agents: claude=$(command -v claude >/dev/null && echo OK || echo NO), gemini=$(command -v gemini >/dev/null && echo OK || echo NO)"

echo "[14/14] GitHub Cloud Pipelines:"
if command -v gh >/dev/null 2>&1; then
  gh run list --limit 4 --json workflowName,headBranch,status,conclusion,databaseId \
    --jq '.[] | "  - [\(.status)/\(.conclusion // "running")] \(.workflowName) (\(.headBranch)) #\(.databaseId)"'
fi
echo "=== ALL_14_CHECKS_PASSED ==="
