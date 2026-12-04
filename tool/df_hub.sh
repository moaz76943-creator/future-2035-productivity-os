#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os

while true; do
  echo ""
  echo "=== DEEP FOCUS CONTROL HUB (df) ==="
  echo "1) تشغيل وكيل Claude (يقرأ القواعد تلقائياً)"
  echo "2) تشغيل وكيل Gemini (يقرأ القواعد تلقائياً)"
  echo "3) إضافة قاعدة جديدة لكل الوكلاء (AGENTS/CLAUDE/GEMINI)"
  echo "4) تعديل إعدادات الفحص بسرعة (tool/config.env)"
  echo "5) فحص سريع للمشروع الآن (fast_check)"
  echo "6) حالة الوكلاء والسحابة (agents_status)"
  echo "7) سحب آخر خطأ من السحابة (last_error)"
  echo "8) حفظ ورفع التعديلات إلى claude-dev"
  echo "9) إطلاق نسخة المتجر (release)"
  echo "0) خروج"
  printf "اختر رقماً: "
  read -r choice
  case "$choice" in
    1) git checkout claude-dev && claude ;;
    2) git checkout claude-dev && gemini ;;
    3)
      printf "اكتب القاعدة الجديدة في سطر واحد: "
      read -r new_rule
      if [ -n "$new_rule" ]; then
        for doc in AGENTS.md CLAUDE.md GEMINI.md; do
          echo "- $new_rule" >> "$doc"
        done
        echo "تمت إضافة القاعدة ومزامنتها في الملفات الثلاثة."
      fi ;;
    4)
      echo "--- الإعدادات الحالية (tool/config.env) ---"
      cat tool/config.env
      echo "-------------------------------------------"
      echo "a) تبديل فحص الصور المرجعية (auto / always / off)"
      echo "b) تبديل قفل الواجهة الفاتحة (1 / 0)"
      echo "c) تبديل بوابة انتظار CI قبل الإصدار (1 / 0)"
      printf "اختر حرفاً أو Enter للرجوع: "
      read -r sub
      case "$sub" in
        a)
          printf "أدخل القيمة (auto / always / off): "
          read -r val
          sed -i "s/^RUN_GOLDENS=.*/RUN_GOLDENS=$val/" tool/config.env ;;
        b)
          printf "أدخل القيمة (1 للتفعيل / 0 للإيقاف): "
          read -r val
          sed -i "s/^BLOCK_DARK_THEME=.*/BLOCK_DARK_THEME=$val/" tool/config.env ;;
        c)
          printf "أدخل القيمة (1 للتفعيل / 0 للإيقاف): "
          read -r val
          sed -i "s/^REQUIRE_GREEN_CI=.*/REQUIRE_GREEN_CI=$val/" tool/config.env ;;
      esac
      cat tool/config.env ;;
    5) bash tool/fast_check.sh ;;
    6) bash tool/agents_status.sh ;;
    7) bash tool/last_error.sh ;;
    8)
      git add -A
      printf "وصف التعديل (أو Enter للافتراضي): "
      read -r msg
      git commit -m "${msg:-chore: update project files}"
      git push origin claude-dev ;;
    9) bash tool/release.sh ;;
    0) exit 0 ;;
    *) echo "خيار غير صحيح" ;;
  esac
done
