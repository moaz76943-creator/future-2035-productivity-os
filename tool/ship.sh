#!/usr/bin/env bash
set -euo pipefail
command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock || true
trap 'command -v termux-wake-unlock >/dev/null 2>&1 && termux-wake-unlock || true' EXIT
shopt -s expand_aliases
cd ~/projects/future-2035-productivity-os
source ~/.bashrc >/dev/null 2>&1 || true

git checkout claude-dev
python3 tool/bump_version.py
git add pubspec.yaml
git commit -m "chore(release): bump build version"
git push origin claude-dev

sleep 4
bash tool/watch_and_fix.sh
bash tool/release.sh

sleep 4
RID=$(gh run list -b release/play-store -L 1 --json databaseId -q '.[0].databaseId')
if [ -n "$RID" ]; then
  gh run watch "$RID"
  command -v termux-vibrate >/dev/null 2>&1 && termux-vibrate -d 500 || true
fi

dfapk
bash tool/install_latest_apk.sh
