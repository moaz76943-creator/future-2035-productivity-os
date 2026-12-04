#!/usr/bin/env python3
import json, pathlib, re, sys

task = " ".join(sys.argv[1:]).strip()
idx_path = pathlib.Path("tool/.index.json")
if not idx_path.exists():
    sys.exit(0)

data = json.loads(idx_path.read_text(encoding="utf-8"))

ar_map = {
    "بطاق": "flashcards", "فلاش": "flashcards", "مراجع": "review",
    "تركيز": "focus", "مؤقت": "focus", "صوت": "sound", "أصوات": "sound",
    "مهام": "tasks", "مهم": "tasks", "ملاحظ": "notes",
    "تقويم": "calendar", "حدث": "calendar", "إعداد": "settings",
    "ترجم": "l10n", "لغة": "l10n", "لغات": "l10n",
    "إشعار": "notifications", "تنبيه": "notifications",
    "واجهة": "design_system", "ثيم": "theme", "لون": "theme",
    "تنقل": "routing", "مسار": "routing", "رئيس": "dashboard",
}

keywords = set(re.findall(r'[a-zA-Z_]{3,}', task.lower()))
for ar_stem, en_mod in ar_map.items():
    if ar_stem in task:
        keywords.add(en_mod)

scored = []
for fpath, info in data.items():
    score = 0
    low = fpath.lower()
    for kw in keywords:
        if kw in low:
            score += 5
        for sym in info.get("symbols", []):
            if kw in sym.lower():
                score += 3
    if score > 0:
        scored.append((score, fpath, info))

scored.sort(key=lambda x: (-x[0], x[1]))
top = scored[:8]

out = [
    "# SURGICAL TASK CONTEXT (READ ONLY THESE RELEVANT FILES)",
    f"Task: {task}",
    "Mandatory Rules: claude-dev branch | <=400 lines/file | part/part-of split | Light Futuristic UI only | 71-locale dynamic L10n | NO written phonetics.\n",
]

if not top:
    out.append("Check docs/ui_map.txt to locate the target module first.")
else:
    for _, fpath, info in top:
        out.append(f"- TARGET: {fpath}")
        if info["symbols"]:
            out.append(f"  Symbols: {', '.join(info['symbols'][:6])}")
        if info["parts"]:
            out.append(f"  Parts: {', '.join(info['parts'][:6])}")
        if info["used_by"]:
            out.append(f"  DO NOT BREAK CALLERS ({len(info['used_by'])}): {', '.join(info['used_by'][:6])}")

arb = pathlib.Path("lib/l10n/app_en.arb")
if arb.exists() and keywords:
    try:
        arb_data = json.loads(arb.read_text(encoding="utf-8"))
        matched_keys = [k for k in arb_data if not k.startswith("@") and any(kw in k.lower() for kw in keywords)]
        if matched_keys:
            out.append(f"\nValid AppLocalizations keys (use ONLY real keys): {', '.join(matched_keys[:20])}")
    except Exception:
        pass

routes_f = pathlib.Path("lib/app/routing/routes.dart")
if routes_f.exists():
    r_syms = re.findall(r'static\s+const\s+(?:String\s+)?([a-zA-Z0-9_]+)', routes_f.read_text(encoding="utf-8", errors="ignore"))
    if r_syms:
        out.append(f"Valid AppRoutes constants: {', '.join(r_syms[:25])}")

pathlib.Path("tool/task_context.md").write_text("\n".join(out) + "\n", encoding="utf-8")
print(f"SLICED_CONTEXT: {len(top)} target modules + grounded keys")
