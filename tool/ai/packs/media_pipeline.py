#!/usr/bin/env python3
"""Shared concept media filter, strict size/Sharia audit, and HTML review grid."""
import json, pathlib, re, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parents[3]
POLICY = ROOT / "packs" / "media_policy.json"

def load_policy():
    return json.loads(POLICY.read_text(encoding="utf-8"))

def load_concepts(path=None):
    if path and pathlib.Path(path).exists():
        return json.loads(pathlib.Path(path).read_text(encoding="utf-8"))
    raw = subprocess.check_output(["git", "show", "origin/content-packs:packs/concepts.json"], text=True, cwd=ROOT)
    return json.loads(raw)

def is_safe(branch, cid, item, pol):
    if branch not in pol["allowed_branches"] or branch in pol["blocked_branches"]:
        return False
    words = set(re.findall(r"[a-z]+", f"{cid} {item.get('en','')} {item.get('note','')}".lower()))
    return not (words & set(pol["blocked_words"]))

def build_candidates(concepts_path=None):
    pol, concepts = load_policy(), load_concepts(concepts_path)
    out, skipped = {}, 0
    for branch, items in sorted(concepts.items()):
        if not isinstance(items, dict): continue
        for cid, w in sorted(items.items()):
            key = f"{branch}.{cid}"
            if is_safe(branch, cid, w, pol):
                en, note = w.get("en", ""), w.get("note") or w.get("ar", "")
                out[key] = {"en": en, "note": note, "file": f"{key}.webp",
                            "prompt": pol["prompt_template"].format(en=en, note=note)}
            else:
                skipped += 1
    dest = ROOT / "packs" / "media_candidates.json"
    dest.write_text(json.dumps({"base_url": pol["base_url"], "count": len(out), "items": out}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"MEDIA_CANDIDATES_OK eligible={len(out)} skipped={skipped}")

def audit_dir(media_dir):
    pol = load_policy()
    cand = json.loads((ROOT / "packs" / "media_candidates.json").read_text(encoding="utf-8")).get("items", {})
    exts, lim = {f".{e.lower()}" for e in pol["allowed_formats"]}, int(pol["max_kb"]) * 1024
    errs, ok = [], 0
    for f in sorted(pathlib.Path(media_dir).glob("*")):
        if not f.is_file(): continue
        if f.suffix.lower() not in exts: errs.append(f"ext:{f.name}")
        elif f.stat().st_size > lim: errs.append(f"size:{f.name}({f.stat().st_size//1024}KB)")
        elif f.stem not in cand: errs.append(f"blocked:{f.name}")
        else: ok += 1
    if errs:
        print("MEDIA_AUDIT_FAIL:", ", ".join(errs[:20])); sys.exit(1)
    print(f"MEDIA_AUDIT_OK valid={ok}")

def build_review_html(media_dir, out_html):
    pol = load_policy()
    fs = [f.name for f in sorted(pathlib.Path(media_dir).glob("*")) if f.suffix.lower() in {".webp", ".svg"}]
    html = f"""<!doctype html><html dir="rtl"><meta charset="utf-8"><title>مراجعة الصور</title>
<style>body{{font-family:sans-serif;background:#f7f9fc;color:#111;margin:16px}}.g{{display:grid;grid-template-columns:repeat(auto-fill,minmax(120px,1fr));gap:10px}}.c{{background:#fff;border:2px solid #22c55e;border-radius:10px;padding:6px;text-align:center;cursor:pointer}}.c.no{{border-color:#ef4444;opacity:.45}}img{{width:100%;height:96px;object-fit:contain}}</style>
<h2>انقر لاستبعاد أي صورة ثم احفظ المعتمدة ({len(fs)})</h2><button onclick="dl()">حفظ media_manifest.json</button><div class="g" id="g"></div>
<script>const base={json.dumps(pol["base_url"])},fs={json.dumps(fs)},no=new Set(),g=document.getElementById("g");
fs.forEach(f=>{{const d=document.createElement("div");d.className="c";d.innerHTML=`<img src="${{f}}"><div>${{f.replace(/\\.[^.]+$/,"")}}</div>`;
d.onclick=()=>{{no.has(f)?no.delete(f):no.add(f);d.classList.toggle("no")}};g.appendChild(d)}});
function dl(){{const items={{}};fs.filter(f=>!no.has(f)).forEach(f=>items[f.replace(/\\.[^.]+$/,"")]=f);
const a=document.createElement("a");a.href=URL.createObjectURL(new Blob([JSON.stringify({{base_url:base,items}},null,2)]));a.download="media_manifest.json";a.click()}}</script></html>"""
    pathlib.Path(out_html).write_text(html, encoding="utf-8")
    print(f"REVIEW_HTML_OK count={len(fs)} -> {out_html}")

if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "--candidates"
    if cmd == "--candidates": build_candidates(sys.argv[2] if len(sys.argv) > 2 else None)
    elif cmd == "--audit": audit_dir(sys.argv[2])
    elif cmd == "--review-html": build_review_html(sys.argv[2], sys.argv[3])
