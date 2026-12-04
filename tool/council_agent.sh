#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
TASK="$*"
[ -z "$TASK" ] && { echo 'Usage: dfcouncil "وصف المهمة المعقدة"'; exit 1; }

echo "=== [COUNCIL 1/3] ARCHITECT & CONTEXT SLICING ==="
python3 tool/build_index.py >/dev/null
python3 tool/context_slicer.py "$TASK" >/dev/null

echo "=== [COUNCIL 2/3] BUILDER + SELF-HEALING EXECUTION ==="
bash tool/smart_agent.sh "$TASK"

echo "=== [COUNCIL 3/3] CROSS-MODEL AUDITOR & FINAL HEAL ==="
DIFF=$(git diff HEAD)
if [ -n "$DIFF" ]; then
  AUDIT_NOTE=$(AGENT=api bash tool/ai_review.sh 2>/dev/null || bash tool/ai_review.sh 2>/dev/null || true)
  echo "$AUDIT_NOTE"
  if echo "$AUDIT_NOTE" | grep -Eqi '(خطأ|مشكلة|نسيان|bug|missing|error|broken)'; then
    echo "[!] Auditor flagged a potential issue -> running final heal pass..."
    bash tool/smart_agent.sh --heal-only
  fi
fi
echo "=== COUNCIL_MISSION_COMPLETE ==="
