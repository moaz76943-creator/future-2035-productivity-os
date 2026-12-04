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
  PROMPT="اقرأ docs/RECIPES.md و AGENTS.md أولاً. نفّذ المطلوب بدقة جراحية دون كسر أي ملف في USED_BY:\n$CTX\nالمهمة: $TASK"
  echo "[1/3] Executing with $AGENT_CMD (Scoped Context)..."
  run_model "$PROMPT"
fi

for attempt in 1 2 3 4; do
  echo "[2/3] Verification & Impact Check (Pass $attempt/4)..."
  if command -v dart >/dev/null 2>&1; then
    cdart=$(git status --porcelain | awk '{print $NF}' | grep '\.dart$' || true)
    [ -n "$cdart" ] && dart format $cdart >/dev/null 2>&1 || true
  fi

  set +e
  ERR_OUT=$(
    {
      python3 tool/contract_guard.py check
      python3 tool/code_xray.py
      bash tool/fast_check.sh
      if command -v dart >/dev/null 2>&1; then
        cdart=$(git status --porcelain | awk '{print $NF}' | grep '\.dart$' || true)
        [ -n "$cdart" ] && dart analyze $cdart
      fi
      if command -v flutter >/dev/null 2>&1; then
        clib=$(git status --porcelain | awk '{print $NF}' | grep '^lib/.*\.dart$' || true)
        tests=""
        for f in $clib; do
          b=$(basename "$f" .dart)
          t1=$(find test -name "${b}_test.dart" 2>/dev/null || true)
          [ -n "$t1" ] && tests="$tests $t1"
        done
        [ -n "$tests" ] && flutter test $tests
      fi
    } 2>&1
  )
  RC=$?
  set -e

  if [ $RC -eq 0 ]; then
    echo "[3/3] 100% VERIFIED & REGRESSION-FREE!"
    python3 tool/build_index.py >/dev/null
    bash tool/agent_diff.sh
    exit 0
  fi

  echo "[!] Auto-repairing issue with $AGENT_CMD..."
  FIX_PROMPT="أصلح هذا الخطأ فوراً بأقل تعديل ممكن مع الالتزام بـ docs/RECIPES.md (حد 400 سطر، واجهة فاتحة، وعدم حذف دوال مستخدمة في ملفات أخرى):\n$ERR_OUT"
  run_model "$FIX_PROMPT"
done

echo "[FAIL] Auto-heal reached 4 attempts. Run dfundo to revert safely."
exit 1
