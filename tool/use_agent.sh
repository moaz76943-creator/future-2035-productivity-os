#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
TARGET="${1:-}"
if [ -z "$TARGET" ]; then
  grep -E '^(DEFAULT_AGENT|API_PROVIDER|ACTIVE_MODEL)=' tool/config.env || true
  echo "Available targets:"
  echo "  - api (REST: gemini / openrouter / groq / deepseek / ollama)"
  for c in gemini claude opencode ollama; do
    command -v "$c" >/dev/null 2>&1 && echo "  - $c [CLI READY]"
  done
  exit 0
fi

sed -i "s/^DEFAULT_AGENT=.*/DEFAULT_AGENT=$TARGET/" tool/config.env
echo "ACTIVE_AGENT_SET_TO: $TARGET"
