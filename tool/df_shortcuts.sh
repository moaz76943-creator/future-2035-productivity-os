unalias dfcheck dfdoctor dfprovider dfsave dfwatch dfundo dfgo dfgetapk dfmenu dfimg dfimgcut dfimgbg dfagents dfrunpacks dfmediastats dfghkey dfaddkey dffixui dfshipnow 2>/dev/null || true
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
  echo "1)  dfagents     - حالة كل الوكلاء السحابيين (الكلمات + الصور + الكود)"
  echo "2)  dfrunpacks   - تشغيل دورة كلمات + صور فوراً بالتوازي"
  echo "3)  dfmediastats - إحصائية الصور المولّدة والمفاهيم المستبعدة"
  echo "4)  dfdoctor     - فحص صحة النظام والنماذج والمفاتيح والواجهات"
  echo "5)  dfkeys       - فحص مفاتيح API وتقديم المتاح تلقائياً"
  echo "6)  dfgemall     - فحص كل النماذج المجانية القوية دفعة واحدة"
  echo "7)  dfgemlatest  - الترقية التلقائية لأحدث نموذج مجاني يعمل"
  echo "8)  dffixui      - إصلاح أخطاء وتحذيرات ui_xray آلياً"
  echo "9)  dfsave       - فحص + منع تسريب الأسرار + رفع آمن لـ claude-dev"
  echo "10) dfgetapk     - تنزيل وتثبيت أحدث APK"
  echo "11) dfshipnow    - فحص + رفع + تنزيل وتثبيت APK بضغطة واحدة"
  echo "12) dfundo       - تراجع فوري وآمن عن آخر تعديل للوكيل"
  printf "اختر رقماً: "
  read -r ch
  case "$ch" in
    1) dfagents ;;
    2) dfrunpacks ;;
    3) dfmediastats ;;
    4) dfdoctor ;;
    5) dfkeys ;;
    6) dfgemall ;;
    7) dfgemlatest ;;
    8) dffixui ;;
    9) dfsave ;;
    10) dfgetapk ;;
    11) dfshipnow ;;
    12) dfundo ;;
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

# >>> DEEPFOCUS_POWER_SHORTCUTS >>>
dfagents() {
  cd ~/projects/future-2035-productivity-os
  echo "=== LIVE CLOUD AGENTS STATUS ==="
  for wf in df-packs.yml df-vocab-media.yml df-ai-agents.yml df-queue-watchdog.yml; do
    line=$(gh run list --workflow "$wf" --limit 1 --json status,conclusion,createdAt,displayTitle --jq '.[0] | "\(.status)/\(.conclusion // "running") | \(.createdAt) | \(.displayTitle)"' 2>/dev/null)
    printf "  %-24s -> %s\n" "$wf" "${line:-no runs}"
  done
}

dfrunpacks() {
  cd ~/projects/future-2035-productivity-os
  (gh workflow run df-packs.yml || true) && (gh workflow run df-vocab-media.yml || true) && sleep 3 && dfagents
}

dfmediastats() {
  cd ~/projects/future-2035-productivity-os
  git fetch origin content-packs --depth=1 >/dev/null 2>&1 || true
  python3 - << 'PY'
import json, subprocess
def show(path):
    try:
        return subprocess.check_output(["git", "show", f"origin/content-packs:{path}"], stderr=subprocess.DEVNULL).decode("utf-8")
    except Exception:
        return ""
m_raw, p_raw = show("packs/media_manifest.json"), show("packs/media_policy.json")
items = json.loads(m_raw).get("items", {}) if m_raw else {}
blocked = json.loads(p_raw).get("rejected_concepts", []) if p_raw else []
recent = list(items.keys())[-5:]
print(f"=== CONTENT-PACKS MEDIA STATS ===")
print(f"  Audited WebP Assets : {len(items)}")
print(f"  Blocked Concepts    : {len(blocked)}")
print(f"  Latest 5 Concepts   : {', '.join(recent) if recent else 'none yet'}")
PY
}

dfghkey() {
  local name="$1"; local val="$2"
  [ -z "$name" ] || [ -z "$val" ] && { echo 'Usage: dfghkey <GEMINI_IMAGE_KEYS|GEMINI_API_KEYS> "KEY1,KEY2"'; return 1; }
  cd ~/projects/future-2035-productivity-os && printf "%s" "$val" | gh secret set "$name" && echo "GITHUB_SECRET_UPDATED: $name"
}

dfaddkey() {
  local k="$1"
  [ -z "$k" ] && { echo 'Usage: dfaddkey "AIza..."'; return 1; }
  python3 - "$k" << 'PY'
import re, sys
from pathlib import Path
new_k = sys.argv[1].strip()
if not (new_k.isascii() and re.match(r"^AIza[0-9A-Za-z_-]{30,}$", new_k)):
    print("INVALID_KEY_FORMAT"); sys.exit(1)
sec = Path.home() / ".df_secrets.env"
keys, lines = [], []
if sec.exists():
    for l in sec.read_text(encoding="utf-8", errors="ignore").splitlines():
        m = re.match(r"^\s*(?:export\s+)?(GEMINI_API_KEYS|GEMINI_API_KEY)\s*=\s*(.+)$", l)
        if m:
            for item in m.group(2).strip().strip('"').strip("'").split(","):
                item = item.strip()
                if item.isascii() and re.match(r"^AIza[0-9A-Za-z_-]{30,}$", item) and item not in keys:
                    keys.append(item)
        else:
            lines.append(l)
if new_k not in keys:
    keys.append(new_k)
lines.append(f'export GEMINI_API_KEYS="{",".join(keys)}"')
lines.append(f'export GEMINI_API_KEY="{keys[0]}"')
sec.write_text("
".join(lines).strip() + "
", encoding="utf-8")
print(f"LOCAL_KEY_SAVED (total={len(keys)})")
PY
  source ~/.df_secrets.env && dfkeys
}

dffixui() {
  cd ~/projects/future-2035-productivity-os || return 1
  dfui | tee "$TMPDIR/ui_issues.txt"
  grep -Eq "^(ERROR|WARN)" "$TMPDIR/ui_issues.txt" || { echo "UI_ALREADY_CLEAN_0_ISSUES"; return 0; }
  dfsmart "أصلح جميع أخطاء وتحذيرات ui_xray التالية مع الالتزام الصارم بـ Light Futuristic UI (استبدال الألوان الداكنة بألوان فاتحة من Theme.of(context).colorScheme) و RTL (EdgeInsetsDirectional / AlignmentDirectional) وتغليف bare Text داخل Row بـ Expanded أو Flexible وبقاء كل ملف تحت 400 سطر:
$(cat "$TMPDIR/ui_issues.txt")"
}

dfshipnow() {
  dfsave "${*:-feat: update}" && dfgetapk
}
# <<< DEEPFOCUS_POWER_SHORTCUTS <<<
