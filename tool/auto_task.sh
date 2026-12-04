#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
TASK="$*"
[ -z "$TASK" ] && { echo 'Usage: dfauto "وصف المهمة"'; exit 1; }
bash tool/smart_agent.sh "$TASK"
git add -A
git commit -m "feat(ai): ${TASK:0:55}"
git push origin claude-dev
echo "=== DFAUTO_COMPLETE_AND_PUSHED ==="
