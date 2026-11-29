import csv, glob, json, os, re, subprocess, sys

errors = []

# 1) فحص المرجع اللغوي
for req in ["packs/LANGUAGE_RULES.md", "packs/language_rules.json", "packs/AGENT_EXPANSION_GUIDE.md"]:
    if not os.path.isfile(req):
        errors.append(f"ملف مرجعي مفقود: {req}")

# 2) فحص جميع ملفات الدفعات CSV في packs/auto_batches
for path in glob.glob("packs/auto_batches/*.csv"):
    try:
        with open(path, encoding="utf-8") as f:
            reader = csv.DictReader(f)
            for idx, row in enumerate(reader, 2):
                lang = (row.get("lang") or "").strip().lower()
                if lang in ("he", "iw", "syr"):
                    errors.append(f"لغة محظورة ({lang}) في {path}:{idx}")
                if lang == "de" and (row.get("pos") or "").strip().lower() == "noun":
                    art = (row.get("gender_article") or "").strip()
                    if art not in ("der", "die", "das"):
                        errors.append(f"اسم ألماني بدون أداة (der/die/das) في {path}:{idx} -> {row.get('term')}")
                if "pronunciation" in row or "pron" in row:
                    if (row.get("pronunciation") or row.get("pron") or "").strip():
                        errors.append(f"نطق مكتوب ممنوع في {path}:{idx}")
    except Exception as e:
        errors.append(f"خطأ قراءة CSV {path}: {e}")

# 3) فحص بقايا محظورة في الكود والمانيفست
for root in ["lib", "android/app/src/main"]:
    for p in glob.glob(os.path.join(root, "**/*"), recursive=True):
        if not os.path.isfile(p) or p.endswith((".png", ".webp", ".ttf", ".otf", ".jks", ".g.dart")) or "/l10n/gen/" in p:
            continue
        txt = open(p, encoding="utf-8", errors="replace").read()
        if re.search(r"\b(BIND_ACCESSIBILITY_SERVICE|GuardService|Routes\.guard)\b", txt):
            errors.append(f"مرجع محظور في {p}")

# 4) فحص الترجمة
if os.path.isfile("tool/check_l10n.py"):
    r = subprocess.run(["python3", "tool/check_l10n.py"], capture_output=True, text=True)
    if r.returncode != 0:
        errors.append(f"فشل check_l10n.py: {r.stderr or r.stdout}")

if errors:
    print("❌ فشل الفحص:")
    for e in errors[:20]:
        print("  -", e)
    sys.exit(1)

print("✅ الفحص الشامل ناجح 100%")
