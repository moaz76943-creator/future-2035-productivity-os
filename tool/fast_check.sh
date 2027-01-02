#!/usr/bin/env bash
set -euo pipefail
[ -f "tool/config.env" ] && source "tool/config.env"
MAX_LINES="${MAX_LINES:-400}"
BLOCK_DARK_THEME="${BLOCK_DARK_THEME:-1}"
RUN_GOLDENS="${RUN_GOLDENS:-auto}"
CHECK_JSON="${CHECK_JSON:-1}"

changed_files=$(git status --porcelain | awk '{print $NF}' || true)

if [ -n "$changed_files" ]; then
  while IFS= read -r -d '' f; do
    case "$f" in
      *.dart|*.kt|*.java|*.py)
        case "$f" in *.g.dart|*.freezed.dart|*/gen/*) ;;
        *)
          if [ -f "$f" ]; then
            lines=$(awk 'END {print NR}' "$f")
            if [ "$lines" -ge 400 ] || [ "$lines" -gt "$MAX_LINES" ]; then
              echo "OVERSIZED_CHANGED: $f ($lines lines, must be under 400 and at most $MAX_LINES)"
              exit 1
            fi
          fi ;;
        esac ;;
    esac
  done < <(git ls-files -z --modified --others --exclude-standard
           git diff --cached --name-only -z)
fi

if [ "$BLOCK_DARK_THEME" = "1" ]; then
  dark_hits=$(git diff -U0 HEAD -- 'lib/*.dart' ':!*.g.dart' ':!*.freezed.dart' ':!*/gen/*' 2>/dev/null \
    | grep -E '^\+[^+]' \
    | grep -E '(darkTheme[[:space:]]*:|ThemeMode\.dark|ThemeData\.dark[[:space:]]*\(|brightness[[:space:]]*:[[:space:]]*Brightness\.dark|Colors\.black([[:space:],;\)]|$))' || true)
  if [ -n "$dark_hits" ]; then
    echo "DARK_THEME_FORBIDDEN:"
    echo "$dark_hits"
    exit 1
  fi
fi

if [ "$CHECK_JSON" = "1" ]; then
  python3 - << 'JSONEOF'
import json, pathlib, sys
for root in [pathlib.Path("lib/l10n"), pathlib.Path("packs")]:
    if not root.exists(): continue
    for jf in sorted(root.rglob("*.json")):
        data = json.loads(jf.read_text(encoding="utf-8"))
        if not data:
            print(f"EMPTY_JSON: {jf}")
            sys.exit(1)
JSONEOF
fi

# UI lint (dark colours, left/right, bare Text in Row, size): strict on the files you changed.
ui_changed=$(echo "$changed_files" | grep -E '\.dart$' || true)
if [ -n "$ui_changed" ]; then
  python3 tool/ui_xray.py --strict $ui_changed
else
  python3 tool/ui_xray.py | tail -n 1
fi

python3 tool/code_xray.py >/dev/null
bash tool/check_all.sh >/dev/null
python3 tool/check_parts.py >/dev/null

oversized=$(find lib -type f -name "*.dart" \
  ! -name "*.g.dart" ! -name "*.freezed.dart" ! -path "*/gen/*" \
  -exec awk -v max="$MAX_LINES" 'FNR>max {print FILENAME ":" FNR; nextfile}' {} +)
if [ -n "$oversized" ]; then
  echo "OVERSIZED_FILES:"
  echo "$oversized"
  exit 1
fi

if [ "$RUN_GOLDENS" != "off" ] && command -v flutter >/dev/null 2>&1 && [ -d "test/golden" ]; then
  if [ "$RUN_GOLDENS" = "always" ] || echo "$changed_files" | grep -Eq "^(lib/.*(screen|widget|theme|ui).*\.dart|test/golden/.*\.dart)$"; then
    flutter test test/golden >/dev/null
  fi
fi

echo "FAST_CHECK_OK (max=${MAX_LINES}, dark_block=${BLOCK_DARK_THEME}, goldens=${RUN_GOLDENS})"
