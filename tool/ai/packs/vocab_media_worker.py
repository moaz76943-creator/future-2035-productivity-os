#!/usr/bin/env python3
"""Parallel Sharia-safe commercial vocab image generator with same-tier key rotation."""
import argparse, base64, csv, io, json, os, pathlib, re, sys, urllib.error, urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed

ROOT = pathlib.Path(__file__).resolve().parents[3]
SEC = pathlib.Path.home() / ".df_secrets.env"
POLICY_PATH = ROOT / "packs" / "media_policy.json"
MANIFEST_PATH = ROOT / "packs" / "media_manifest.json"
MEDIA_DIR = ROOT / "packs" / "media"

BANNED_MODELS = ("lite", "2.5", "2.0", "1.5", "argon", "exp")
IMAGE_TIER = ("gemini-nano-banana-2.1", "gemini-3.1-flash-image", "gemini-3-pro-image", "imagen-4.0-generate-001")
VISION_TIER = ("gemini-4-hydrogen", "gemini-3.8-flash", "gemini-3.7-flash", "gemini-3.6-flash")

DEFAULT_DENY_PATTERNS = (
    r"\b(man|woman|boy|girl|child|baby|person|people|human|face|portrait|hand|eye|body|king|queen|soldier|doctor|teacher)\b",
    r"\b(animal|dog|cat|bird|fish|horse|lion|tiger|bear|wolf|fox|monkey|snake|insect|bee|butterfly|spider|whale|shark|cow|sheep|chicken)\b",
    r"\b(angel|devil|demon|ghost|monster|dragon|fairy|god|goddess|idol|statue|cross|church|mosque|temple|monk|priest|nun|prayer|santa|christmas|easter|halloween)\b",
    r"\b(wine|beer|alcohol|vodka|whiskey|bar|pub|gambling|casino|poker|dice|pig|pork|ham|bacon|cigarette|tobacco|guitar|drum|violin|music)\b",
)

def load_secrets():
    if SEC.exists():
        for line in SEC.read_text(encoding="utf-8", errors="ignore").splitlines():
            s = line.strip().removeprefix("export ").strip()
            if "=" in s and not s.startswith("#"):
                k, v = s.split("=", 1)
                os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))

COOLDOWN_KEYS = set()

def get_keys(prefer_image=True):
    numbered = [v for k, v in sorted(os.environ.items()) if re.match(r"^(DF_)?GEMINI_(IMAGE_)?KEY_\d+$", k) and v.strip()]
    img_s = os.environ.get("GEMINI_IMAGE_KEYS", "")
    gen_s = ",".join([os.environ.get("GEMINI_API_KEYS", ""), os.environ.get("GEMINI_API_KEY", ""), os.environ.get("GOOGLE_KEYS_LIST", "")] + numbered)
    sources = [img_s, gen_s] if prefer_image else [gen_s, img_s]
    return list(dict.fromkeys(k.strip() for k in ",".join(sources).split(",") if k.strip()))

def load_policy():
    if POLICY_PATH.exists():
        return json.loads(POLICY_PATH.read_text(encoding="utf-8"))
    data = {"rejected_concepts": [], "deny_regex": list(DEFAULT_DENY_PATTERNS)}
    POLICY_PATH.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return data

def is_concept_allowed(concept, policy):
    c = concept.strip().lower()
    if not c or c in set(policy.get("rejected_concepts", [])):
        return False
    for pat in policy.get("deny_regex", DEFAULT_DENY_PATTERNS):
        if re.search(pat, c, re.I):
            return False
    return True

def collect_eligible_concepts(policy=None, limit=15):
    policy = policy if isinstance(policy, dict) else load_policy()
    seen, concepts = set(), []

    def add(v):
        if not isinstance(v, str):
            return
        c = re.sub(r"\s+", " ", v).strip().lower()
        slug = re.sub(r"[^a-z0-9_-]+", "_", c).strip("_")
        if 2 <= len(c) <= 40 and re.match(r"^[a-z][a-z -]*$", c) and slug and slug not in seen and not (MEDIA_DIR / f"{slug}.webp").exists():
            seen.add(slug)
            if is_concept_allowed(c, policy):
                concepts.append((slug, c))

    def walk(obj):
        if len(concepts) >= limit:
            return
        if isinstance(obj, str):
            add(obj)
        elif isinstance(obj, list):
            for x in obj:
                walk(x)
                if len(concepts) >= limit:
                    return
        elif isinstance(obj, dict):
            for k in ("concept", "en", "english", "word", "term", "front", "source", "text", "title", "lemma", "q"):
                if k in obj:
                    add(obj[k])
            for v in obj.values():
                if isinstance(v, str):
                    add(v)
                elif isinstance(v, (list, dict)):
                    walk(v)
                    if len(concepts) >= limit:
                        return

    for fp in sorted(ROOT.rglob("*.csv")):
        with fp.open("r", encoding="utf-8", errors="ignore") as f:
            for r in csv.DictReader(f):
                for k in ("concept", "en", "english", "word", "term", "front", "source", "text"):
                    if r.get(k):
                        add(r[k])
                if len(concepts) >= limit:
                    return concepts

    for jf in sorted((ROOT / "packs").glob("*.json")) if (ROOT / "packs").exists() else []:
        if jf.name in ("media_policy.json", "media_manifest.json", "index.json", "manifest.json"):
            continue
        try:
            walk(json.loads(jf.read_text(encoding="utf-8", errors="ignore")))
            if len(concepts) >= limit:
                return concepts
        except Exception:
            pass
    return concepts

def rotate_models_then_keys(models, keys, fn):
    for m in models:
        if any(b in m for b in BANNED_MODELS):
            continue
        for idx, k in enumerate(keys, 1):
            if k in COOLDOWN_KEYS:
                continue
            try:
                return fn(m, k), m, idx
            except urllib.error.HTTPError as e:
                if e.code in (400, 403, 429):
                    COOLDOWN_KEYS.add(k)
                    continue
                if e.code == 503:
                    continue
                raise
            except Exception:
                continue
    raise RuntimeError("QUOTA_DEFERRED")

def generate_raw_image(concept, keys):
    pol = load_policy()
    tpl = pol.get(
        "prompt_template",
        "Clean, natural, visually soothing educational flashcard illustration of a single everyday inanimate object or peaceful natural scene representing '{concept}'. "
        "Soft matte daylight colors, gentle low-contrast shading, clear recognizable silhouette, tight centered framing filling 80% of the 1:1 square frame on a clean soft off-white #F8FAFC background. "
        "Original royalty-free artwork. STRICTLY FORBIDDEN: humans, faces, hands, body parts, animals, birds, fish, insects, living creatures, statues, religious symbols, dark or black backgrounds, clutter, text, letters, watermarks."
    )
    prompt = tpl.replace("{concept}", concept)
    def _call(m, k):
        if "imagen" in m:
            url = f"https://generativelanguage.googleapis.com/v1beta/models/{m}:predict"
            body = json.dumps({"instances": [{"prompt": prompt}], "parameters": {"sampleCount": 1, "aspectRatio": "1:1"}}).encode()
            req = urllib.request.Request(url, data=body, headers={"Content-Type": "application/json"}, method="POST")
            req.add_unredirected_header("x-goog-api-key", k)
            with urllib.request.urlopen(req, timeout=60) as r:
                return base64.b64decode(json.loads(r.read())["predictions"][0]["bytesBase64Encoded"])
        url = f"https://generativelanguage.googleapis.com/v1beta/models/{m}:generateContent"
        body = json.dumps({"contents": [{"parts": [{"text": prompt}]}], "generationConfig": {"responseModalities": ["IMAGE"]}}).encode()
        req = urllib.request.Request(url, data=body, headers={"Content-Type": "application/json"}, method="POST")
        req.add_unredirected_header("x-goog-api-key", k)
        with urllib.request.urlopen(req, timeout=60) as r:
            for part in json.loads(r.read())["candidates"][0]["content"]["parts"]:
                if "inlineData" in part and "data" in part["inlineData"]:
                    return base64.b64decode(part["inlineData"]["data"])
        raise RuntimeError("NO_IMAGE_PART")
    return rotate_models_then_keys(IMAGE_TIER, keys, _call)

def vision_sharia_audit(webp_bytes, concept, keys):
    b64 = base64.b64encode(webp_bytes).decode()
    q = (
        f"Audit this image for concept '{concept}'. Reply ONLY 'PASS' or 'FAIL:<reason>'. "
        "FAIL immediately if you see ANY human, face, body part, animal, bird, fish, insect, living creature, statue, religious symbol, dark black background, or embedded text."
    )
    def _audit(m, k):
        url = f"https://generativelanguage.googleapis.com/v1beta/models/{m}:generateContent"
        body = json.dumps({"contents": [{"parts": [{"text": q}, {"inlineData": {"mimeType": "image/webp", "data": b64}}]}]}).encode()
        req = urllib.request.Request(url, data=body, headers={"Content-Type": "application/json"}, method="POST")
        req.add_unredirected_header("x-goog-api-key", k)
        with urllib.request.urlopen(req, timeout=35) as r:
            return json.loads(r.read())["candidates"][0]["content"]["parts"][0]["text"].strip()
    verdict, _, _ = rotate_models_then_keys(VISION_TIER, keys, _audit)
    return verdict.upper().startswith("PASS"), verdict

def to_webp(raw_bytes):
    from PIL import Image
    im = Image.open(io.BytesIO(raw_bytes)).convert("RGB")
    im.thumbnail((320, 320), Image.LANCZOS)
    buf = io.BytesIO()
    im.save(buf, format="WEBP", quality=74, method=6)
    return buf.getvalue()

def process_one(slug, concept, img_keys, vis_keys):
    raw, img_model, k_idx = generate_raw_image(concept, img_keys)
    webp = to_webp(raw)
    ok, verdict = vision_sharia_audit(webp, concept, vis_keys)
    if not ok:
        return ("REJECTED", slug, concept, verdict)
    out = MEDIA_DIR / f"{slug}.webp"
    out.write_bytes(webp)
    return ("OK", slug, concept, f"{img_model}#k{k_idx}")

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--batch", type=int, default=12, help="Concepts per parallel run")
    ap.add_argument("--workers", type=int, default=3, help="Parallel threads")
    args = ap.parse_args()

    load_secrets()
    img_keys = get_keys(prefer_image=True)
    vis_keys = get_keys(prefer_image=False)
    if not img_keys:
        print("NO_KEYS_CONFIGURED")
        sys.exit(0)

    MEDIA_DIR.mkdir(parents=True, exist_ok=True)
    policy = load_policy()
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8")) if MANIFEST_PATH.exists() else {"license": "AI_GENERATED_ROYALTY_FREE_COMMERCIAL", "items": {}}
    todo = collect_eligible_concepts(policy, args.batch)
    if not todo:
        print("MEDIA_SYNC_UP_TO_DATE (0 pending concepts)")
        sys.exit(0)

    rejected = set(policy.get("rejected_concepts", []))
    done = 0
    with ThreadPoolExecutor(max_workers=min(args.workers, len(todo))) as pool:
        futs = {pool.submit(process_one, slug, c, img_keys, vis_keys): (slug, c) for slug, c in todo}
        for fut in as_completed(futs):
            slug, c = futs[fut]
            try:
                status, slug, concept, meta = fut.result()
                if status == "OK":
                    manifest["items"][slug] = {"file": f"packs/media/{slug}.webp", "concept": concept, "model": meta, "audit": "PASS"}
                    done += 1
                    print(f"[MEDIA_OK] {slug}.webp ({meta})")
                else:
                    rejected.add(concept)
                    print(f"[MEDIA_BLOCKED] {concept} -> {meta}")
            except RuntimeError as e:
                if "QUOTA_DEFERRED" in str(e):
                    print(f"[DEFERRED] {slug}: same-tier keys busy, will resume next cycle.")
                else:
                    print(f"[ERR] {slug}: {e}")
            except Exception as ex:
                print(f"[ERR] {slug}: {ex}")

    policy["rejected_concepts"] = sorted(rejected)
    POLICY_PATH.write_text(json.dumps(policy, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    MANIFEST_PATH.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"MEDIA_BATCH_DONE: generated={done}, total_assets={len(manifest['items'])}, blocked={len(rejected)}")

if __name__ == "__main__":
    main()
