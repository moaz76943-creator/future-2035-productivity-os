#!/usr/bin/env bash
set -euo pipefail
echo "=== PLAY STORE & RELEASE READINESS ==="
ver=$(grep -E '^version:' pubspec.yaml | awk '{print $2}')
echo "Pubspec version: $ver"

if grep -rq "com.deepfocus.study" android/app/; then
  echo "Application ID: com.deepfocus.study [OK]"
else
  echo "Application ID: MISSING com.deepfocus.study [FAIL]"
  exit 1
fi

last_tag=$(git tag --sort=-creatordate | head -n 1 || echo "none")
echo "Latest Git tag: $last_tag"

if command -v gh >/dev/null 2>&1; then
  sec_count=$(gh secret list 2>/dev/null | wc -l | tr -d ' ' || echo "0")
  echo "GitHub Secrets configured: $sec_count"
  gh run list --branch release/play-store --limit 2 \
    --json status,conclusion,databaseId \
    --jq '.[] | "Release CI: [\(.status)/\(.conclusion // "running")] #\(.databaseId)"' 2>/dev/null || true
fi
echo "=== STORE_CHECK_OK ==="
