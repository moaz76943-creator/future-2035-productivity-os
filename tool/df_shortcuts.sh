# >>> DEEPFOCUS_COMFORT_SUITE >>>
alias dfgem='python3 ~/projects/future-2035-productivity-os/tool/gemini_radar.py list'
alias dfgemall='python3 ~/projects/future-2035-productivity-os/tool/gemini_radar.py scan'
alias dfgemtest='python3 ~/projects/future-2035-productivity-os/tool/gemini_radar.py test'
alias dfgemlatest='python3 ~/projects/future-2035-productivity-os/tool/gemini_radar.py auto latest'
alias dfbest='python3 ~/projects/future-2035-productivity-os/tool/gemini_radar.py auto best'

dfprovider() {
  case "${1:-}" in
    gemini) dfgemlatest ;;
    groq) dfmodel groq llama-3.3-70b-versatile ;;
    deepseek) dfmodel deepseek deepseek-chat ;;
    openrouter) dfmodel openrouter anthropic/claude-sonnet-4 ;;
    *)
      grep -E '^(DEFAULT_AGENT|API_PROVIDER|ACTIVE_MODEL)=' ~/projects/future-2035-productivity-os/tool/config.env
      echo "Usage: dfprovider <gemini|groq|deepseek|openrouter>"
      ;;
  esac
}

dfgo() {
  [ -z "$*" ] && { echo 'Usage: dfgo "وصف المهمة"'; return 1; }
  dfsmart "$*" && cd ~/projects/future-2035-productivity-os && git add -A && git commit -m "feat: automated update" && git push origin claude-dev && gh workflow run "Android APK CI" --ref claude-dev && echo "SHIPPED_AND_BUILDING"
}

dfgetapk() {
  rm -rf ~/df_builds/* /sdcard/Download/DeepFocus*.apk
  cd ~/projects/future-2035-productivity-os
  rid=$(gh run list --branch claude-dev --workflow "Android APK CI" --limit 1 --json databaseId --jq ".[0].databaseId // empty")
  [ -n "$rid" ] && gh run watch "$rid"
  mkdir -p ~/df_builds/latest && gh run download "$rid" -D ~/df_builds/latest
  apk=$(find ~/df_builds/latest -name "*.apk" | head -n 1)
  [ -n "$apk" ] && cp "$apk" /sdcard/Download/DeepFocus-latest.apk && termux-open /sdcard/Download/DeepFocus-latest.apk
}

dfmenu() {
  echo "=== لوحة Deep Focus السريعة ==="
  echo "1) dfgem       - عرض نماذج Gemini الحية [FREE / PAID]"
  echo "2) dfgemall    - فحص كل النماذج المجانية القوية دفعة واحدة"
  echo "3) dfgemlatest - الترقية التلقائية لأحدث نموذج مجاني يعمل"
  echo "4) dfprovider  - التبديل بين Gemini / Groq / DeepSeek / OpenRouter"
  echo "5) dfgetapk    - مسح القديم وتنزيل وتثبيت أحدث APK"
  echo "6) dfui        - فحص الواجهات البصري (RTL + Light UI)"
  echo "7) dfstatus    - حالة المستودع وتشغيلات GitHub"
  printf "اختر رقماً: "
  read -r ch
  case "$ch" in
    1) dfgem ;;
    2) dfgemall ;;
    3) dfgemlatest ;;
    4) dfprovider ;;
    5) dfgetapk ;;
    6) dfui ;;
    7) dfstatus ;;
    *) echo "إلغاء" ;;
  esac
}
# <<< DEEPFOCUS_COMFORT_SUITE <<<

# >>> DEEPFOCUS_IMAGE_LAYERS >>>
alias dfimgmodels='python3 ~/projects/future-2035-productivity-os/tool/gemini_radar.py images'
dfimg() {
  local prompt="$1"; local out="${2:-assets/images/generated/asset.webp}"
  [ -z "$prompt" ] && { echo 'Usage: dfimg "وصف الصورة" [assets/images/path.webp]'; return 1; }
  cd ~/projects/future-2035-productivity-os && python3 tool/gen_image.py "$prompt" --layer icon --out "$out"
}
dfimgcut() {
  local prompt="$1"; local out="${2:-assets/images/generated/cutout.webp}"
  [ -z "$prompt" ] && { echo 'Usage: dfimgcut "وصف العنصر المعزول" [assets/images/path.webp]'; return 1; }
  cd ~/projects/future-2035-productivity-os && python3 tool/gen_image.py "$prompt" --layer cutout --out "$out"
}
dfimgbg() {
  local prompt="$1"; local out="${2:-assets/images/generated/bg.webp}"
  [ -z "$prompt" ] && { echo 'Usage: dfimgbg "وصف الخلفية المضيئة" [assets/images/path.webp]'; return 1; }
  cd ~/projects/future-2035-productivity-os && python3 tool/gen_image.py "$prompt" --layer bg --ratio 9:16 --out "$out"
}
# <<< DEEPFOCUS_IMAGE_LAYERS <<<
