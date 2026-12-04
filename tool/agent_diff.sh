#!/usr/bin/env bash
set -euo pipefail
echo "=== AGENT DIFF & LINE BUDGET ==="
files=$(git status --porcelain | awk '{print $NF}')
if [ -z "$files" ]; then
  echo "Working tree clean (0 modified files)."
  exit 0
fi
for f in $files; do
  if [ -f "$f" ]; then
    lines=$(wc -l < "$f" | tr -d ' ')
    status="OK"
    case "$f" in
      *.dart|*.kt|*.java)
        case "$f" in
          *.g.dart|*.freezed.dart|*/gen/*) status="GEN" ;;
          *) [ "$lines" -gt 400 ] && status="OVER_400!" ;;
        esac ;;
    esac
    echo "  [$status] $f ($lines lines)"
  fi
done
