#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
RAW="$*"
[ -z "$RAW" ] && { echo 'Usage: dfbatch "مهمة 1 | مهمة 2 | مهمة 3"'; exit 1; }

IFS='|' read -ra TASKS <<< "$RAW"
total=${#TASKS[@]}
idx=0
for item in "${TASKS[@]}"; do
  idx=$((idx + 1))
  task=$(echo "$item" | xargs)
  [ -z "$task" ] && continue
  echo "=========================================="
  echo ">>> BATCH [$idx/$total]: $task"
  echo "=========================================="
  bash tool/smart_agent.sh "$task"
  git add -A
  git commit -m "feat(batch-$idx): ${task:0:50}" || true
done

git push origin claude-dev
command -v termux-vibrate >/dev/null 2>&1 && termux-vibrate -d 500 || true
echo "=== ALL $total BATCH TASKS COMPLETED & PUSHED ==="
