#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
echo "=== DF SNAPSHOT ==="
echo "Branch: $(git branch --show-current) | Head: $(git log -1 --oneline)"
echo "Modified: $(git status --porcelain | wc -l | tr -d ' ') files"
if command -v gh >/dev/null 2>&1; then
  gh run list --limit 4 --json workflowName,headBranch,status,conclusion,databaseId \
    --jq '.[] | "\(.workflowName) [\(.headBranch)]: \(.status)/\(.conclusion // "running") (#\(.databaseId))"'
fi
echo "==================="
