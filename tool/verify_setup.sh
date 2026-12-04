#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os

echo "=== VERIFYING ALL TOOLS, HOOKS & AGENTS ==="

scripts=(
  tool/fast_check.sh
  tool/deep_audit.sh
  tool/last_error.sh
  tool/release.sh
  tool/agents_status.sh
  tool/run_agent.sh
  tool/auto_fix.sh
  tool/split_info.sh
  tool/df_hub.sh
  tool/verify_setup.sh
)
for s in "${scripts[@]}"; do
  [ -x "$s" ] || { echo "[FAIL] Missing or not executable: $s"; exit 1; }
done
echo "[OK] All 10 control scripts executable"

docs=(
  AGENTS.md
  CLAUDE.md
  GEMINI.md
  docs/templates/AI_TEMPLATES.md
  tool/config.env
)
for d in "${docs[@]}"; do
  [ -s "$d" ] || { echo "[FAIL] Missing doc: $d"; exit 1; }
done
echo "[OK] All 5 agent constitutions & config synced"

hp=$(git config core.hooksPath || echo "")
[ "$hp" = ".githooks" ] && [ -x ".githooks/pre-commit" ] || {
  echo "[FAIL] pre-commit hook not active"
  exit 1
}
echo "[OK] Git pre-commit guardrail active"

for a in df dfclaude dfgemini dffix dfaudit dfsplit dfwake dfpush dfsync dfstatus; do
  grep -q "alias $a=" ~/.bashrc || { echo "[FAIL] Missing alias: $a"; exit 1; }
done
echo "[OK] All Termux shortcuts registered in ~/.bashrc"

bash tool/deep_audit.sh
echo "=== 100% VERIFIED & OPERATIONAL ==="
