#!/usr/bin/env bash
set -euo pipefail

echo "=== 1. CLI AGENTS IN TERMUX ==="
for tool in opencode claude codex gemini aider gh; do
  if command -v "$tool" >/dev/null 2>&1; then
    ver=$("$tool" --version 2>/dev/null | head -n 1 || echo "installed")
    echo "[OK] $tool -> $ver"
  else
    echo "[--] $tool (not installed)"
  fi
done

echo ""
echo "=== 2. RUNNING AGENT PROCESSES ==="
procs=$(ps -ef 2>/dev/null | grep -E "opencode|claude|codex|gemini|aider|flutter_tester" | grep -v grep || true)
if [ -n "$procs" ]; then
  echo "$procs"
else
  echo "No active local agent processes right now."
fi

echo ""
echo "=== 3. REPO AGENT RULES & GUARDRAILS ==="
for f in AGENTS.md CLAUDE.md docs/templates/AI_TEMPLATES.md .githooks/pre-commit tool/fast_check.sh tool/last_error.sh tool/release.sh; do
  if [ -f "$f" ]; then
    lines=$(wc -l < "$f" | tr -d " ")
    echo "[OK] $f (${lines} lines)"
  else
    echo "[MISSING] $f"
  fi
done
hooks_path=$(git config core.hooksPath || echo "default")
echo "Git hooksPath: $hooks_path"

echo ""
echo "=== 4. GIT BRANCH & RECENT AGENT COMMITS ==="
echo "Current branch: $(git branch --show-current)"
git status -s
git log -n 5 --oneline

echo ""
echo "=== 5. GITHUB CLOUD AGENTS (WORKFLOWS) ==="
if command -v gh >/dev/null 2>&1; then
  gh run list --limit 6 --json databaseId,workflowName,headBranch,status,conclusion \
    --jq '.[] | "[\(.status)/\(.conclusion // "running")] \(.workflowName) (\(.headBranch)) -> ID: \(.databaseId)"'
else
  echo "gh CLI not available"
fi
