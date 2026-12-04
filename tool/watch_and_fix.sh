#!/usr/bin/env bash
set -euo pipefail
command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock || true
trap 'command -v termux-wake-unlock >/dev/null 2>&1 && termux-wake-unlock || true' EXIT
cd ~/projects/future-2035-productivity-os
rid=$(gh run list -b claude-dev -L 1 --json databaseId -q '.[0].databaseId')
echo "Watching GitHub run #$rid..."
if gh run watch "$rid"; then
  command -v termux-vibrate >/dev/null 2>&1 && termux-vibrate -d 300 || true
  echo "CLOUD_CI_GREEN: #$rid"
  exit 0
fi

echo "[!] Run #$rid failed. Fetching logs and auto-healing..."
ERR_LOG=$(gh run view "$rid" --log-failed 2>&1 | tail -n 80)
python3 tool/context_slicer.py "$ERR_LOG" >/dev/null
AGENT="${DEFAULT_AGENT:-gemini}" bash tool/smart_agent.sh "أصلح خطأ البناء السحابي التالي من GitHub Actions دون كسر أي ملف آخر:\n$ERR_LOG"
git add -A
git commit -m "fix(ci): auto-heal cloud failure from #$rid"
git push origin claude-dev
echo "=== AUTO_FIX_PUSHED ==="
