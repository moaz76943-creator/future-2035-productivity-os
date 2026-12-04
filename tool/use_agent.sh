#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
TARGET="${1:-}"
if [ -z "$TARGET" ]; then
  grep '^DEFAULT_AGENT=' tool/config.env || echo "DEFAULT_AGENT=gemini"
  echo "Installed CLIs:"
  for c in gemini claude opencode ollama codex; do
    command -v "$c" >/dev/null 2>&1 && echo "  - $c [READY]"
  done
  exit 0
fi

if grep -q '^DEFAULT_AGENT=' tool/config.env; then
  sed -i "s/^DEFAULT_AGENT=.*/DEFAULT_AGENT=$TARGET/" tool/config.env
else
  echo "DEFAULT_AGENT=$TARGET" >> tool/config.env
fi
echo "ACTIVE_AGENT_SET_TO: $TARGET"
