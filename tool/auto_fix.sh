#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
git checkout claude-dev
git tag -f df-before-agent >/dev/null 2>&1 || true

ERR_REPORT=$(bash tool/last_error.sh "${1:-}")
echo "$ERR_REPORT"
if echo "$ERR_REPORT" | grep -q "NO_FAILED_RUNS_FOUND"; then
  exit 0
fi

PROMPT="اقرأ AGENTS.md أولاً. أصلح هذا الخطأ القادم من GitHub Actions بأقل تعديل ممكن وبحد أقصى 400 سطر للملف، ثم تحقق من عدم كسر القواعد:\n$ERR_REPORT"
if command -v claude >/dev/null 2>&1; then
  claude -p "$PROMPT"
elif command -v gemini >/dev/null 2>&1; then
  gemini -p "$PROMPT"
fi
bash tool/deep_audit.sh
