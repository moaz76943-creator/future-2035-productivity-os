#!/usr/bin/env bash
set -euo pipefail
FILE="${1:-}"
if [ -z "$FILE" ] || [ ! -f "$FILE" ]; then
  echo "Usage: dfsplit path/to/file.dart"
  exit 1
fi
echo "File: $FILE | Lines: $(wc -l < "$FILE" | tr -d ' ')"
grep -nE "^(class |extension |Widget |Future<|void )" "$FILE" || true
