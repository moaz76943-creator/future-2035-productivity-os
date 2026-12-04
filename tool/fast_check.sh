#!/usr/bin/env bash
set -euo pipefail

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

echo "FAST_CHECK_OK"
