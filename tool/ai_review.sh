#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
[ -f "tool/config.env" ] && source "tool/config.env"
DIFF=$(git diff HEAD)
[ -z "$DIFF" ] && { echo "No uncommitted changes to review."; exit 0; }
AGENT_CMD="${DEFAULT_AGENT:-gemini}"
PROMPT="راجع هذا التعديل (git diff) في 5 نقاط قصيرة فقط: هل يوجد خطأ منطقي، نسيان ترجمة، ثيم داكن، أو تجاوز 400 سطر؟\n$DIFF"
if [ "$AGENT_CMD" = "opencode" ]; then
  opencode run "$PROMPT"
else
  "$AGENT_CMD" -p "$PROMPT"
fi
