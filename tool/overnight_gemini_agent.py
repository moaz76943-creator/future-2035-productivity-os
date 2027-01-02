import csv, glob, io, json, os, re, subprocess, sys, time, urllib.error, urllib.request
from datetime import datetime

API_KEY = os.environ.get("GEMINI_API_KEY", "").strip()
LOG_FILE = "packs/auto_batches/overnight.log"
DONE_FILE = "packs/auto_batches/done_batches.txt"
FIELDS = ["lang", "id", "lvl", "pos", "main", "sub", "ar", "target", "pron"]
EXCLUDED = {"he", "iw", "syr"}

BATCHES = [
    ("01_de_nouns_articles", "A1-A2", "packs/auto_batches/batch_01_de_nouns.csv", "120 اسماً ألمانياً (de) أساسياً يومياً مع أداة التعريف الدقيقة (der / die / das) قبل الاسم في خانة target مثل: der Bahnhof, die Milch, das Wasser"),
    ("02_tier1_core_1", "A1", "packs/auto_batches/batch_02_tier1_core.csv", "160 صفاً للمستوى 1 (التحيات، المجاملة، الطعام والشراب) للغات de,en,es,fr,it,pt-BR,nl"),
    ("03_tier1_core_2", "A1", "packs/auto_batches/batch_03_tier1_daily.csv", "160 صفاً للمستوى 1 (الأسئلة، الأرقام والوقت، الصحة والجسم، أجهزة المنزل) للغات de,en,es,fr,it,pt-BR,nl"),
    ("04_tier2_home", "A2", "packs/auto_batches/batch_04_tier2_home.csv", "160 صفاً للمستوى 2 (الألوان، الغرف والأثاث، الملابس) للغات de,en,es,fr,it,pt-BR,nl"),
    ("05_tier2_city", "A2", "packs/auto_batches/batch_05_tier2_city.csv", "160 صفاً للمستوى 2 (التسوق والمال، المواصلات والاتجاهات) للغات de,en,es,fr,it,pt-BR,nl"),
    ("06_tier2_social", "A2", "packs/auto_batches/batch_06_tier2_social.csv", "160 صفاً للمستوى 2 (العائلة والناس، الطقس والطبيعة) للغات de,en,es,fr,it,pt-BR,nl"),
    ("07_tier3_study_work", "B1", "packs/auto_batches/batch_07_tier3_study.csv", "160 صفاً للمستوى 3 (أفعال الدراسة، المدرسة والتعلم، المكتب والمهن) للغات de,en,es,fr,it,pt-BR,nl"),
    ("08_tier3_travel", "B1", "packs/auto_batches/batch_08_tier3_travel.csv", "160 صفاً للمستوى 3 (الفندق والمطار، المشاعر والصفات) للغات de,en,es,fr,it,pt-BR,nl"),
    ("09_tier4_tech_world", "B2", "packs/auto_batches/batch_09_tier4_tech.csv", "140 صفاً للمستوى 4 (الدول والأماكن، التكنولوجيا والأدوات) للغات de,en,es,fr,it,pt-BR,nl"),
    ("10_tier4_academic", "B2", "packs/auto_batches/batch_10_tier4_academic.csv", "140 صفاً للمستوى 4 (الهوايات والرياضة، المفاهيم الأكاديمية) للغات de,en,es,fr,it,pt-BR,nl"),
]

def log(msg):
    line = f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] {msg}"
    print(line, flush=True)
    with open(LOG_FILE, "a", encoding="utf-8") as f:
        f.write(line + "\n")

def pick_model():
    url = "https://generativelanguage.googleapis.com/v1beta/models"
    req = urllib.request.Request(url)
    req.add_unredirected_header("x-goog-api-key", API_KEY)
    with urllib.request.urlopen(req, timeout=30) as response:
        data = json.loads(response.read().decode("utf-8"))
    models = [
        m["name"].replace("models/", "")
        for m in data.get("models", [])
        if "generateContent" in m.get("supportedGenerationMethods", [])
    ]
    for pref in ["gemini-4-hydrogen", "gemini-4-hydrogen", "gemini-4-hydrogen", "flash", "gemini"]:
        for m in models:
            if pref in m and not any(x in m for x in ("tts", "image", "lite", "vision")):
                return m
    return models[0] if models else None

def call_gemini(model, prompt, retries=5):
    url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
    payload = json.dumps({
        "contents": [{"parts": [{"text": prompt}]}],
        "generationConfig": {"temperature": 0.35, "maxOutputTokens": 8192},
    }).encode("utf-8")
    for attempt in range(1, retries + 1):
        req = urllib.request.Request(url, data=payload, headers={"Content-Type": "application/json"})
        req.add_unredirected_header("x-goog-api-key", API_KEY)
        try:
            with urllib.request.urlopen(req, timeout=120) as resp:
                data = json.loads(resp.read().decode("utf-8"))
                return data["candidates"][0]["content"]["parts"][0]["text"]
        except urllib.error.HTTPError as e:
            wait = 120 if e.code == 429 else 30 * attempt
            log(f"⚠️ HTTP {e.code} على {model} (محاولة {attempt}/{retries}) — انتظار {wait}ث")
            time.sleep(wait)
        except Exception as e:
            log(f"⚠️ خطأ شبكة: {e} (محاولة {attempt}/{retries}) — انتظار 30ث")
            time.sleep(30)
    return None

def load_seen():
    seen = set()
    patterns = ["master_*.csv", "packs/**/*.csv"]
    for pat in patterns:
        for p in glob.glob(pat, recursive=True):
            try:
                with open(p, encoding="utf-8", errors="replace") as f:
                    for r in csv.DictReader(f):
                        lg = (r.get("lang") or "").strip().lower()
                        tg = (r.get("target") or r.get("term") or "").strip().lower()
                        if lg and tg:
                            seen.add((lg, tg))
            except Exception:
                pass
    return seen

def parse_validate_save(raw_text, out_path, default_lvl, seen):
    text = re.sub(r"^```[a-zA-Z]*\n|\n```$", "", raw_text.strip(), flags=re.M).strip()
    rows = []
    for i, r in enumerate(csv.DictReader(io.StringIO(text)), 1):
        lang = (r.get("lang") or "").strip()
        target = (r.get("target") or "").strip()
        ar = (r.get("ar") or "").strip()
        pos = (r.get("pos") or "noun").strip().lower()
        lvl = (r.get("lvl") or default_lvl).strip()
        main = (r.get("main") or "core").strip()
        sub = (r.get("sub") or "general").strip()
        rid = (r.get("id") or f"{lang}_{i:04d}").strip()
        if not lang or not target or not ar or lang.lower() in EXCLUDED:
            continue
        if lang.lower() == "de" and pos == "noun":
            if not re.match(r"^(der|die|das)\s+[A-ZÄÖÜ]", target):
                continue
        key = (lang.lower(), target.lower())
        if key in seen:
            continue
        seen.add(key)
        rows.append({
            "lang": lang, "id": rid, "lvl": lvl, "pos": pos,
            "main": main, "sub": sub, "ar": ar, "target": target, "pron": ""
        })
    if not rows:
        return 0
    with open(out_path, "w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=FIELDS)
        w.writeheader()
        w.writerows(rows)
    return len(rows)

if not API_KEY:
    print("❌ GEMINI_API_KEY غير مضبوط!")
    sys.exit(1)

MODEL = "gemini-3-flash-preview"
if not MODEL:
    print("❌ لم يُعثر على أي نموذج متاح على هذا المفتاح!")
    sys.exit(1)

if "--test" in sys.argv:
    res = call_gemini(MODEL, "Reply with ONLY the word READY", retries=2)
    if res and "READY" in res.upper():
        print(f"✅ النموذج [{MODEL}] شغال 100%")
        sys.exit(0)
    print(f"❌ فشل اختبار النموذج [{MODEL}]")
    sys.exit(1)

os.makedirs("packs/auto_batches", exist_ok=True)
open(DONE_FILE, "a", encoding="utf-8").close()
done = set(open(DONE_FILE, encoding="utf-8").read().splitlines())
rules_md = open("packs/language_rules.json", encoding="utf-8").read()[:2500] if os.path.isfile("packs/language_rules.json") else ""

log(f"🚀 بدء التشغيل الليلي بالنموذج [{MODEL}] ({len(BATCHES)} دفعات)")

for bid, lvl, out_path, desc in BATCHES:
    if bid in done:
        log(f"⏭️ تخطي الدفعة المكتملة: {bid}")
        continue
    log(f"▶️ بدء الدفعة: {bid}")
    seen = load_seen()
    prompt = f"""أنت خبير لغوي. التزم بقواعد المشروع:
{rules_md}

المهمة ({bid}): ولّد {desc}.
أخرج CSV فقط بدون شرح أو markdown، بالترويسة ذات الـ 9 أعمدة حرفياً:
lang,id,lvl,pos,main,sub,ar,target,pron

شروط صارمة:
1. للألمانية (de): كل اسم (pos=noun) يجب أن يبدأ بأداة التعريف الدقيقة (der أو die أو das) متبوعة بالاسم بحرف كبير داخل خانة target (مثل: der Bahnhof).
2. اترك خانة pron فارغة تماماً دائماً (يُمنع أي نطق مكتوب).
3. ممنوع اللغات he أو iw أو syr.
4. الترجمة في ar عربية فصيحة واضحة بدون حشو."""

    raw = call_gemini(MODEL, prompt)
    if not raw:
        log(f"❌ تعذر الاتصال في {bid} — الانتقال للتالية")
        continue

    count = parse_validate_save(raw, out_path, lvl, seen)
    if count == 0:
        log(f"⚠️ لم تُستخرج صفوف صالحة في {bid}")
        continue

    l10n = subprocess.run(["python3", "tool/check_l10n.py"], capture_output=True, text=True)
    if l10n.returncode == 0:
        subprocess.run(["git", "add", "packs/auto_batches/"], check=False)
        subprocess.run(["git", "commit", "-m", f"feat(packs): overnight batch {bid} ({count} rows)"], capture_output=True)
        subprocess.run(["git", "push", "origin", "claude-dev"], capture_output=True)
        with open(DONE_FILE, "a", encoding="utf-8") as df:
            df.write(bid + "\n")
        log(f"✅ نجحت الدفعة {bid}: {count} صف جديد وتم الحفظ والرفع.")
    else:
        log(f"❌ فشل check_l10n في {bid}")
        if os.path.isfile(out_path):
            os.remove(out_path)

    log("⏳ استراحة 45 ثانية قبل الدفعة التالية...")
    time.sleep(45)

log("🏁 اكتمل التشغيل الليلي بالكامل!")
