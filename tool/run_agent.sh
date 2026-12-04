#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
AGENT="${1:-claude}"
shift || true
TASK="$*"

git checkout claude-dev
git tag -f df-before-agent >/dev/null 2>&1 || true

RULES="اقرأ AGENTS.md و docs/templates/AI_TEMPLATES.md أولاً. التزم بـ: فرع claude-dev، حد 400 سطر للملف اليدوي، تقسيم part، واجهة فاتحة فقط، منع النطق المكتوب تحت الترجمة."

if [ -n "$TASK" ]; then
  if [ "$AGENT" = "gemini" ]; then
    gemini -p "$RULES المهمة المطلوبة: $TASK"
  else
    claude "$RULES المهمة المطلوبة: $TASK"
  fi
else
  "$AGENT"
fi

echo ""
echo "[Post-Agent] Running 14-point audit..."
bash tool/deep_audit.sh
