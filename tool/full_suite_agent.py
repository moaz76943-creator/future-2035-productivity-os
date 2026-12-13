import csv, glob, json, os, re, shutil, subprocess, sys, time, urllib.request
from collections import defaultdict
from datetime import datetime, timezone

PACK_TOOLS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ai", "packs")
sys.path.insert(0, PACK_TOOLS)
from seed_input import stage_list, wrong_script
from ai.provider_http import open_provider

LOG_DIR = "packs/auto_batches"

LOG_FILE = os.path.join(LOG_DIR, "full_suite.log")
DONE_FILE = os.path.join(LOG_DIR, "full_suite_done.txt")

EXCLUDED = {"he", "iw", "syr"}
FIELDS = ["lang", "id", "lvl", "pos", "main", "sub", "ar", "target", "pron"]

def log(msg: str):
    ts = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    line = f"[{ts}] {msg}"
    print(line, flush=True)
    with open(LOG_FILE, "a", encoding="utf-8") as lf:
        lf.write(line + "\n")

def load_language_rules_hint() -> str:
    hints = []
    for p in ("packs/language_rules.json",):
        if os.path.isfile(p):
            try:
                with open(p, encoding="utf-8") as stream:
                    hints.append(stream.read(1800))
            except Exception:
                pass
    return "\n---\n".join(hints)

def get_supported_languages() -> list:
    langs = []
    for p in sorted(glob.glob("packs/built/*.json")):
        code = os.path.splitext(os.path.basename(p))[0].strip()
        if code and code.lower() not in EXCLUDED:
            langs.append(code)
    if langs:
        return langs
    with open("lib/l10n/languages.json", encoding="utf-8") as stream:
        return [row["code"] for row in json.load(stream)
                if not row.get("base") and row["code"].lower() not in EXCLUDED]

APPROVED_MODELS = ("gemini-4-hydrogen", "gemini-4-neon", "gemini-4-carbon",
                   "gemini-3.8-flash", "gemini-3.7-flash", "gemini-3.6-flash")

def detect_model(api_key: str) -> str:
    try:
        req = urllib.request.Request("https://generativelanguage.googleapis.com/v1beta/models")
        req.add_unredirected_header("x-goog-api-key", api_key)
        with open_provider(req, timeout=25) as response:
            raw = response.read().decode("utf-8")
        data = json.loads(raw)
        available = {m["name"].removeprefix("models/") for m in data.get("models", [])
                     if "generateContent" in m.get("supportedGenerationMethods", [])}
        cands = [name for name in APPROVED_MODELS if name in available]
        payload = json.dumps({"contents": [{"parts": [{"text": "Reply OK"}]}]}).encode("utf-8")
        for m in cands[:10]:
            req = urllib.request.Request(
                f"https://generativelanguage.googleapis.com/v1beta/models/{m}:generateContent",
                data=payload,
                headers={"Content-Type": "application/json"},
            )
            req.add_unredirected_header("x-goog-api-key", api_key)
            try:
                with open_provider(req, timeout=20) as r:
                    if r.status == 200:
                        return m
            except Exception:
                continue
    except Exception:
        pass
    return APPROVED_MODELS[0]

import urllib.error as _ue

def call_gemini(api_key: str, model: str, prompt: str) -> str:
    url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
    payload = json.dumps({
        "contents": [{"parts": [{"text": prompt}]}],
        "generationConfig": {"temperature": 0.45, "maxOutputTokens": 8192},
    }).encode("utf-8")
    for attempt in range(5):
        req = urllib.request.Request(url, data=payload, headers={"Content-Type": "application/json"})
        req.add_unredirected_header("x-goog-api-key", api_key)
        try:
            with open_provider(req, timeout=90) as resp:
                body = json.loads(resp.read().decode("utf-8"))
            parts = body.get("candidates", [{}])[0].get("content", {}).get("parts", [])
            return "\n".join(p.get("text", "") for p in parts if "text" in p)
        except _ue.HTTPError as e:
            if e.code == 429 and attempt < 4:
                wait_s = 95 + attempt * 35
                log(f"⏳ حد الطلبات 429 — انتظار {wait_s} ثانية ثم إعادة المحاولة ({attempt+1}/4)")
                time.sleep(wait_s)
                continue
            raise
    raise RuntimeError("تعذر إكمال طلب Gemini بعد المحاولات")

def load_existing_keys() -> set:
    keys = set()
    for p in glob.glob("packs/seed/master_*.csv") + glob.glob("packs/auto_batches/*.csv"):
        if not os.path.isfile(p):
            continue
        with open(p, encoding="utf-8-sig", newline="") as f:
            for r in csv.DictReader(f):
                lg = (r.get("lang") or "").strip().lower()
                tg = (r.get("target") or "").strip().lower()
                if lg and tg and lg not in EXCLUDED:
                    keys.add((lg, tg))
    return keys

def parse_csv_rows(text: str, existing_keys: set, batch_tag: str, allowed_set: set) -> list:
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
        if not lg or lg_low in EXCLUDED or lg not in allowed_set:
            continue
        lvl = (r[2] or "A1").strip()
        pos = (r[3] or "word").strip().lower()
        main = (r[4] or "core").strip()
        sub = (r[5] or "general").strip()
        ar = (r[6] or "").strip()
        tg = (r[7] or "").strip()
        if not ar or not tg or wrong_script(lg, tg):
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

def sync_masters_and_built() -> int:
    master_all = "packs/seed/master_all.csv"
    if not os.path.isfile(master_all):
        return 0
    with open(master_all, encoding="utf-8-sig", newline="") as f:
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

    for p in sorted(glob.glob("packs/auto_batches/mega_batch_*.csv")):
        with open(p, encoding="utf-8-sig", newline="") as bf:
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
        if wrong_script(lg, tg):
            continue
        by_lang[lg].append({
            "id": (r.get("id") or "").strip(),
            "lvl": (r.get("lvl") or "A1").strip(),
            "pos": pos,
            "main": (r.get("main") or "core").strip(),
            "sub": (r.get("sub") or "general").strip(),
            "ar": (r.get("ar") or "").strip(),
            "target": tg,
            **({"gender_article": tg.split()[0]} if lg_low == "de" and pos == "noun" else {}),
        })

    stamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    for lg, items in sorted(by_lang.items()):
        if lg.lower() in EXCLUDED:
            continue
        with open(os.path.join("packs/built", f"{lg}.json"), "w", encoding="utf-8") as jf:
            json.dump({"lang": lg, "generated_at_utc": stamp, "count": len(items), "items": items}, jf, ensure_ascii=False, indent=2)
            jf.write("\n")

    return len(clean_all)

def publish_git():
    stage = os.path.join(os.environ.get("TMPDIR") or os.path.expanduser("~/.cache"), "mega_packs_stage")
    if os.path.exists(stage):
        shutil.rmtree(stage)
    os.makedirs(os.path.join(stage, "packs"), exist_ok=True)
    for p in glob.glob("packs/built/*.json"):
        b = os.path.basename(p)
        if not any(b.startswith(f"{x}.") for x in EXCLUDED):
            stage_list(p, os.path.join(stage, "packs", b))

    subprocess.run(["git", "add", "-A"], check=False)
    subprocess.run(["git", "commit", "-m", "chore(packs): multi-language expansion batch on claude-dev"], capture_output=True)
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
    subprocess.run(["git", "commit", "-m", "feat(packs): sync expanded multi-language packs excluding he/iw/syr"], capture_output=True)
    subprocess.run(["git", "push", "-u", "origin", "content-packs"], capture_output=True)
    subprocess.run(["git", "checkout", "claude-dev"], capture_output=True)
    shutil.rmtree(stage, ignore_errors=True)

def build_tasks(all_langs: list) -> list:
    # تقسيم جميع اللغات المعتمدة إلى مجموعات صغيرة (~10 لغات في كل دفعة) عبر مستويات ومواضيع متنوعة
    chunks = [all_langs[i:i + 10] for i in range(0, len(all_langs), 10)]
    themes = [
        ("A1", "noun", "daily_life", "home_and_city", 70),
        ("A1", "verb", "core_basics", "actions_and_movement", 70),
        ("A2", "word", "daily_life", "food_and_shopping", 70),
        ("B1", "word", "study_and_work", "career_and_travel", 70),
        ("B2", "phrase", "advanced_topics", "society_and_tech", 70),
    ]
    tasks = []
    idx = 1
    for lvl, pos, main, sub, count in themes:
        for c_idx, grp in enumerate(chunks, 1):
            tid = f"mega_batch_{idx:02d}_{lvl.lower()}_{pos}_g{c_idx}"
            tasks.append((tid, grp, lvl, pos, main, sub, count))
            idx += 1
    return tasks

def main():
    os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    for folder in (LOG_DIR, "packs/backup", "packs/built"):
        os.makedirs(folder, exist_ok=True)
    api_key = os.environ.get("GEMINI_API_KEY", "").strip()
    if not api_key:
        log("❌ GEMINI_API_KEY غير مضبوط")
        sys.exit(1)

    model = detect_model(api_key)
    all_langs = get_supported_languages()
    rules_hint = load_language_rules_hint()
    tasks = build_tasks(all_langs)

    log(f"🚀 بدء الوكيل الموسّع لجميع اللغات ({len(all_langs)} لغة، {len(tasks)} مهمة) بالنموذج: {model}")

    done = set()
    if os.path.isfile(DONE_FILE):
        with open(DONE_FILE, encoding="utf-8") as stream:
            done = {x.strip() for x in stream if x.strip()}

    existing_keys = load_existing_keys()
    allowed_set = set(all_langs)

    for tid, grp, lvl, pos, main, sub, target_n in tasks:
        if tid in done:
            continue
        langs_str = ",".join(grp)
        log(f"▶️ مهمة {tid} | لغات: {langs_str} | {lvl}/{pos} | الهدف ~{target_n}")

        extra_rule = ""
        if "de" in grp:
            extra_rule += "For lang=='de' and pos=='noun', 'target' MUST start with 'der ', 'die ', or 'das ' + Capitalized noun.\n"
        if rules_hint:
            extra_rule += f"Respect project language rules:\n{rules_hint}\n"

        prompt = (
            f"Generate {target_n} unique vocabulary rows distributed across ONLY these languages: {langs_str}.\n"
            f"CSV header: lang,id,lvl,pos,main,sub,ar,target,pron\n"
            f"NEVER use he, iw, syr.\n"
            f"Level: {lvl}, POS: {pos}, Main: {main}, Sub: {sub}.\n"
            f"Rules:\n"
            f"1. Keep 'pron' completely empty.\n"
            f"2. Respect native script and grammar of each language in 'target', with accurate Arabic meaning in 'ar'.\n"
            f"3. Do NOT write phonetic pronunciation text under or inside translations.\n"
            f"{extra_rule}"
            f"4. Output ONLY CSV lines without markdown fences."
        )

        try:
            raw_out = call_gemini(api_key, model, prompt)
            rows = parse_csv_rows(raw_out, existing_keys, tid, allowed_set)
            if rows:
                out_csv = os.path.join(LOG_DIR, f"{tid}.csv")
                with open(out_csv, "w", encoding="utf-8", newline="") as f:
                    w = csv.DictWriter(f, fieldnames=FIELDS)
                    w.writeheader()
                    w.writerows(rows)
                total_all = sync_masters_and_built()
                l10n = subprocess.run(["python3", "tool/check_l10n.py"], capture_output=True, text=True)
                if l10n.returncode == 0:
                    with open(DONE_FILE, "a", encoding="utf-8") as df:
                        df.write(tid + "\n")
                    done.add(tid)
                    publish_git()
                    log(f"✅ {tid}: +{len(rows)} صف جديد | master_all={total_all} | check_l10n=OK")
                else:
                    log(f"⚠️ فشل check_l10n.py في {tid}: {l10n.stderr or l10n.stdout}")
            else:
                log(f"⚠️ لا توجد صفوف جديدة صالحة في {tid}")
        except Exception as e:
            log(f"❌ خطأ في {tid}: {e}")
        time.sleep(75)

    log("🏁 اكتملت جميع مهام التوسع متعددة اللغات في هذه الدورة.")

if __name__ == "__main__":
    main()
