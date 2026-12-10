#!/bin/bash
# Ships one finished word batch: checks, commit, push, PR to claude-dev, squash-merge, reset the session branch.
# Usage: bash tool/ship_words.sh "title"      (owner rule: merge every finished batch; no app build / APK CI)
cd "$(dirname "$0")/.." || exit 1
BR=$(git rev-parse --abbrev-ref HEAD); T=$(mktemp -d)
# Light mode (owner 2026-12-10): a data-only batch (packs/ only) runs just the data-safety check.
# Full checks run only when code/tools changed. No app build, no APK CI, ever.
if git status --porcelain | grep -v ' packs/' | grep -q .; then
  for t in tool/ai/packs/test_*.py; do python3 "$t" 2>&1 | tail -1; done | sort | uniq -c
  bash tool/check_all.sh 2>&1 | tail -1; bash tool/fast_check.sh 2>&1 | tail -1
else
  python3 tool/check_data_safety.py 2>&1 | tail -1
fi
git add -A && git commit -q -m "$1

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01TJTaqv9t5h8jwxgU32Lir7" && git push -q origin "$BR" 2>&1 | tail -1
python3 - "$1" "$BR" > "$T/pr.json" <<'P'
import json, sys
print(json.dumps({"title": sys.argv[1], "head": sys.argv[2], "base": "claude-dev", "body": sys.argv[1] + "\n\nRejected cells are held in packs/held, nothing is deleted.\n\n🤖 Generated with [Claude Code](https://claude.com/claude-code)\n\nhttps://claude.ai/code/session_01TJTaqv9t5h8jwxgU32Lir7"}))
P
REPO=moaz76943-creator/future-2035-productivity-os
for i in 1 2 3 4; do N=$(gh api repos/$REPO/pulls --input "$T/pr.json" --jq .number 2>/dev/null); [ -n "$N" ] && break; sleep 20; done
echo "PR $N"
for i in 1 2 3; do st=$(gh api repos/$REPO/pulls/$N --jq .mergeable_state); [ "$st" != unknown ] && break; sleep 5; done
gh api -X PUT repos/$REPO/pulls/$N/merge -f merge_method=squash --jq .merged && git fetch -q origin claude-dev && git reset -q --hard origin/claude-dev && git push -q --force-with-lease origin "$BR" 2>&1 | tail -1
