#!/usr/bin/env bash
set -euo pipefail
OUT="tool/ai_brief.md"
{
  echo "# Deep Focus Live Context"
  echo "- Branch: $(git branch --show-current) | Commit: $(git log -1 --oneline)"
  echo "- Rules: claude-dev only, max 400 lines/file, part split, Light UI only, 1:1 sound PNGs, dynamic 71-locale L10n, NO written phonetics."
  echo "- Key files: AGENTS.md, docs/templates/AI_TEMPLATES.md, docs/ui_map.txt"
  echo "- Recent GitHub runs:"
  gh run list --limit 4 --json workflowName,headBranch,status,conclusion,databaseId \
    --jq '.[] | "  * [\(.status)/\(.conclusion // "running")] \(.workflowName) (\(.headBranch)) #\(.databaseId)"' 2>/dev/null || true
} > "$OUT"
cat "$OUT"
if command -v termux-clipboard-set >/dev/null 2>&1; then
  termux-clipboard-set < "$OUT"
  echo "[COPIED TO PHONE CLIPBOARD]"
fi
