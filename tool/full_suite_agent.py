import csv, glob, json, os, re, shutil, subprocess, sys, time, urllib.error, urllib.request
from collections import defaultdict
from datetime import datetime, timezone

os.chdir(os.path.expanduser("~/future-2035-productivity-os"))
LOG_DIR = "packs/auto_batches"
os.makedirs(LOG_DIR, exist_ok=True)
os.makedirs("packs/backup", exist_ok=True)
os.makedirs("packs/built", exist_ok=True)
LOG_FILE = os.path.join(LOG_DIR, "full_suite.log")
DONE_FILE = os.path.join(LOG_DIR, "full_suite_done.txt")

EXCLUDED = {"he", "iw", "syr"}
FIELDS = ["lang", "id", "lvl", "pos", "main", "sub", "ar", "target", "pron"]
LANGS_7 = ["de", "en", "es", "fr", "it", "pt-BR", "nl"]

def log(msg: str):
    ts = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    line = f"[{ts}] {msg}"
    print(line, flush=True)
    with open(LOG_FILE, "a", encoding="utf-8") as lf:
        lf.write(line + "\n")

def detect_model(api_key: str) -> str:
    try:
        raw = urllib.request.urlopen(
            f"https://generativelanguage.googleapis.com/v1beta/models?key={api_key}", timeout=25
        ).read().decode("utf-8")
        data = json.loads(raw)
        cands = [
            m["name"].replace("models/", "")
            for m in data.get("models", [])
            if "generateContent" in m.get("supportedGenerationMethods", [])
            and "gemini" in m["name"]
            and not any(x in m["name"] for x in ("tts", "image", "embedding", "aqa", "vision"))
        ]
        cands.sort(key=lambda s: ("flash" not in s, "lite" in s, s))
        payload = json.dumps({"contents": [{"parts": [{"text": "Reply OK"}]}]}).encode("utf-8")
        for m in cands[:10]:
            req = urllib.request.Request(
                f"https://generativelanguage.googleapis.com/v1beta/models/{m}:generateContent?key={api_key}",
                data=payload,
                headers={"Content-Type": "application/json"},
            )
            try:
                with urllib.request.urlopen(req, timeout=20) as r:
                    if r.status == 200:
                        return m
            except Exception:
                continue
    except Exception:
        pass
    return "gemini-3-flash-preview"

def call_gemini(api_key: str, model: str, prompt: str) -> str:
    url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={api_key}"
    payload = json.dumps({
        "contents": [{"parts": [{"text": prompt}]}],
        "generationConfig": {"temperature": 0.4, "maxOutputTokens": 8192},
    }).encode("utf-8")
    req = urllib.request.Request(url, data=payload, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=90) as resp:
        body = json.loads(resp.read().decode("utf-8"))
    parts = body.get("candidates", [{}])[0].get("content", {}).get("parts", [])
    return "\n".join(p.get("text", "") for p in parts if "text" in p)

def load_existing_keys():
    keys = set()
    for p in glob.glob("packs/seed/master_*.csv") + glob.glob("packs/auto_batches/*.csv"):
        if not os.path.isfile(p):
            continue
        with open(p, encoding="utf-8", errors="replace") as f:
            for r in csv.DictReader(f):
                lg = (r.get("lang") or "").strip().lower()
                tg = (r.get("target") or "").strip().lower()
                if lg and tg and lg not in EXCLUDED:
                    keys.add((lg, tg))
    return keys

def parse_csv_rows(text: str, existing_keys: set, batch_tag: str):
    cleaned = re.sub(r"^```(?:csv)?\s*|\s*```$", "", text.strip(), flags=re.M)
    lines = [ln.strip() for ln in cleaned.splitlines() if ln.strip()]
    csv_lines = []
    for ln in lines:
        if ln.lower().startswith("lang,id,lvl,pos,main,sub,ar,target,pron"):
            continue
        if ln.count(",") >= 7:
            csv_lines.append(ln)
    if not csv_lines:
        return []
    rows = []
    reader = csv.reader(csv_lines)
    for idx, r in enumerate(reader, 1):
        if len(r) < 8:
            continue
        lg = (r[0] or "").strip()
        lg_low = lg.lower()
        if not lg or lg_low in EXCLUDED or lg not in LANGS_7:
            continue
        lvl = (r[2] or "A1").strip()
        pos = (r[3] or "word").strip().lower()
        main = (r[4] or "core").strip()
        sub = (r[5] or "general").strip()
        ar = (r[6] or "").strip()
        tg = (r[7] or "").strip()
        if not ar or not tg:
            continue
        if lg_low == "de" and pos == "noun":
            if not re.match(r"^(der|die|das)\s+[A-ZÄÖÜ]", tg):
                continue
        k = (lg_low, tg.lower())
        if k in existing_keys:
            continue
        existing_keys.add(k)
        rid = (r[1] or "").strip() or f"{lg_low}_{batch_tag}_{idx:04d}"
        rows.append({
            "lang": lg, "id": rid, "lvl": lvl, "pos": pos,
            "main": main, "sub": sub, "ar": ar, "target": tg, "pron": ""
        })
    return rows

def sync_masters_and_built():
    master_all = "packs/seed/master_all.csv"
    if not os.path.isfile(master_all):
        return 0
    with open(master_all, encoding="utf-8", errors="replace") as f:
        rd = csv.DictReader(f)
        fields = rd.fieldnames or FIELDS
        all_rows = list(rd)

    seen = set()
    clean_all = []
    for r in all_rows:
        lg = (r.get("lang") or "").strip()
        lg_low = lg.lower()
        tg = (r.get("target") or "").strip()
        ar = (r.get("ar") or "").strip()
        if not lg or lg_low in EXCLUDED or not tg or not ar:
            continue
        k = (lg_low, tg.lower())
        if k in seen:
            continue
        seen.add(k)
        out = {c: (r.get(c) or "").strip() for c in fields}
        if "pron" in out:
            out["pron"] = ""
        clean_all.append(out)

    for p in sorted(glob.glob("packs/auto_batches/suite_batch_*.csv")):
        with open(p, encoding="utf-8", errors="replace") as bf:
            for r in csv.DictReader(bf):
                lg = (r.get("lang") or "").strip()
                lg_low = lg.lower()
                tg = (r.get("target") or "").strip()
                ar = (r.get("ar") or "").strip()
                if not lg or lg_low in EXCLUDED or not tg or not ar:
                    continue
                k = (lg_low, tg.lower())
                if k in seen:
                    continue
                seen.add(k)
                out = {c: (r.get(c) or "").strip() for c in fields}
                out["lang"], out["target"], out["ar"] = lg, tg, ar
                if "pron" in out:
                    out["pron"] = ""
                clean_all.append(out)

    with open(master_all, "w", encoding="utf-8", newline="") as wf:
        w = csv.DictWriter(wf, fieldnames=fields)
        w.writeheader()
        w.writerows(clean_all)

    by_lang = defaultdict(list)
    for r in clean_all:
        lg = (r.get("lang") or "").strip()
        lg_low = lg.lower()
        pos = (r.get("pos") or "word").strip().lower()
        tg = (r.get("target") or "").strip()
        if lg_low == "de" and pos == "noun" and not re.match(r"^(der|die|das)\s+[A-ZÄÖÜ]", tg):
            continue
        by_lang[lg].append({
            "id": (r.get("id") or "").strip(),
            "lvl": (r.get("lvl") or "A1").strip(),
            "pos": pos,
            "main": (r.get("main") or "core").strip(),
            "sub": (r.get("sub") or "general").strip(),
            "ar": (r.get("ar") or "").strip(),
            "target": tg,
        })

    stamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    for lg, items in sorted(by_lang.items()):
        if lg.lower() in EXCLUDED:
            continue
        with open(os.path.join("packs/built", f"{lg}.json"), "w", encoding="utf-8") as jf:
            json.dump({"lang": lg, "generated_at_utc": stamp, "count": len(items), "items": items}, jf, ensure_ascii=False, indent=2)
            jf.write("\n")

    return len(clean_all)

def publish_content_packs():
    stage = os.path.join(os.environ.get("TMPDIR") or os.path.expanduser("~/.cache"), "suite_packs_stage")
    if os.path.exists(stage):
        shutil.rmtree(stage)
    os.makedirs(os.path.join(stage, "packs"), exist_ok=True)
    for p in glob.glob("packs/built/*.json"):
        b = os.path.basename(p)
        if not any(b.startswith(f"{x}.") for x in EXCLUDED):
            shutil.copy2(p, os.path.join(stage, "packs", b))

    subprocess.run(["git", "add", "-A"], check=False)
    subprocess.run(["git", "commit", "-m", "chore(packs): full suite update on claude-dev"], capture_output=True)
    subprocess.run(["git", "push", "origin", "claude-dev"], capture_output=True)

    subprocess.run(["git", "fetch", "origin"], capture_output=True)
    subprocess.run(["git", "checkout", "content-packs"], capture_output=True)
    subprocess.run(["git", "merge", "-X", "theirs", "origin/content-packs", "--no-edit"], capture_output=True)
    os.makedirs("packs", exist_ok=True)
    for ex in EXCLUDED:
        fp = os.path.join("packs", f"{ex}.json")
        if os.path.exists(fp):
            os.remove(fp)
    for p in glob.glob(os.path.join(stage, "packs", "*.json")):
        shutil.copy2(p, os.path.join("packs", os.path.basename(p)))
    subprocess.run(["git", "add", "packs/*.json"], check=False)
    subprocess.run(["git", "commit", "-m", "feat(packs): sync full suite packs excluding he/iw/syr"], capture_output=True)
    subprocess.run(["git", "push", "-u", "origin", "content-packs"], capture_output=True)
    subprocess.run(["git", "checkout", "claude-dev"], capture_output=True)
    shutil.rmtree(stage, ignore_errors=True)

def main():
    api_key = os.environ.get("GEMINI_API_KEY", "").strip()
    if not api_key:
        log("❌ GEMINI_API_KEY غير مضبوط")
        sys.exit(1)
    model = detect_model(api_key)
    log(f"🚀 بدء الوكيل الشامل بالنموذج: {model}")

    done = set()
    if os.path.isfile(DONE_FILE):
        done = {x.strip() for x in open(DONE_FILE, encoding="utf-8") if x.strip()}

    tasks = [
        ("suite_01_de_a1_a2_nouns", "A1", "noun", "daily_life", "home_and_city", 90),
        ("suite_02_de_b1_b2_nouns", "B1", "noun", "study_and_work", "tech_and_society", 90),
        ("suite_03_tier1_verbs_phrases", "A1", "verb", "core_basics", "actions_and_greetings", 120),
        ("suite_04_tier2_daily_routines", "A2", "word", "daily_life", "routines_and_shopping", 120),
        ("suite_05_tier3_work_travel", "B1", "word", "study_and_work", "travel_and_office", 120),
        ("suite_06_tier4_science_society", "B2", "word", "advanced_topics", "science_and_media", 120),
    ]

    existing_keys = load_existing_keys()

    for tid, lvl, pos, main, sub, target_n in tasks:
        if tid in done:
            log(f"⏭️ تخطي المهمة المنجزة سابقاً: {tid}")
            continue
        log(f"▶️ بدء مهمة {tid} (المستوى {lvl}، النوع {pos}، الهدف ~{target_n} صف)")
        prompt = (
            f"Generate {target_n} unique vocabulary rows in CSV format with exact header: "
            f"lang,id,lvl,pos,main,sub,ar,target,pron\n"
            f"Languages allowed ONLY: de,en,es,fr,it,pt-BR,nl (NEVER use he, iw, syr).\n"
            f"Level: {lvl}, POS: {pos}, Main topic: {main}, Subtopic: {sub}.\n"
            f"CRITICAL RULES:\n"
            f"1. Leave 'pron' column completely empty (nothing after last comma).\n"
            f"2. For lang=='de' and pos=='noun', 'target' MUST start with 'der ', 'die ', or 'das ' followed by a Capitalized noun (e.g. 'der Bahnhof', 'die Lampe', 'das Buch').\n"
            f"3. Provide clear Arabic meaning in 'ar' without extra pronunciation text.\n"
            f"4. Output ONLY CSV lines, no markdown fences, no commentary."
        )
        try:
            raw_out = call_gemini(api_key, model, prompt)
            rows = parse_csv_rows(raw_out, existing_keys, tid)
            if rows:
                out_csv = os.path.join(LOG_DIR, f"{tid}.csv")
                with open(out_csv, "w", encoding="utf-8", newline="") as f:
                    w = csv.DictWriter(f, fieldnames=FIELDS)
                    w.writeheader()
                    w.writerows(rows)
                if os.path.isfile("tool/validate_batch.py"):
                    subprocess.run(["python3", "tool/validate_batch.py", out_csv], capture_output=True)
                total_all = sync_masters_and_built()
                l10n = subprocess.run(["python3", "tool/check_l10n.py"], capture_output=True, text=True)
                if l10n.returncode == 0:
                    with open(DONE_FILE, "a", encoding="utf-8") as df:
                        df.write(tid + "\n")
                    done.add(tid)
                    publish_content_packs()
                    log(f"✅ اكتملت {tid}: +{len(rows)} صف جديد | master_all={total_all} | check_l10n=OK")
                else:
                    log(f"⚠️ فشل check_l10n.py بعد {tid}: {l10n.stderr or l10n.stdout}")
            else:
                log(f"⚠️ لم تُستخرج صفوف جديدة صالحة في {tid}")
        except Exception as e:
            log(f"❌ خطأ في {tid}: {e}")
        time.sleep(25)

    log("🏁 اكتملت جميع مهام الوكيل الشامل في هذه الدورة.")

if __name__ == "__main__":
    main()
