#!/usr/bin/env bash
set -euo pipefail
LATEST=$(ls -t /sdcard/Download/*.apk ~/df_builds/*.apk 2>/dev/null | head -n 1 || true)
if [ -z "$LATEST" ]; then
  echo "No APK found. Run dfapk first."
  exit 1
fi
echo "Opening Android installer: $LATEST"
if command -v termux-open >/dev/null 2>&1; then
  termux-open "$LATEST"
else
  xdg-open "$LATEST"
fi
