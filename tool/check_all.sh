#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

for d in "$HOME/flutter/bin" "$HOME/development/flutter/bin" "/data/data/com.termux/files/home/flutter/bin"; do
  if [ -x "$d/flutter" ]; then
    export PATH="$d:$PATH"
    break
  fi
done

if [ -f "tool/check_file_size.py" ]; then
  python3 tool/check_file_size.py
fi

if [ -f "tool/gen_ui_map.py" ]; then
  python3 tool/gen_ui_map.py  # self-updating map: never blocks
fi

if [ -f "tool/check_parts.py" ]; then
  python3 tool/check_parts.py
fi

if [ -f "tool/check_undefined_receivers.py" ]; then
  python3 tool/check_undefined_receivers.py
fi

if command -v flutter >/dev/null 2>&1; then
  flutter gen-l10n
fi

if [ -f "tool/gen_l10n_custom.py" ]; then
  python3 tool/gen_l10n_custom.py
fi

if [ -f "tool/check_custom_l10n.py" ]; then
  python3 tool/check_custom_l10n.py
fi

if [ -f "tool/check_l10n.py" ]; then
  python3 tool/check_l10n.py
fi

if [ -f "tool/l10n_periodic/review.py" ]; then
  python3 tool/l10n_periodic/review.py >/dev/null
fi

if [ -f "tool/check_assets.py" ]; then
  python3 tool/check_assets.py
fi

if [ -f "tool/check_project_guardrails.py" ]; then
  python3 tool/check_project_guardrails.py
fi

if [ -f "tool/check_data_safety.py" ]; then
  python3 tool/check_data_safety.py
fi

if [ -f "tool/check_vocab_rules.py" ]; then
  python3 tool/check_vocab_rules.py
fi

if [ -f "tool/check_exercise_grading.py" ]; then
  python3 tool/check_exercise_grading.py
fi

if [ -f "tool/check_release_build_flags.py" ]; then
  python3 tool/check_release_build_flags.py
fi

echo "ALL_GUARDRAILS_PASSED"
