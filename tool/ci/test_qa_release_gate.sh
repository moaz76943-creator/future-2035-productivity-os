#!/usr/bin/env bash
# Self-test for tool/ci/qa_release_gate.sh. No network: `gh` is a stub that
# logs every call, so we can prove a failed test run never publishes.
#   bash tool/ci/test_qa_release_gate.sh
set -euo pipefail
GATE="$(cd "$(dirname "$0")" && pwd)/qa_release_gate.sh"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
fails=0
check() { if [[ "$2" == "$3" ]]; then echo "ok   $1"; else echo "FAIL $1: got '$2' want '$3'"; fails=$((fails+1)); fi; }

# decide: only an all-green verify may publish.
check "success publishes"        "$(bash "$GATE" decide success false)" publish
check "success + dry run"        "$(bash "$GATE" decide success true)"  dry-run
check "failure discards"         "$(bash "$GATE" decide failure false)" discard
check "cancelled discards"       "$(bash "$GATE" decide cancelled false)" discard
check "skipped discards"         "$(bash "$GATE" decide skipped false)" discard
check "empty result discards"    "$(bash "$GATE" decide '' false)"      discard
check "failure + dry run"        "$(bash "$GATE" decide failure true)"  discard
check "case-sensitive (Success)" "$(bash "$GATE" decide Success false)" discard

# Stub gh: answers the draft lookup with id 111 when HAS_DRAFT=1.
mkdir -p "$TMP/bin"
cat > "$TMP/bin/gh" <<'EOF'
#!/usr/bin/env bash
echo "gh $*" >> "$LOG"
if [[ "$*" == *"--paginate"* && "$*" == *'.tag_name == "qa-abc1234"'* && "${HAS_DRAFT:-0}" == 1 ]]; then echo 111; fi
exit 0
EOF
chmod +x "$TMP/bin/gh"
run_apply() { # <decision> <has_draft> -> log path
  local log="$TMP/log.$1.$2"; : > "$log"
  LOG="$log" HAS_DRAFT="$2" GITHUB_REPOSITORY=o/r PATH="$TMP/bin:$PATH" \
    bash "$GATE" apply qa-abc1234 "$1" > "$TMP/out" 2>&1 || echo "exit=$?" >> "$TMP/out"
  echo "$log"
}
promoted() { grep -c 'PATCH repos/o/r/releases/111 -F draft=false' "$1" || true; }
deleted()  { grep -c 'DELETE repos/o/r/releases/111' "$1" || true; }

L=$(run_apply discard 1); check "discard never promotes" "$(promoted "$L")" 0
check "discard deletes the draft" "$(deleted "$L")" 1
L=$(run_apply dry-run 1); check "dry run never promotes" "$(promoted "$L")" 0
check "dry run deletes the draft" "$(deleted "$L")" 1
L=$(run_apply publish 1); check "publish promotes the draft" "$(promoted "$L")" 1
L=$(run_apply publish 0); check "publish without draft fails" "$(grep -c 'exit=1' "$TMP/out")" 1
check "publish without draft promotes nothing" "$(grep -c PATCH "$L" || true)" 0
L=$(run_apply bogus 1); check "unknown decision fails" "$(grep -c 'exit=2' "$TMP/out")" 1
check "unknown decision promotes nothing" "$(promoted "$L")" 0

if (( fails )); then echo "$fails gate test(s) failed"; exit 1; fi
echo "qa release gate: all tests passed"
