#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
GOAL="$*"
[ -z "$GOAL" ] && { echo 'Usage: dfplan "وصف الميزة الكبيرة"'; exit 1; }
gemini -p "اقرأ AGENTS.md و docs/ui_map.txt. اكتب خطة تنفيذ مختصرة من 3 خطوات فقط في ملف tool/current_plan.md بحيث لا يتجاوز أي ملف 350 سطراً ويلتزم بالواجهة الفاتحة. الهدف: $GOAL"
cat tool/current_plan.md
