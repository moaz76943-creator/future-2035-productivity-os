#!/usr/bin/env bash
# CI alert: one open issue per failing workflow+branch. GitHub then notifies the owner
# (mail / app), so nobody has to watch the runs. The issue is closed when the workflow passes.
# usage (inside Actions): bash tool/ci_alert.sh "<workflow name>" <failed|ok>
set -euo pipefail
WF="$1"; STATE="$2"
REPO="${GITHUB_REPOSITORY}"; BRANCH="${GITHUB_REF_NAME}"
TITLE="🚨 CI failing: ${WF} (${BRANCH})"
URL="${GITHUB_SERVER_URL}/${REPO}/actions/runs/${GITHUB_RUN_ID}"
NUM=$(gh api "repos/${REPO}/issues?state=open&labels=ci-alert&per_page=100" \
  --jq "[.[]|select(.title==\"${TITLE}\")][0].number // empty")

if [ "$STATE" = "ok" ]; then
  if [ -n "$NUM" ]; then
    gh api -X POST "repos/${REPO}/issues/${NUM}/comments" -f body="✅ Fixed — green again: ${URL}" >/dev/null
    gh api -X PATCH "repos/${REPO}/issues/${NUM}" -f state=closed >/dev/null
  fi
  exit 0
fi

JOBS=$(gh api "repos/${REPO}/actions/runs/${GITHUB_RUN_ID}/jobs?per_page=100" \
  --jq '.jobs[]|select(.conclusion=="failure")|"- **\(.name)**: " + ([.steps[]|select(.conclusion=="failure")|.name]|join(", "))' || true)
BODY="Workflow **${WF}** failed on \`${BRANCH}\` at \`${GITHUB_SHA:0:7}\`.

${JOBS}

Run: ${URL}
Find the error: \`bash tool/last_error.sh ${GITHUB_RUN_ID}\`"
if [ -n "$NUM" ]; then
  gh api -X POST "repos/${REPO}/issues/${NUM}/comments" -f body="Still failing: ${BODY}" >/dev/null
else
  gh api -X POST "repos/${REPO}/issues" -f title="$TITLE" -f body="$BODY" -f "labels[]=ci-alert" >/dev/null
fi
