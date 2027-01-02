#!/usr/bin/env python3
"""Unified layered & filtered image generator for all Deep Focus agents."""
import argparse, base64, io, json, os, pathlib, re, sys, urllib.error, urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
SEC = pathlib.Path.home() / ".df_secrets.env"

def load_env(path):
    if not path.exists():
        return
    for line in path.read_text(encoding="utf-8", errors="ignore").splitlines():
        s = line.strip()
        if not s or s.startswith("#"):
            continue
        if s.startswith("export "):
            s = s[7:].strip()
        if "=" in s:
            k, v = s.split("=", 1)
            os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))

load_env(SEC)

def get_keys():
    raw = os.environ.get("GEMINI_API_KEYS") or os.environ.get("GEMINI_API_KEY", "")
    return [k.strip() for k in raw.split(",") if k.strip()]

def discover_image_models(api_key):
    url = "https://generativelanguage.googleapis.com/v1beta/models"
    req = urllib.request.Request(url)
    req.add_unredirected_header("x-goog-api-key", api_key)
    with urllib.request.urlopen(req, timeout=20) as r:
        data = json.loads(r.read().decode("utf-8"))
    found = []
    for m in data.get("models", []):
        name = m.get("name", "").replace("models/", "")
        if not any(b in name for b in ("lite", "2.5", "2.0", "1.5")) and ("imagen" in name or ("gemini-" in name and "image" in name)):
            found.append(name)
    def rank(n):
        vm = re.search(r"(?:gemini|imagen)-(\d+(?:\.\d+)?)", n)
        v = float(vm.group(1)) if vm else 0.0
        penalty = -10 if ("lite" in n or "2.5" in n) else 0
        tier = 3 if ("pro" in n or "ultra" in n) else (2 if "preview" not in n else 1)
        return (v + penalty, tier, n)
    return sorted(set(found), key=rank, reverse=True)

def build_filtered_prompt(raw_prompt, layer):
    guardrails = (
        "Strict rules: family-friendly, serene bright Light Futuristic aesthetic, "
        "soft daylight pastel glass palette, NO dark or black backgrounds, "
        "NO human faces, NO people, NO animals, NO embedded text, NO letters, NO watermarks, NO collages."
    )
    if layer == "bg":
        layer_spec = "Layer: full-bleed soft atmospheric background scenery, low visual noise, plenty of clean negative space for UI overlay."
    elif layer == "cutout":
        layer_spec = "Layer: single isolated foreground object centered with generous margin on a pure solid #FFFFFF white background, crisp edges, no drop shadow onto background."
    else:
        layer_spec = "Layer: single clean 1:1 square cinematic photorealistic object/nature scene, centered composition."
    return f"{raw_prompt.strip()}. {layer_spec} {guardrails}"

def call_image_api(model_name, prompt, ratio, keys):
    for idx, k in enumerate(keys, 1):
        try:
            if "imagen" in model_name:
                url = f"https://generativelanguage.googleapis.com/v1beta/models/{model_name}:predict"
                payload = json.dumps({
                    "instances": [{"prompt": prompt}],
                    "parameters": {"sampleCount": 1, "aspectRatio": ratio},
                }).encode("utf-8")
                req = urllib.request.Request(url, data=payload, headers={"Content-Type": "application/json"}, method="POST")
                req.add_unredirected_header("x-goog-api-key", k)
                with urllib.request.urlopen(req, timeout=60) as r:
                    data = json.loads(r.read().decode("utf-8"))
                b64 = data["predictions"][0]["bytesBase64Encoded"]
                return base64.b64decode(b64), idx
            else:
                url = f"https://generativelanguage.googleapis.com/v1beta/models/{model_name}:generateContent"
                payload = json.dumps({
                    "contents": [{"parts": [{"text": f"{prompt} Aspect ratio: {ratio}."}]}],
                    "generationConfig": {"responseModalities": ["IMAGE"]},
                }).encode("utf-8")
                req = urllib.request.Request(url, data=payload, headers={"Content-Type": "application/json"}, method="POST")
                req.add_unredirected_header("x-goog-api-key", k)
                with urllib.request.urlopen(req, timeout=60) as r:
                    data = json.loads(r.read().decode("utf-8"))
                for part in data["candidates"][0]["content"]["parts"]:
                    if "inlineData" in part and "data" in part["inlineData"]:
                        return base64.b64decode(part["inlineData"]["data"]), idx
                raise RuntimeError("No inlineData image returned")
        except urllib.error.HTTPError as e:
            if e.code in (403, 429) and idx < len(keys):
                continue
            raise
    raise RuntimeError("All keys exhausted")

def postprocess_image(raw_bytes, out_path, layer, max_dim):
    out_path.parent.mkdir(parents=True, exist_ok=True)
    try:
        from PIL import Image
        im = Image.open(io.BytesIO(raw_bytes)).convert("RGBA")
        if layer == "cutout":
            px = im.getdata()
            cleaned = []
            for r, g, b, a in px:
                if r > 242 and g > 242 and b > 242:
                    cleaned.append((255, 255, 255, 0))
                elif r > 228 and g > 228 and b > 228:
                    alpha = int(255 * (245 - min(r, g, b)) / 17)
                    cleaned.append((r, g, b, max(0, min(255, alpha))))
                else:
                    cleaned.append((r, g, b, a))
            im.putdata(cleaned)
            bbox = im.getbbox()
            if bbox:
                im = im.crop(bbox)
        w, h = im.size
        if max(w, h) > max_dim:
            scale = max_dim / float(max(w, h))
            im = im.resize((int(w * scale), int(h * scale)), Image.LANCZOS)
        im.save(out_path, format="WEBP", quality=86, method=6)
        return f"WEBP+FILTERED ({im.size[0]}x{im.size[1]}, layer={layer})"
    except ImportError:
        out_path.write_bytes(raw_bytes)
        return "RAW_SAVED (install python-pillow for alpha cutout & WebP compression)"

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("prompt", help="Visual description")
    ap.add_argument("--out", default="assets/images/generated/preview.webp", help="Output WebP path")
    ap.add_argument("--layer", choices=["bg", "cutout", "icon"], default="icon")
    ap.add_argument("--ratio", default="1:1", help="Aspect ratio: 1:1, 9:16, 16:9")
    ap.add_argument("--model", default="auto", help="Image model name or auto")
    ap.add_argument("--max-dim", type=int, default=1100)
    args = ap.parse_args()

    keys = get_keys()
    if not keys:
        print("ERROR: Missing GEMINI_API_KEY in ~/.df_secrets.env")
        sys.exit(1)

    ratio = "9:16" if (args.layer == "bg" and args.ratio == "1:1") else args.ratio
    filtered_prompt = build_filtered_prompt(args.prompt, args.layer)
    candidates = discover_image_models(keys[0]) if args.model == "auto" else [args.model]
    if not candidates:
        print("ERROR: No image generation models found on API key.")
        sys.exit(1)

    for m in candidates:
        try:
            raw_bytes, key_idx = call_image_api(m, filtered_prompt, ratio, keys)
            info = postprocess_image(raw_bytes, pathlib.Path(args.out), args.layer, args.max_dim)
            print(f"IMAGE_OK | model={m} (key#{key_idx}) | out={args.out} | {info}")
            sys.exit(0)
        except Exception as ex:
            print(f"[!] {m} skipped: {ex}")
    print("FAIL: All image models failed.")
    sys.exit(1)

if __name__ == "__main__":
    main()
