#!/usr/bin/env bash
# Safe release helper: sync release/play-store, merge claude-dev, run the guardrails,
# push, then trigger android-release.yml. Stops on the first problem; never force-pushes.
# Usage: bash tool/release.sh [--no-trigger]
set -euo pipefail

# SMART_CI_GATE
if [ "${1:-}" != "--force" ] && command -v gh >/dev/null 2>&1; then
  ci_info=$(gh run list --branch claude-dev --limit 10 --json databaseId,status,conclusion,workflowName \
    --jq '([.[] | select(.workflowName == "Android APK CI")][0] // empty) | "\(.status)|\(.conclusion)|\(.databaseId)"' || true)
  if [ -n "$ci_info" ]; then
    ci_status=$(printf "%s" "$ci_info" | cut -d"|" -f1)
    ci_conclusion=$(printf "%s" "$ci_info" | cut -d"|" -f2)
    ci_id=$(printf "%s" "$ci_info" | cut -d"|" -f3)
    if [ "$ci_status" != "completed" ] || [ "$ci_conclusion" != "success" ]; then
      echo "[RELEASE BLOCKED] Android APK CI on claude-dev is not green yet ($ci_status/$ci_conclusion, run $ci_id)."
      echo "Wait for it to finish, or inspect errors with: bash tool/last_error.sh $ci_id"
      echo "To bypass intentionally, run: bash tool/release.sh --force"
      exit 1
    fi
  fi
fi


ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

DEV=claude-dev
REL=release/play-store
WORKFLOW=android-release.yml
START="$(git rev-parse --abbrev-ref HEAD)"

die() { echo "release.sh: $*" >&2; exit 1; }

[ -z "$(git status --porcelain)" ] || die "working tree is not clean; commit or stash first."

git fetch origin "$DEV"
git show-ref --verify --quiet "refs/remotes/origin/$DEV" || die "origin/$DEV not found."

# Local claude-dev must equal origin/claude-dev (pushed, nothing missing).
git checkout "$DEV"
git merge --ff-only "origin/$DEV" || die "$DEV diverged from origin/$DEV; resolve first."
[ "$(git rev-parse "$DEV")" = "$(git rev-parse "origin/$DEV")" ] || die "$DEV has unpushed commits; push and wait for CI first."

# Sync (or create) the release branch.
if git ls-remote --exit-code --heads origin "$REL" >/dev/null 2>&1; then
  git fetch origin "$REL"
  git checkout -B "$REL" "origin/$REL"
else
  echo "origin/$REL does not exist yet; creating it from $DEV."
  git checkout -B "$REL" "$DEV"
fi

git merge --no-edit "$DEV" || { git merge --abort || true; git checkout "$START"; die "merge conflict; resolve manually."; }

bash tool/check_all.sh

git push -u origin "$REL"

if [ "${1:-}" = "--no-trigger" ]; then
  echo "Pushed $REL. Skipped trigger (--no-trigger)."
else
  command -v gh >/dev/null 2>&1 || die "gh CLI missing; trigger $WORKFLOW manually on $REL."
  gh workflow run "$WORKFLOW" --ref "$REL"
  echo "Triggered $WORKFLOW on $REL."
fi

git checkout "$START"
