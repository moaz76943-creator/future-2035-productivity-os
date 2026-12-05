#!/usr/bin/env python3
import json, os, pathlib, re, subprocess, sys, time, urllib.error, urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
CFG, SEC = ROOT / "tool" / "config.env", pathlib.Path.home() / ".df_secrets.env"
BANNED = ("lite", "2.5", "2.0", "1.5", "argon", "exp", "embed", "aqa", "veo", "tts", "transcribe", "live", "decision", "robotics")
PAID_ONLY = ("carbon", "neon", "3.1-pro", "3-pro", "ultra", "deep-research", "imagen", "image", "nano-banana")

for p in (SEC, CFG):
    if p.exists():
        for l in p.read_text(encoding="utf-8", errors="ignore").splitlines():
            s = l.strip().removeprefix("export ").strip()
            if "=" in s and not s.startswith("#"):
                k, v = s.split("=", 1)
                os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))

keys = [k.strip() for k in (os.environ.get("GEMINI_API_KEYS") or os.environ.get("GEMINI_API_KEY", "")).split(",") if k.strip()]
is_paid = lambda n: any(x in n for x in PAID_ONLY)

def score(n):
    vm = re.search(r"(?:gemini|imagen)-(\d+(?:\.\d+)?)", n)
    v = float(vm.group(1)) if vm else 0.0
    t = next((w for k, w in (("carbon", 9), ("neon", 8), ("pro", 7), ("hydrogen", 6), ("flash", 5)) if k in n), 3)
    return (v, t, n)

def fetch():
    with urllib.request.urlopen(f"https://generativelanguage.googleapis.com/v1beta/models?key={keys[0]}", timeout=20) as r:
        data = json.loads(r.read().decode("utf-8"))
    txt, img = [], []
    for m in data.get("models", []):
        n = m.get("name", "").replace("models/", "")
        if any(b in n for b in BANNED if b != "image"):
            continue
        if "imagen" in n or ("gemini-" in n and ("image" in n or "nano-banana" in n)):
            img.append(n)
        elif n.startswith("gemini-") and "generateContent" in m.get("supportedGenerationMethods", []) and "image" not in n:
            txt.append(n)
    return sorted(set(txt), key=score, reverse=True), sorted(set(img), key=score, reverse=True)

def ping(m):
    body = json.dumps({"contents": [{"parts": [{"text": "OK"}]}]}).encode("utf-8")
    for i, k in enumerate(keys, 1):
        req = urllib.request.Request(f"https://generativelanguage.googleapis.com/v1beta/models/{m}:generateContent?key={k}", data=body, headers={"Content-Type": "application/json"}, method="POST")
        t0 = time.time()
        try:
            with urllib.request.urlopen(req, timeout=20) as r: r.read()
            return True, f"OK ({int((time.time()-t0)*1000)}ms, key#{i})"
        except urllib.error.HTTPError as e:
            if e.code in (403, 429, 503) and i < len(keys): continue
            return False, f"HTTP {e.code}"
        except Exception as ex:
            return False, str(ex)
    return False, "NO_KEYS"

cmd = sys.argv[1] if len(sys.argv) > 1 else "list"
active = os.environ.get("ACTIVE_MODEL", "unset")
txt_m, img_m = fetch()

if cmd == "list":
    print(f"=== GEMINI RADAR | CLI: {subprocess.getoutput('gemini --version 2>/dev/null')} | ACTIVE: {active} ===")
    for m in txt_m[:12]:
        tag = "[PAID]" if is_paid(m) else "[FREE]"
        print(f"  {tag} {m}{'  <-- [ACTIVE]' if m == active else ''}")
elif cmd == "scan":
    free_m = [m for m in txt_m if not is_paid(m)][:8]
    print(f"=== FREE MODELS LIVE SCAN ({len(keys)} keys) ===")
    for m in free_m:
        ok, msg = ping(m)
        mark = " <-- [ACTIVE]" if m == active else ""
        print(f"  {'[READY]' if ok else '[BUSY ]'} {m:<28} | {msg}{mark}")
elif cmd == "images":
    print("=== GEMINI IMAGE MODELS [PAID PER IMAGE] ===")
    for m in img_m: print(f"  [PAID] {m}")
elif cmd == "test":
    t = sys.argv[2] if len(sys.argv) > 2 else active
    ok, msg = ping(t); print(f"TEST [{t}]: {msg}"); sys.exit(0 if ok else 1)
elif cmd == "auto":
    mode = sys.argv[2] if len(sys.argv) > 2 else "latest"
    pool = txt_m if mode == "best" else [m for m in txt_m if not is_paid(m)]
    for m in pool:
        ok, msg = ping(m)
        if ok:
            lines = [l for l in (CFG.read_text().splitlines() if CFG.exists() else []) if not l.startswith(("API_PROVIDER=", "ACTIVE_MODEL="))]
            CFG.write_text("\n".join(lines + ["API_PROVIDER=gemini", f"ACTIVE_MODEL={m}"]) + "\n")
            print(f"SELECTED [{mode}] {'[PAID]' if is_paid(m) else '[FREE]'}: {m} -> {msg}")
            sys.exit(0)
    sys.exit(1)
