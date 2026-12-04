#!/usr/bin/env bash
set -euo pipefail

RUN_ID="${1:-}"
if [ -z "$RUN_ID" ]; then
  RUN_ID=$(gh run list --limit 15 --json databaseId,conclusion \
    --jq '([.[] | select(.conclusion == "failure")][0].databaseId) // empty')
fi

if [ -z "$RUN_ID" ]; then
  echo "NO_FAILED_RUNS_FOUND"
  exit 0
fi

echo "=== FAILED RUN SUMMARY (COPY TO AI AGENT) ==="
gh run view "$RUN_ID" --json databaseId,workflowName,headBranch,status,conclusion,url \
  --jq '"Run ID: \(.databaseId)\nWorkflow: \(.workflowName)\nBranch: \(.headBranch)\nStatus: \(.status)/\(.conclusion)\nURL: \(.url)"'
echo "--- ERROR LINES ---"
ERR=$(gh run view "$RUN_ID" --log-failed 2>/dev/null \
  | grep -E -B 1 -A 4 "error •|warning •|info •|\[E\]|Some tests failed|Error:|Exception:|FAILED|exit code|AssertionError|Null check operator" \
  | head -n 45 || true)
if [ -n "$ERR" ]; then
  echo "$ERR"
else
  gh run view "$RUN_ID" --log-failed 2>/dev/null | tail -n 35
fi
echo "============================================="
