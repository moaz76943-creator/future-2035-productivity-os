#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
TASK="$*"
if [ -z "$TASK" ]; then
  echo 'Usage: dfdo "وصف المهمة المطلوبة"'
  exit 1
fi

git checkout claude-dev
git tag -f df-before-agent >/dev/null 2>&1 || true

RULES="اقرأ AGENTS.md و docs/templates/AI_TEMPLATES.md و docs/ui_map.txt أولاً. التزم بـ: فرع claude-dev، حد 400 سطر للملف اليدوي، تقسيم part، واجهة فاتحة فقط، منع النطق المكتوب تحت الترجمة."
AGENT="${AGENT:-claude}"
if [ "$AGENT" = "gemini" ] || ! command -v claude >/dev/null 2>&1; then
  gemini -p "$RULES المهمة: $TASK"
else
  gemini -p "$RULES المهمة: $TASK"
fi

if command -v dart >/dev/null 2>&1; then
  changed_dart=$(git status --porcelain | awk '{print $NF}' | grep '\.dart$' || true)
  [ -n "$changed_dart" ] && dart format $changed_dart >/dev/null 2>&1 || true
fi

bash tool/deep_audit.sh
git add -A
git commit -m "feat(agent): ${TASK:0:60}"
git push origin claude-dev
echo "=== DFDO_DONE_AND_PUSHED ==="
