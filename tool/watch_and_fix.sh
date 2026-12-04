#!/usr/bin/env bash
set -euo pipefail
command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock || true
trap 'command -v termux-wake-unlock >/dev/null 2>&1 && termux-wake-unlock || true' EXIT

cd ~/projects/future-2035-productivity-os
SHA=$(git rev-parse HEAD)
echo "Watching all claude-dev CI workflows for commit ${SHA:0:8}..."

for _ in $(seq 1 15); do
  IDS=$(gh run list -b claude-dev --commit "$SHA" --json databaseId -q '.[].databaseId' 2>/dev/null || true)
  [ -n "$IDS" ] && break
  sleep 2
done

if [ -z "${IDS:-}" ]; then
  IDS=$(gh run list -b claude-dev -w "Android APK CI" -L 1 --json databaseId -q '.[0].databaseId')
fi

for rid in $IDS; do
  echo "-> Watching workflow run #$rid..."
  if ! gh run watch "$rid"; then
    echo "[!] Run #$rid failed. Fetching logs and auto-healing..."
    ERR_LOG=$(gh run view "$rid" --log-failed 2>&1 | tail -n 80)
    python3 tool/context_slicer.py "$ERR_LOG" >/dev/null
    AGENT="${DEFAULT_AGENT:-gemini}" bash tool/smart_agent.sh "أصلح خطأ البناء السحابي التالي من GitHub Actions دون كسر أي ملف آخر:\n$ERR_LOG"
    git add -A
    git commit -m "fix(ci): auto-heal cloud failure from #$rid"
    git push origin claude-dev
    echo "=== AUTO_FIX_PUSHED ==="
    exit 0
  fi
done

command -v termux-vibrate >/dev/null 2>&1 && termux-vibrate -d 300 || true
echo "ALL_CLOUD_CI_GREEN_FOR_${SHA:0:8}"
