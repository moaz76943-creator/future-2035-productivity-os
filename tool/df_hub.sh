#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os

case "${1:-}" in
  audit) bash tool/deep_audit.sh; exit 0 ;;
  check) bash tool/fast_check.sh; exit 0 ;;
  err) bash tool/last_error.sh "${2:-}"; exit 0 ;;
  fix) bash tool/auto_fix.sh "${2:-}"; exit 0 ;;
  rel) bash tool/release.sh "${2:-}"; exit 0 ;;
  status) bash tool/agents_status.sh; exit 0 ;;
esac

while true; do
  echo ""
  echo "=== DEEP FOCUS MASTER HUB (df) ==="
  echo "1) تشغيل Claude (مع الحماية والفحص التلقائي)"
  echo "2) تشغيل Gemini (مع الحماية والفحص التلقائي)"
  echo "3) إصلاح آخر خطأ في GitHub تلقائياً بالوكيل (auto_fix)"
  echo "4) إضافة قاعدة موحدة لكل الوكلاء (AGENTS/CLAUDE/GEMINI)"
  echo "5) تعديل إعدادات الفحص (config.env)"
  echo "6) فحص سريع (fast_check)"
  echo "7) فحص عميق 14 نقطة (deep_audit)"
  echo "8) حالة الوكلاء والسحابة (agents_status)"
  echo "9) مراقبة حية لآخر بناء + سحب الخطأ إن فشل"
  echo "10) تحميل آخر APK إلى Download في الهاتف"
  echo "11) تراجع فوري عن آخر شغل للوكيل (undo)"
  echo "12) حفظ ورفع التعديلات إلى claude-dev"
  echo "13) إطلاق نسخة المتجر (release)"
  echo "14) حالة بناء نسخة المتجر (release/play-store)"
  echo "0) خروج"
  printf "اختر رقماً: "
  read -r c
  case "$c" in
    1) bash tool/run_agent.sh claude ;;
    2) bash tool/run_agent.sh gemini ;;
    3) bash tool/auto_fix.sh ;;
    4)
      printf "اكتب القاعدة الجديدة: "
      read -r r
      if [ -n "$r" ]; then
        for d in AGENTS.md CLAUDE.md GEMINI.md; do echo "- $r" >> "$d"; done
        echo "تم التحديث في الملفات الثلاثة."
      fi ;;
    5)
      cat tool/config.env
      echo "a) goldens | b) dark_block | c) ci_gate"
      printf "اختر: "; read -r s
      case "$s" in
        a) printf "auto/always/off: "; read -r v; sed -i "s/^RUN_GOLDENS=.*/RUN_GOLDENS=$v/" tool/config.env ;;
        b) printf "1/0: "; read -r v; sed -i "s/^BLOCK_DARK_THEME=.*/BLOCK_DARK_THEME=$v/" tool/config.env ;;
        c) printf "1/0: "; read -r v; sed -i "s/^REQUIRE_GREEN_CI=.*/REQUIRE_GREEN_CI=$v/" tool/config.env ;;
      esac ;;
    6) bash tool/fast_check.sh ;;
    7) bash tool/deep_audit.sh ;;
    8) bash tool/agents_status.sh ;;
    9)
      rid=$(gh run list --limit 1 --json databaseId --jq '.[0].databaseId // empty')
      [ -n "$rid" ] && (gh run watch "$rid" || bash tool/last_error.sh "$rid") ;;
    10)
      mkdir -p ~/df_builds
      rm -rf ~/df_builds/latest_apk
      rid=$(gh run list --branch claude-dev --workflow "Android APK CI" --status success --limit 1 --json databaseId --jq '.[0].databaseId // empty')
      if [ -n "$rid" ]; then
        gh run download "$rid" -D ~/df_builds/latest_apk
        apk=$(find ~/df_builds/latest_apk -name "*.apk" | head -n 1)
        echo "APK: $apk"
        if [ -n "$apk" ] && [ -d "/sdcard/Download" ]; then
          cp "$apk" /sdcard/Download/DeepFocus-latest.apk
          echo "Copied to /sdcard/Download/DeepFocus-latest.apk"
        fi
      else
        echo "لا يوجد APK ناجح متاح حالياً."
      fi ;;
    11)
      git stash push -u -m "undo-$(date +%H%M%S)"
      git reset --hard df-before-agent 2>/dev/null || true
      echo "تم التراجع بأمان." ;;
    12)
      bash tool/deep_audit.sh
      git add -A
      printf "وصف التعديل: "; read -r m
      git commit -m "${m:-chore: update project}"
      git push origin claude-dev ;;
    13) bash tool/release.sh ;;
    14) gh run list --branch release/play-store --limit 3 ;;
    0) exit 0 ;;
    *) echo "خيار غير صحيح" ;;
  esac
done
