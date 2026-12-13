#!/usr/bin/env python3
import json, os, pathlib, re, sys, urllib.error, urllib.request

BANNED_MODELS = ("lite", "2.5", "2.0", "1.5", "argon", "exp")
FREE_FALLBACKS = ("gemini-4-hydrogen", "gemini-3.8-flash", "gemini-3.7-flash", "gemini-3.6-flash")

def load_env_file(path):
    p = pathlib.Path(path).expanduser()
    if not p.exists():
        return
    for line in p.read_text(encoding="utf-8", errors="ignore").splitlines():
        s = line.strip()
        if not s or s.startswith("#"):
            continue
        if s.startswith("export "):
            s = s[7:].strip()
        if "=" in s:
            k, v = s.split("=", 1)
            os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))

load_env_file("~/.df_secrets.env")
load_env_file("tool/config.env")

prompt = " ".join(sys.argv[1:]).strip()
if not prompt:
    print("No prompt provided to api_runner")
    sys.exit(1)

ctx_file = pathlib.Path("tool/task_context.md")
files_blob = []
if ctx_file.exists():
    for line in ctx_file.read_text(encoding="utf-8").splitlines():
        if line.startswith("- TARGET: "):
            fp = line.replace("- TARGET: ", "").strip()
            p = pathlib.Path(fp)
            if p.exists() and p.is_file():
                content = p.read_text(encoding="utf-8", errors="ignore")[:14000]
                files_blob.append(f"=== CURRENT FILE: {fp} ===\n{content}\n=== END FILE ===")

full_prompt = (
    prompt + "\n\n" + "\n".join(files_blob) +
    "\n\nCRITICAL OUTPUT FORMAT: Return ONLY modified/created files using exact blocks:\n"
    "<<<FILE: relative/path/to/file.dart>>>\n"
    "<full updated file content>\n"
    "<<<END>>>\n"
)

_agents = pathlib.Path(__file__).resolve().parent.parent / "AGENTS.md"
system_prompt = _agents.read_text(encoding="utf-8") if _agents.exists() else ""

provider = os.environ.get("API_PROVIDER", "gemini").lower()
model = os.environ.get("ACTIVE_MODEL", "gemini-4-hydrogen")

def call_openai_compat(url, api_key, model_name, text):
    messages = [{"role": "user", "content": text}]
    if system_prompt:
        messages.insert(0, {"role": "system", "content": system_prompt})
    headers = {"Content-Type": "application/json"}
    if api_key:
        headers["Authorization"] = f"Bearer {api_key}"
    payload = json.dumps({
        "model": model_name,
        "messages": messages,
        "temperature": 0.1,
    }).encode("utf-8")
    req = urllib.request.Request(url, data=payload, headers=headers, method="POST")
    with urllib.request.urlopen(req, timeout=120) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    return data["choices"][0]["message"]["content"]

def call_gemini_rest(primary_model, text):
    keys_raw = os.environ.get("GEMINI_API_KEYS") or os.environ.get("GEMINI_API_KEY", "")
    keys = [k.strip() for k in keys_raw.split(",") if k.strip()]
    if not keys:
        raise RuntimeError("No GEMINI_API_KEY or GEMINI_API_KEYS configured")

    candidates = []
    for m in (primary_model, *FREE_FALLBACKS):
        if m and m not in candidates and not any(b in m for b in BANNED_MODELS):
            candidates.append(m)

    last_err = None
    for m in candidates:
        for idx, k in enumerate(keys, 1):
            url = f"https://generativelanguage.googleapis.com/v1beta/models/{m}:generateContent"
            body = {"contents": [{"parts": [{"text": text}]}]}
            if system_prompt:
                body["systemInstruction"] = {"parts": [{"text": system_prompt}]}
            payload = json.dumps(body).encode("utf-8")
            req = urllib.request.Request(url, data=payload, headers={"Content-Type": "application/json"}, method="POST")
            req.add_unredirected_header("x-goog-api-key", k)
            try:
                with urllib.request.urlopen(req, timeout=120) as resp:
                    data = json.loads(resp.read().decode("utf-8"))
                return data["candidates"][0]["content"]["parts"][0]["text"]
            except urllib.error.HTTPError as e:
                last_err = e
                if e.code in (403, 429, 503):
                    if idx < len(keys):
                        print(f"[!] {m} key#{idx} -> HTTP {e.code}, rotating key...")
                        continue
                    print(f"[!] {m} unavailable (HTTP {e.code}), switching model...")
                    break
                raise
            except Exception as ex:
                last_err = ex
                print(f"[!] {m} key#{idx} error: {ex}")
                break
    raise last_err or RuntimeError("All Gemini models and keys failed")

endpoints = {
    "openrouter": ("https://openrouter.ai/api/v1/chat/completions", os.environ.get("OPENROUTER_API_KEY", "")),
    "groq": ("https://api.groq.com/openai/v1/chat/completions", os.environ.get("GROQ_API_KEY", "")),
    "deepseek": ("https://api.deepseek.com/chat/completions", os.environ.get("DEEPSEEK_API_KEY", "")),
    "openai": ("https://api.openai.com/v1/chat/completions", os.environ.get("OPENAI_API_KEY", "")),
    "ollama": ("http://127.0.0.1:11434/v1/chat/completions", "ollama"),
}

if provider == "gemini":
    reply = call_gemini_rest(model, full_prompt)
elif provider in endpoints:
    ep_url, ep_key = endpoints[provider]
    if not ep_key and provider != "ollama":
        print(f"Missing API key for provider: {provider}")
        sys.exit(1)
    reply = call_openai_compat(ep_url, ep_key, model, full_prompt)
else:
    print(f"Unsupported API_PROVIDER: {provider}")
    sys.exit(1)

blocks = re.findall(r'<<<FILE:\s*([^\n>]+)>>>\n(.*?)\n<<<END>>>', reply, re.S)
if not blocks:
    print("API_RUNNER_WARNING: No <<<FILE:...>>> blocks returned.")
    sys.exit(1)

allowed_prefixes = ("lib/", "test/", "docs/", "tool/", "assets/")
written = 0
for raw_path, code in blocks:
    rel = raw_path.strip().lstrip("./")
    if ".." in rel or not rel.startswith(allowed_prefixes):
        print(f"BLOCKED_UNSAFE_PATH: {rel}")
        continue
    out_p = pathlib.Path(rel)
    out_p.parent.mkdir(parents=True, exist_ok=True)
    out_p.write_text(code.rstrip() + "\n", encoding="utf-8")
    print(f"API_WROTE: {rel}")
    written += 1

if written == 0:
    sys.exit(1)
