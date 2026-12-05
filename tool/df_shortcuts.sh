unalias dfcheck dfdoctor dfprovider dfsave dfwatch dfundo dfgo dfgetapk dfmenu dfimg dfimgcut dfimgbg 2>/dev/null || true
dfcheck() {
  cd ~/projects/future-2035-productivity-os && bash tool/check_all.sh
}
unalias dfdoctor dfprovider dfsave dfwatch dfundo dfgo dfgetapk dfmenu dfimg dfimgcut dfimgbg 2>/dev/null || true
# >>> DEEPFOCUS_COMFORT_SUITE >>>
alias dfgem='python3 ~/projects/future-2035-productivity-os/tool/gemini_radar.py list'
alias dfgemall='python3 ~/projects/future-2035-productivity-os/tool/gemini_radar.py scan'
alias dfgemtest='python3 ~/projects/future-2035-productivity-os/tool/gemini_radar.py test'
alias dfgemlatest='python3 ~/projects/future-2035-productivity-os/tool/gemini_radar.py auto latest'
alias dfbest='python3 ~/projects/future-2035-productivity-os/tool/gemini_radar.py auto best'
alias dfkeys='python3 ~/projects/future-2035-productivity-os/tool/gemini_radar.py keys'

dfdoctor() {
  cd ~/projects/future-2035-productivity-os
  python3 tool/gemini_radar.py doctor
  dfui | tail -n 1
  dfstatus
}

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

dfsave() {
  cd ~/projects/future-2035-productivity-os || return 1
  dfcheck || return 1
  git add -A
  if git diff --cached | grep -Eq '(AIza[0-9A-Za-z_-]{30,}|sk-[A-Za-z0-9]{20,}|gsk_[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})'; then
    echo "BLOCKED: Secret key detected in staged changes! Unstaging..."
    git reset HEAD >/dev/null
    return 1
  fi
  git diff --cached --quiet || git commit -m "${*:-chore: update}"
  git pull --rebase --autostash origin claude-dev && git push origin claude-dev && echo "SAVED_AND_PUSHED_OK"
}
dfwatch() {
  cd ~/projects/future-2035-productivity-os
  rid=$(gh run list --branch claude-dev --limit 1 --json databaseId --jq ".[0].databaseId // empty")
  [ -z "$rid" ] && { echo "No active run found"; return 1; }
  gh run watch "$rid"
  command -v termux-vibrate >/dev/null 2>&1 && termux-vibrate -d 400 || true
  command -v termux-toast >/dev/null 2>&1 && termux-toast "Deep Focus CI Finished" || true
}

dfundo() {
  cd ~/projects/future-2035-productivity-os && git reset --hard df-before-agent && git clean -fd && echo "REVERTED_TO_SAFE_TAG"
}

dfgo() {
  [ -z "$*" ] && { echo 'Usage: dfgo "وصف المهمة"'; return 1; }
  dfsmart "$*" && dfsave "feat: $*" && gh workflow run "Android APK CI" --ref claude-dev && echo "SHIPPED_AND_BUILDING"
}

dfgetapk() {
  rm -rf ~/df_builds/* /sdcard/Download/DeepFocus*.apk
  cd ~/projects/future-2035-productivity-os
  for st in in_progress queued; do
    active_rid=$(gh run list --branch claude-dev --workflow "Android APK CI" --status "$st" --limit 1 --json databaseId --jq ".[0].databaseId // empty")
    [ -n "$active_rid" ] && gh run watch "$active_rid"
  done
  info=$(gh run list --branch claude-dev --workflow "Android APK CI" --status success --limit 1 --json databaseId,headSha,createdAt,displayTitle --jq '.[0] | "\(.databaseId)|\(.headSha[0:7])|\(.createdAt)|\(.displayTitle)"')
  rid="${info%%|*}"; rest="${info#*|}"
  sha="${rest%%|*}"; rest2="${rest#*|}"
  cdate="${rest2%%|*}"; title="${rest2#*|}"
  [ -z "$rid" ] && { echo "No successful APK build found"; return 1; }
  echo "=== DOWNLOADING APK: commit=$sha | date=$cdate | $title ==="
  mkdir -p ~/df_builds/latest && gh run download "$rid" -D ~/df_builds/latest
  apk=$(find ~/df_builds/latest -name "*.apk" | head -n 1)
  [ -z "$apk" ] && { echo "APK file not found in artifact"; return 1; }
  out="/sdcard/Download/DeepFocus-${sha}.apk"
  cp "$apk" "$out" && ls -lh "$out" && termux-open "$out"
}
dfmenu() {
  echo "=== لوحة Deep Focus السريعة ==="
  echo "1) dfdoctor    - فحص صحة النظام والنماذج والمفاتيح والواجهات"
  echo "2) dfkeys      - فحص جميع مفاتيح API وتقديم المتاح تلقائياً"
  echo "3) dfgemall    - فحص كل النماذج المجانية القوية دفعة واحدة"
  echo "4) dfgemlatest - الترقية التلقائية لأحدث نموذج مجاني يعمل"
  echo "5) dfprovider  - التبديل بين Gemini / Groq / DeepSeek / OpenRouter"
  echo "6) dfsave      - فحص + مزامنة + رفع آمن لـ claude-dev"
  echo "7) dfwatch     - مراقبة بناء GitHub مع تنبيه اهتزاز عند الانتهاء"
  echo "8) dfgetapk    - مسح القديم وتنزيل وتثبيت أحدث APK"
  echo "9) dfundo      - تراجع فوري وآمن عن آخر تعديل للوكيل"
  printf "اختر رقماً: "
  read -r ch
  case "$ch" in
    1) dfdoctor ;;
    2) dfkeys ;;
    3) dfgemall ;;
    4) dfgemlatest ;;
    5) dfprovider ;;
    6) dfsave ;;
    7) dfwatch ;;
    8) dfgetapk ;;
    9) dfundo ;;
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
alias dfmedia="python3 ~/projects/future-2035-productivity-os/tool/ai/packs/vocab_media_worker.py"
