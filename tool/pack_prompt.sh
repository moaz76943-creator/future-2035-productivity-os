#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
TASK="$*"
[ -z "$TASK" ] && { echo 'Usage: dfpack "وصف المهمة"'; exit 1; }
python3 tool/build_index.py >/dev/null
python3 tool/context_slicer.py "$TASK" >/dev/null

OUT="tool/external_prompt.md"
{
  cat tool/task_context.md
  echo "---"
  cat docs/RECIPES.md
  echo "---"
  echo "Output complete, clean Dart code blocks with exact file paths."
} > "$OUT"

cat "$OUT"
if command -v termux-clipboard-set >/dev/null 2>&1; then
  termux-clipboard-set < "$OUT"
  echo "[COPIED TO CLIPBOARD — PASTE IN ANY AI, THEN RUN: dfheal]"
fi
