#!/usr/bin/env bash
set -euo pipefail
echo "=== GITHUB WORKFLOWS & BRANCHES ==="
python3 - << 'PYEOF'
import pathlib, sys
wf_dir = pathlib.Path(".github/workflows")
count = 0
for wf in sorted(wf_dir.glob("*.y*ml")):
    if "\t" in wf.read_text(encoding="utf-8"):
        print(f"YAML_TAB_ERROR: {wf}")
        sys.exit(1)
    count += 1
print(f"Workflows syntax: OK ({count} files)")
PYEOF

if command -v gh >/dev/null 2>&1; then
  for br in claude-dev release/play-store content-packs; do
    echo "-- Branch: $br --"
    gh run list --branch "$br" --limit 2 \
      --json workflowName,status,conclusion,databaseId \
      --jq '.[] | "  [\(.status)/\(.conclusion // "running")] \(.workflowName) (#\(.databaseId))"' 2>/dev/null || true
  done
fi
