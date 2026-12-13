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

raw_keys = ",".join(filter(None, [os.environ.get("GEMINI_API_KEYS", ""), os.environ.get("GEMINI_API_KEY", "")]))
keys = list(dict.fromkeys(k.strip() for k in raw_keys.split(",") if k.strip()))
is_paid = lambda n: any(x in n for x in PAID_ONLY)

def score(n):
    vm = re.search(r"(?:gemini|imagen)-(\d+(?:\.\d+)?)", n)
    v = float(vm.group(1)) if vm else 0.0
    t = next((w for k, w in (("carbon", 9), ("neon", 8), ("pro", 7), ("hydrogen", 6), ("flash", 5)) if k in n), 3)
    return (v, t, n)

def fetch():
    req = urllib.request.Request("https://generativelanguage.googleapis.com/v1beta/models")
    req.add_unredirected_header("x-goog-api-key", keys[0])
    with urllib.request.urlopen(req, timeout=20) as r:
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

def ping_one(m, k):
    body = json.dumps({"contents": [{"parts": [{"text": "OK"}]}]}).encode("utf-8")
    req = urllib.request.Request(f"https://generativelanguage.googleapis.com/v1beta/models/{m}:generateContent", data=body, headers={"Content-Type": "application/json"}, method="POST")
    req.add_unredirected_header("x-goog-api-key", k)
    t0 = time.time()
    try:
        with urllib.request.urlopen(req, timeout=20) as r: r.read()
        return True, f"OK ({int((time.time()-t0)*1000)}ms)"
    except urllib.error.HTTPError as e:
        return False, f"HTTP {e.code}"
    except Exception as ex:
        return False, str(ex)[:40]

def ping(m):
    for i, k in enumerate(keys, 1):
        ok, msg = ping_one(m, k)
        if ok: return True, f"{msg}, key#{i}"
        if "400" not in msg and "403" not in msg and "429" not in msg and "503" not in msg: return False, msg
    return False, msg if keys else "NO_KEYS"

cmd = sys.argv[1] if len(sys.argv) > 1 else "list"
active = os.environ.get("ACTIVE_MODEL", "unset")

if cmd == "keys":
    target = sys.argv[2] if len(sys.argv) > 2 else "gemini-4-hydrogen"
    print(f"=== API KEYS HEALTH [{target}] ({len(keys)} keys) ===")
    ready, busy = [], []
    for i, k in enumerate(keys, 1):
        ok, msg = ping_one(target, k)
        mask = f"...{k[-6:]}" if len(k) > 6 else "***"
        print(f"  Key #{i} ({mask}): {'[READY]' if ok else '[BUSY ]'} {msg}")
        (ready if ok else busy).append(k)
    if ready and len(keys) > 1 and SEC.exists():
        ordered = ",".join(ready + busy)
        lines = [l for l in SEC.read_text().splitlines() if not l.startswith("export GEMINI_API_KEYS=")]
        SEC.write_text("\n".join(lines + [f'export GEMINI_API_KEYS="{ordered}"']) + "\n")
        print(f"ROTATED: {len(ready)} ready key(s) moved to front.")
    sys.exit(0)

if cmd == "doctor":
    ok, msg = ping(active)
    banned_hit = any(b in active for b in BANNED)
    print(f"=== DEEP FOCUS SYSTEM DOCTOR ===")
    print(f"  Model  : {active} | {'[BANNED!]' if banned_hit else ('[READY] ' + msg if ok else '[BUSY] ' + msg)}")
    print(f"  Keys   : {len(keys)} key(s) loaded in ~/.df_secrets.env")
    print(f"  CLI    : gemini {subprocess.getoutput('gemini --version 2>/dev/null') or 'missing'}")
    sys.exit(0)

txt_m, img_m = fetch()
if cmd == "list":
    print(f"=== GEMINI RADAR | CLI: {subprocess.getoutput('gemini --version 2>/dev/null')} | ACTIVE: {active} ===")
    for m in txt_m[:12]:
        print(f"  {'[PAID]' if is_paid(m) else '[FREE]'} {m}{'  <-- [ACTIVE]' if m == active else ''}")
elif cmd == "scan":
    print(f"=== FREE MODELS LIVE SCAN ({len(keys)} keys) ===")
    for m in [x for x in txt_m if not is_paid(x)][:8]:
        ok, msg = ping(m)
        print(f"  {'[READY]' if ok else '[BUSY ]'} {m:<28} | {msg}{' <-- [ACTIVE]' if m == active else ''}")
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
