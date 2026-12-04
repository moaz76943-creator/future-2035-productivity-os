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
                oversized_changed="${oversized_changed}${f}:${lines}
"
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
