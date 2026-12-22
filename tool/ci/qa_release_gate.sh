#!/usr/bin/env bash
# QA pre-release gate for .github/workflows/android-apk-ci.yml.
#
# The APK build runs in parallel with the tests (it is the slow path), so it
# may only leave a *draft* release. Drafts create no tag and are invisible to
# anyone without push access. A later job that needs every test shard then
# either promotes the draft to a pre-release or deletes it:
#
#   qa_release_gate.sh decide <verify_result> <dry_run>  -> publish|dry-run|discard
#   qa_release_gate.sh draft  <tag> <sha> <title> <notes> <file>...
#   qa_release_gate.sh apply  <tag> <publish|dry-run|discard>
#
# Anything other than verify_result == "success" discards (failure, cancelled,
# skipped, empty). Needs GH_TOKEN and GITHUB_REPOSITORY for draft/apply.
# Self-test: bash tool/ci/test_qa_release_gate.sh (no network, stubbed gh).
set -euo pipefail

KEEP=5               # published qa-* pre-releases to keep
STALE_DRAFT_SECS=21600  # drafts older than 6h are leftovers of cancelled runs

decide() {
  local verify="${1:-}" dry="${2:-false}"
  if [[ "$verify" != "success" ]]; then echo discard; return; fi
  if [[ "$dry" == "true" ]]; then echo dry-run; else echo publish; fi
}

# Release ids of drafts carrying <tag> (drafts have no git tag yet).
draft_ids() {
  gh api "repos/$GITHUB_REPOSITORY/releases" --paginate \
    --jq ".[] | select(.draft and .tag_name == \"$1\") | .id"
}

delete_drafts() {
  local id
  for id in $(draft_ids "$1"); do
    gh api -X DELETE "repos/$GITHUB_REPOSITORY/releases/$id" >/dev/null
    echo "deleted draft $1 (id $id)"
  done
}

draft() {
  local tag="$1" sha="$2" title="$3" notes="$4"; shift 4
  delete_drafts "$tag"  # a re-run replaces its own earlier draft
  gh release create "$tag" "$@" --draft --prerelease --target "$sha" \
    --title "$title" --notes "$notes" >/dev/null
  echo "created draft $tag (not visible, not tagged, until every test passes)"
}

prune() {
  local now old
  gh release list --limit 100 --json tagName,isPrerelease,isDraft,createdAt \
    --jq '[.[] | select(.isPrerelease and (.isDraft | not) and (.tagName | startswith("qa-")))]
          | sort_by(.createdAt) | reverse | .['"$KEEP"':] | .[].tagName' |
    while read -r old; do gh release delete "$old" --yes --cleanup-tag || true; done
  now=$(date +%s)
  gh api "repos/$GITHUB_REPOSITORY/releases" --paginate \
    --jq ".[] | select(.draft and (.tag_name | startswith(\"qa-\")))
          | select(($now - (.created_at | fromdateiso8601)) > $STALE_DRAFT_SECS) | .id" |
    while read -r old; do gh api -X DELETE "repos/$GITHUB_REPOSITORY/releases/$old" >/dev/null || true; done
}

apply() {
  local tag="$1" decision="$2" id
  case "$decision" in
    publish)
      id=$(draft_ids "$tag" | head -n1)
      if [[ -z "$id" ]]; then echo "no draft $tag to publish" >&2; exit 1; fi
      # An older published release of the same commit (re-run) gives way.
      gh release delete "$tag" --yes --cleanup-tag 2>/dev/null || true
      gh api -X PATCH "repos/$GITHUB_REPOSITORY/releases/$id" \
        -F draft=false -F prerelease=true >/dev/null
      echo "published $tag: every test shard passed"
      prune ;;
    dry-run)
      delete_drafts "$tag"
      echo "dry run: every test shard passed, $tag WOULD be published" ;;
    discard)
      delete_drafts "$tag"
      echo "NOT published: tests did not all pass, draft $tag discarded" ;;
    *) echo "unknown decision: $decision" >&2; exit 2 ;;
  esac
}

cmd="${1:-}"; shift || true
case "$cmd" in
  decide) decide "$@" ;;
  draft) draft "$@" ;;
  apply) apply "$@" ;;
  *) sed -n '2,16p' "$0"; exit 2 ;;
esac
