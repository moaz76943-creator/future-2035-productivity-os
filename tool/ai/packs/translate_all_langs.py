#!/usr/bin/env python3
"""Generate candidate translations. Provider access is restricted to approved models."""
import argparse
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path
from urllib.parse import urlsplit

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from ai.provider_http import APPROVED_MODELS, open_provider
from master_rows import (AR_RE, ARABIC_SCRIPT_LANGS, ASCII_ONLY_RE, EXCLUDED_LANGS, HEADER,
                         NON_LATIN_LANGS, load_existing_data, load_world_languages,
                         norm_lang, pack_code, read_csv_text, save_master, validate_item)
from master_sync import sync_content_packs
import levels
import rules

BAD_MODEL_TOKENS = (
    "embedding", "imagen", "image", "veo", "tts", "audio", "live", "aqa",
    "robotics", "computer-use", "gemma", "learnlm", "nano", "vision",
    "lyria", "banana", "transcribe", "customtools", "deep-research", "antigravity"
)


class KeyRing:
    def __init__(self, keys: list):
        self.keys = keys
        self.idx = 0

    def current(self) -> str:
        return self.keys[self.idx]

    def rotate(self) -> bool:
        if len(self.keys) <= 1:
            return False
        self.idx = (self.idx + 1) % len(self.keys)
        return True


def collect_keys() -> list:
    keys = []
    seen = set()
    for i in range(1, 20):
        val = os.environ.get(f"DF_GEMINI_KEY_{i}", "").strip()
        if val and val not in seen:
            seen.add(val)
            keys.append(val)
    extra = os.environ.get("GEMINI_API_KEY", "").strip()
    for part in re.split(r"[\s,;]+", extra):
        p = part.strip()
        if p and p not in seen:
            seen.add(p)
            keys.append(p)
    return keys


def http_json(url: str, payload=None, timeout=150, *, api_key):
    parsed = urlsplit(url)
    if (parsed.scheme != "https" or parsed.netloc != "generativelanguage.googleapis.com"
            or parsed.fragment or not re.fullmatch(
                r'/v1beta/models(?:/[a-zA-Z0-9_.-]+:generateContent)?', parsed.path)):
        raise ValueError("Invalid translation endpoint")
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    headers = {"Content-Type": "application/json"} if data is not None else {}
    req = urllib.request.Request(url, data=data, headers=headers)
    req.add_unredirected_header("x-goog-api-key", api_key)
    with open_provider(req, timeout=timeout) as resp:
        return json.loads(resp.read().decode("utf-8"))


def discover_models(ring: KeyRing):
    url = "https://generativelanguage.googleapis.com/v1beta/models?pageSize=200"
    for _ in ring.keys:
        try:
            response = http_json(url, timeout=30, api_key=ring.current())
            usable = {row["name"].removeprefix("models/"): row
                      for row in response.get("models", [])
                      if "generateContent" in row.get("supportedGenerationMethods", [])}
            return [((len(APPROVED_MODELS) - i,), name, usable[name].get("displayName", name))
                    for i, name in enumerate(APPROVED_MODELS) if name in usable]
        except (OSError, KeyError, ValueError, TypeError):
            ring.rotate()
    raise RuntimeError("Could not list translation models") from None


def call_gemini(ring: KeyRing, model: str, prompt: str):
    if model not in APPROVED_MODELS:
        raise ValueError("Unapproved model")
    payload = {
        "contents": [{"role": "user", "parts": [{"text": prompt}]}],
        "generationConfig": {
            "temperature": 0.1,
            "maxOutputTokens": 16384,
            "responseMimeType": "application/json",
        },
    }
    backoff = 3
    rotated_count = 0
    max_attempts = max(8, len(ring.keys) * 2)

    for attempt in range(max_attempts):
        url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
        try:
            res = http_json(url, payload=payload, timeout=150, api_key=ring.current())
            cands = res.get("candidates") or []
            if not cands:
                raise RuntimeError("No candidates")
            parts = cands[0].get("content", {}).get("parts", [])
            texts = [p.get("text", "") for p in parts if isinstance(p, dict) and not p.get("thought") and p.get("text")]
            raw = "\n".join(texts).strip()
            raw = re.sub(r"^```(?:json)?\s*|\s*```$", "", raw, flags=re.I | re.S).strip()
            m = re.search(r"(\[.*\])", raw, flags=re.S)
            if not m:
                raise ValueError("No JSON array")
            return json.loads(m.group(1))
        except urllib.error.HTTPError as e:
            e.close()
            if e.code in (429, 403):
                if rotated_count < len(ring.keys) - 1 and ring.rotate():
                    rotated_count += 1
                    time.sleep(0.3)
                    continue
                raise RuntimeError(f"HTTP {e.code} on {model} (all keys)")
            if e.code in (500, 502, 503, 504) and attempt < 3:
                time.sleep(min(backoff, 10))
                backoff = min(backoff * 2, 10)
                continue
            raise RuntimeError(f"HTTP {e.code} on {model}")
        except Exception:
            if attempt < 2:
                time.sleep(3)
                continue
            raise


def build_prompt(lang: str, native_name: str, items: list, retry_notes=None):
    pron_rule = "Leave pron empty. Never include phonetic spellings or IPA."
    extra = f"\nPrevious errors to FIX strictly:\n{retry_notes}\n" if retry_notes else ""
    compact = [{"i": idx, "pos": r[3], "topic": f"{r[4]}/{r[5]}", "ar": r[6], "en": r[7]} for idx, r in items]
    fmt_example = '[{"i": 1, "target": "<word>", "pron": ""}]'
    return (
        f"You are an expert lexicographer building a verified vocabulary database for language code '{lang}' ({native_name}).\n"
        f"Translate EVERY item below accurately into natural, everyday '{lang}' ({native_name}) matching its part of speech (pos), topic, Arabic meaning (ar), and English reference (en).\n"
        "STRICT RULES:\n"
        f"1. Output ONLY a JSON array matching: {fmt_example}\n"
        "2. Every single input index 'i' MUST appear exactly once.\n"
        f"3. 'target' MUST be in the authentic native script of '{lang}' (never copy English or Arabic unless genuinely standard in that script).\n"
        "4. Give ONE clean natural word/phrase in 'target' (no explanations, notes, or slashes).\n"
        f"5. {pron_rule}\n"
        f"{extra}"
        "INPUT:\n" + json.dumps(compact, ensure_ascii=False)
    )


def translate_language(ring: KeyRing, models: list, lang: str, native: str, en_concepts: list, store: dict, batch_size: int, delay: float):
    existing = store[lang]
    used_ids = {r[1] for r in existing.values()}
    next_id = len(existing) + 1
    missing = [r for r in en_concepts if (r[4].lower(), r[5].lower(), r[6]) not in existing]
    if not missing:
        return 0, 0
    missing = [row for row in missing if not (rules.BANNED.search(row[7]) or rules.screen(row[7])
               or rules.BANNED_AR.search(row[6]) or rules.cell_screen(row[6]))]
    remaining = max(0, levels.lang_cap(pack_code(lang))['max_items'] - len(existing))
    missing.sort(key=lambda r: (r[4].lower(), r[5].lower(), r[1]))
    missing = missing[:remaining]
    added = failed = 0
    model_idx = 0

    for start in range(0, len(missing), batch_size):
        chunk = list(enumerate(missing[start:start + batch_size], start=1))
        pending = dict(chunk)
        retry_notes = None

        for _ in range(3):
            if not pending:
                break
            req_items = sorted(pending.items())
            prompt = build_prompt(lang, native, req_items, retry_notes)
            data = None
            while model_idx < len(models):
                try:
                    data = call_gemini(ring, models[model_idx], prompt)
                    break
                except Exception as e:
                    if model_idx + 1 < len(models):
                        print(f"    ! {models[model_idx]} failed ({type(e).__name__}), switching to {models[model_idx+1]}")
                        model_idx += 1
                    else:
                        print(f"    ! Batch error: {type(e).__name__}")
                        break
            if not isinstance(data, list):
                break
            by_i = {}
            for item in data:
                if not isinstance(item, dict) or type(item.get("i")) is not int:
                    continue
                index = item["i"]
                if index in pending:
                    by_i[index] = item if index not in by_i else None
            next_pending = {}
            errs = []
            for idx, en_row in req_items:
                got = by_i.get(idx)
                if not got:
                    next_pending[idx] = en_row
                    errs.append(f"i={idx} ({en_row[7]}): missing")
                    continue
                ok, res = validate_item(lang, got.get("target"), "")
                if ok and rules.finance_term(res[0], en_row[7]):
                    ok, res = False, 'screened term'
                if not ok:
                    next_pending[idx] = en_row
                    errs.append(f"i={idx} ({en_row[7]}): {res}")
                    continue
                t_val, p_val = res
                k = (en_row[4].lower(), en_row[5].lower(), en_row[6])
                while True:
                    wid = f"{lang.replace('-', '_')}_{next_id:04d}"
                    next_id += 1
                    if wid not in used_ids:
                        used_ids.add(wid)
                        break
                existing[k] = [lang, wid, en_row[2], en_row[3], en_row[4], en_row[5], en_row[6], t_val, p_val]
                added += 1
            pending = next_pending
            retry_notes = "\n".join(errs[:15]) if errs else None
            ring.rotate()
            time.sleep(delay)

        failed += len(pending)
    return added, failed


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default=".")
    ap.add_argument("--out", default="/tmp/master_all.csv")
    ap.add_argument("--model", default="")
    ap.add_argument("--langs", default="")
    ap.add_argument("--max-langs", type=int, default=0)
    ap.add_argument("--batch-size", type=int, default=50)
    ap.add_argument("--delay", type=float, default=0.5)
    ap.add_argument("--push-packs", action="store_true")
    args = ap.parse_args()

    historical = Path(args.repo).resolve() / 'packs'
    if any(Path(args.out).resolve().is_relative_to(historical / folder)
           for folder in ('backup', 'seed', 'hand', 'held')):
        sys.exit("Use a separate output file to preserve the source packs")
    if args.batch_size <= 0 or args.delay < 0:
        sys.exit("Batch size must be positive and delay must be nonnegative")
    keys = collect_keys()
    print(f"Loaded {len(keys)} Gemini API key(s)")
    if not keys:
        sys.exit("No Gemini keys found in environment (DF_GEMINI_KEY_1..9 / GEMINI_API_KEY)")

    store = load_existing_data(args.repo, args.out)
    total = save_master(store, args.out)
    en_concepts = list(store.get("en", {}).values())
    print(f"Initial merged master_all.csv: {total} rows across {len(store)} langs (en={len(en_concepts)})")
    if not en_concepts:
        sys.exit("ERROR: English baseline (en) not found!")

    ring = KeyRing(keys)
    cands = discover_models(ring)
    if not cands:
        sys.exit("No live Gemini/Neon models available.")
    ranked = [c[1] for c in cands]
    if args.model:
        pin = args.model.removeprefix("models/")
        if pin not in ranked:
            sys.exit("Requested model is unavailable or unapproved")
        ranked = [pin] + [m for m in ranked if m != pin]
    print(f"Active model: {ranked[0]} (fallbacks: {', '.join(ranked[1:4])})")

    world = load_world_languages(args.repo)
    targets = [norm_lang(x) for x in args.langs.split(",") if x.strip()] if args.langs else sorted(world.keys())
    targets = [t for t in targets if t in world and t.split("-")[0] not in EXCLUDED_LANGS | {"en", "ar"}]

    todo = [t for t in targets if len(store[t]) < len(en_concepts)]
    if args.max_langs > 0:
        todo = todo[:args.max_langs]
    print(f"Target languages: {len(targets)} | Remaining in this run: {len(todo)}")

    for idx, lang in enumerate(todo, 1):
        native = world.get(lang, lang)
        before = len(store[lang])
        added, failed = translate_language(ring, ranked[:4], lang, native, en_concepts, store, args.batch_size, args.delay)
        save_master(store, args.out)
        after = len(store[lang])
        print(f"  [{idx}/{len(todo)}] {lang:6s} ({native}): {before} -> {after}/{len(en_concepts)} (+{added}, failed={failed})")

    if args.push_packs:
        sync_content_packs(args.repo, args.out, store, push=True)

    final_total = save_master(store, args.out)
    print(f"DONE! Unified master_all.csv: {final_total} rows across {len(store)} languages.")


if __name__ == "__main__":
    main()
