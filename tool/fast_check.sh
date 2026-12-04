#!/usr/bin/env bash
set -euo pipefail

changed_files=$(git status --porcelain | awk '{print $NF}' || true)

if [ -n "$changed_files" ]; then
  oversized_changed=""
  for f in $changed_files; do
    case "$f" in
      *.dart)
        case "$f" in
          *.g.dart|*.freezed.dart|*/gen/*) ;;
          *)
            if [ -f "$f" ]; then
              lines=$(wc -l < "$f" | tr -d " ")
              if [ "$lines" -gt 400 ]; then
                oversized_changed="${oversized_changed}${f}:${lines}\n"
              fi
            fi
            ;;
        esac
        ;;
    esac
  done
  if [ -n "$oversized_changed" ]; then
    echo "OVERSIZED_CHANGED_FILES:"
    printf "%b" "$oversized_changed"
    exit 1
  fi
fi

dark_hits=$(git diff -U0 HEAD -- 'lib/*.dart' ':!*.g.dart' ':!*.freezed.dart' ':!*/gen/*' 2>/dev/null \
  | grep -E '^\+[^+]' \
  | grep -E '(darkTheme[[:space:]]*:|ThemeMode\.dark|ThemeData\.dark[[:space:]]*\(|brightness[[:space:]]*:[[:space:]]*Brightness\.dark|Colors\.black([[:space:],;\)]|$))' || true)
if [ -n "$dark_hits" ]; then
  echo "DARK_THEME_FORBIDDEN (Light Futuristic UI only):"
  echo "$dark_hits"
  exit 1
fi

python3 - << 'JSONEOF'
import json, pathlib, sys
roots = [pathlib.Path("lib/l10n"), pathlib.Path("packs")]
for root in roots:
    if not root.exists():
        continue
    for jf in sorted(root.rglob("*.json")):
        try:
            data = json.loads(jf.read_text(encoding="utf-8"))
            if not data:
                print(f"EMPTY_JSON: {jf}")
                sys.exit(1)
        except Exception as e:
            print(f"INVALID_JSON: {jf} -> {e}")
            sys.exit(1)
JSONEOF

bash tool/check_all.sh >/dev/null
python3 tool/check_parts.py >/dev/null

oversized=$(find lib -type f -name "*.dart" \
  ! -name "*.g.dart" ! -name "*.freezed.dart" ! -path "*/gen/*" \
  -exec awk 'FNR>400 {print FILENAME ":" FNR; nextfile}' {} +)

if [ -n "$oversized" ]; then
  echo "OVERSIZED_FILES:"
  echo "$oversized"
  exit 1
fi

if echo "$changed_files" | grep -Eq "^(lib/.*(screen|widget|theme|ui).*\.dart|test/golden/.*\.dart)$"; then
  if command -v flutter >/dev/null 2>&1 && [ -d "test/golden" ]; then
    flutter test test/golden >/dev/null
  fi
fi

echo "FAST_CHECK_OK"
