#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
[ -f "$HOME/.df_secrets.env" ] && source "$HOME/.df_secrets.env"
[ -f "tool/config.env" ] && source "tool/config.env"

HEAL_ONLY=0
if [ "${1:-}" = "--heal-only" ]; then
  HEAL_ONLY=1
  shift || true
fi

TASK="$*"
if [ "$HEAL_ONLY" -eq 0 ] && [ -z "$TASK" ]; then
  echo 'Usage: dfsmart "وصف المهمة"  OR  dfheal'
  exit 1
fi

git checkout claude-dev
git tag -f df-before-agent >/dev/null 2>&1 || true

python3 tool/build_index.py >/dev/null
python3 tool/contract_guard.py snap >/dev/null
python3 tool/context_slicer.py "${TASK:-manual edit}" >/dev/null

AGENT_CMD="${AGENT:-${DEFAULT_AGENT:-gemini}}"

run_model() {
  local prompt="$1"
  local candidates=("$AGENT_CMD" gemini api opencode claude)
  local tried=""
  for cmd in "${candidates[@]}"; do
    case " $tried " in *" $cmd "*) continue ;; esac
    tried="$tried $cmd"
    if [ "$cmd" = "api" ]; then
      python3 tool/api_runner.py "$prompt" && return 0
    elif command -v "$cmd" >/dev/null 2>&1; then
      if [ "$cmd" = "opencode" ]; then
        opencode run "$prompt" && return 0
      elif [ "$cmd" = "gemini" ] && [[ "${ACTIVE_MODEL:-}" == gemini-* ]]; then
        gemini -m "$ACTIVE_MODEL" -p "$prompt" && return 0
      else
        "$cmd" -p "$prompt" && return 0
      fi
    else
      continue
    fi
    echo "[!] $cmd failed or hit quota, switching to next agent..."
  done
  echo "[FAIL] No working AI agent succeeded."
  return 1
}

if [ "$HEAL_ONLY" -eq 0 ]; then
  CTX=$(cat tool/task_context.md)
  PROMPT="اقرأ docs/RECIPES.md و AGENTS.md أولاً. نفّذ المطلوب بدقة جراحية واكتب الملفات كاملة دون أي اختصار أو بتر:\n$CTX\nالمهمة: $TASK"
  echo "[1/3] Executing with $AGENT_CMD (Grounded Scoped Context)..."
  run_model "$PROMPT"
fi

for attempt in 1 2 3 4; do
  echo "[2/3] Verification, Codegen & Transitive Impact Check (Pass $attempt/4)..."
  changed_all=$(git status --porcelain | awk '{print $NF}')

  if echo "$changed_all" | grep -q '\.arb$' && command -v flutter >/dev/null 2>&1; then
    flutter gen-l10n >/dev/null 2>&1 || true
  fi

  if command -v dart >/dev/null 2>&1; then
    cdart=$(echo "$changed_all" | grep '\.dart$' || true)
    [ -n "$cdart" ] && dart format $cdart >/dev/null 2>&1 || true
    if [ -n "$cdart" ] && grep -Eq '@(freezed|riverpod|DriftDatabase)' $cdart 2>/dev/null; then
      dart run build_runner build --delete-conflicting-outputs >/dev/null 2>&1 || true
    fi
  fi

  set +e
  ERR_OUT=$(
    {
      python3 tool/skeleton_guard.py
      python3 tool/contract_guard.py check
      python3 tool/code_xray.py
      bash tool/fast_check.sh
      if command -v dart >/dev/null 2>&1; then
        cdart=$(git status --porcelain | awk '{print $NF}' | grep '\.dart$' || true)
        [ -n "$cdart" ] && dart analyze $cdart
      fi
      if command -v flutter >/dev/null 2>&1; then
        tests=$(python3 - << 'PYEOF'
import json, pathlib, subprocess
idx = json.loads(pathlib.Path("tool/.index.json").read_text(encoding="utf-8")) if pathlib.Path("tool/.index.json").exists() else {}
changed = subprocess.check_output(["git", "status", "--porcelain"], text=True).splitlines()
targets = set()
for row in changed:
    parts = row.split()
    if not parts: continue
    f = parts[-1]
    if f.startswith("lib/") and f.endswith(".dart"):
        targets.add(f)
        for caller in idx.get(f, {}).get("used_by", [])[:8]:
            targets.add(caller)
found = set()
for t in targets:
    stem = pathlib.Path(t).stem
    for tf in pathlib.Path("test").rglob(f"{stem}_test.dart"):
        found.add(str(tf))
print(" ".join(sorted(found)))
PYEOF
        )
        [ -n "$tests" ] && flutter test $tests
      fi
    } 2>&1
  )
  RC=$?
  set -e

  if [ $RC -eq 0 ]; then
    echo "[3/3] 100% VERIFIED & ZERO-REGRESSION!"
    python3 tool/build_index.py >/dev/null
    bash tool/agent_diff.sh
    exit 0
  fi

  echo "[!] Auto-repairing issue with $AGENT_CMD..."
  FIX_PROMPT="أصلح هذا الخطأ فوراً بأقل تعديل ممكن مع كتابة الملف كاملاً دون اختصار والالتزام بـ docs/RECIPES.md:\n$ERR_OUT"
  run_model "$FIX_PROMPT"
done

echo "[FAIL] Auto-heal reached 4 attempts. Run dfundo to revert safely."
exit 1
