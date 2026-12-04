#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os

while true; do
  echo ""
  echo "=== DEEP FOCUS SUPER HUB (df) ==="
  echo "1) تشغيل وكيل Claude"
  echo "2) تشغيل وكيل Gemini"
  echo "3) إضافة قاعدة موحدة لكل الوكلاء"
  echo "4) تعديل إعدادات الفحص (config.env)"
  echo "5) فحص سريع (fast_check)"
  echo "6) فحص عميق 10 نقاط (deep_audit)"
  echo "7) حالة الوكلاء محلياً وسحابياً"
  echo "8) مراقبة حية لآخر بناء + كشف الخطأ تلقائياً"
  echo "9) سحب آخر خطأ من السحابة (last_error)"
  echo "10) تحميل آخر APK ناجح للهاتف (~/df_builds)"
  echo "11) حفظ ورفع التعديلات إلى claude-dev"
  echo "12) إطلاق نسخة المتجر (release)"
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
        echo "تمت الإضافة في الملفات الثلاثة."
      fi ;;
    4)
      cat tool/config.env
      echo "a) goldens (auto/always/off) | b) dark_block (1/0) | c) ci_gate (1/0)"
      printf "اختر حرفاً: "
      read -r sub
      case "$sub" in
        a) printf "القيمة: "; read -r v; sed -i "s/^RUN_GOLDENS=.*/RUN_GOLDENS=$v/" tool/config.env ;;
        b) printf "القيمة: "; read -r v; sed -i "s/^BLOCK_DARK_THEME=.*/BLOCK_DARK_THEME=$v/" tool/config.env ;;
        c) printf "القيمة: "; read -r v; sed -i "s/^REQUIRE_GREEN_CI=.*/REQUIRE_GREEN_CI=$v/" tool/config.env ;;
      esac
      cat tool/config.env ;;
    5) bash tool/fast_check.sh ;;
    6) bash tool/deep_audit.sh ;;
    7) bash tool/agents_status.sh ;;
    8)
      rid=$(gh run list --limit 1 --json databaseId --jq '.[0].databaseId // empty')
      if [ -n "$rid" ]; then
        gh run watch "$rid" || bash tool/last_error.sh "$rid"
      fi ;;
    9) bash tool/last_error.sh ;;
    10)
      mkdir -p ~/df_builds
      rm -rf ~/df_builds/latest_apk
      rid=$(gh run list --branch claude-dev --workflow "Android APK CI" --status success --limit 1 --json databaseId --jq '.[0].databaseId // empty')
      if [ -n "$rid" ]; then
        gh run download "$rid" -D ~/df_builds/latest_apk
        find ~/df_builds/latest_apk -name "*.apk"
      else
        echo "لا يوجد APK ناجح متاح حالياً."
      fi ;;
    11)
      git add -A
      printf "وصف التعديل: "
      read -r msg
      git commit -m "${msg:-chore: update project}"
      git push origin claude-dev ;;
    12) bash tool/release.sh ;;
    0) exit 0 ;;
    *) echo "خيار غير صحيح" ;;
  esac
done
