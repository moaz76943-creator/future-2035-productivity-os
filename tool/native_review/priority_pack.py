#!/usr/bin/env python3
"""Highest-priority native-review pack from the 2026-12-31 periodic review.

Re-extracts every item behind the periodic localization review counts
(2026-12-31: 719 identical-to-English + 308 UNKNOWN) from primary
sources: ARB + languages.json + packs/hand in this repo, and the
shipped content-v2 packs via --content-dir.
Classification mirrors tool/l10n_periodic/review.py exactly; totals are
asserted against the periodic report and any drift is printed, not hidden.

Output: one pack per locale (81/81, CSV+JSON) ranked by learner impact,
each item with a specific accept/replace/reject/note question. Non-live
hand items (no reviewer among the 81) go to a separate owner file.
No IPA/pronunciation is added; flagged current text is quoted as evidence.
Nothing is sent to anyone. Naturalness stays UNKNOWN in 81/81.
"""
import argparse, collections, csv, gzip, hashlib, io, json, pathlib, re
import sys, time

ROOT = pathlib.Path(__file__).resolve().parents[2]
REPO = ROOT
CONTENT = None  # set from --content-dir in main()
COMMIT = "working-tree"
OUT = None  # set from --out in main()
BANNED_TERMS = ("prayer", "mosque", "church", "temple", "synagogue",
                "ramadan", "christmas", "alcohol", "wine", "beer", "vodka",
                "whisky", "pork", "gambling", "casino", "lottery", "dating",
                "boyfriend", "girlfriend", "kiss", "romance", "romantic",
                "horoscope", "astrology", "tarot")
BANNED_RE = re.compile(r"\b(" + "|".join(BANNED_TERMS) + r")\b", re.I)
PLACEHOLDER = re.compile(r"(?<![A-Za-z0-9_=])\{\s*([A-Za-z_][A-Za-z0-9_]*)"
                         r"\s*(?:,|\})")
LETTER = re.compile(r"[^\W\d_]", re.UNICODE)
IPA_RE = re.compile("[\u0250-\u02af]")
IPA_ALLOWED = {"az": {"ə", "Ə"}}
RTL_SCRIPTS = {"Arab", "Hebr"}
SCRIPT_RANGES = {
    "Latn": [(0x41, 0x5A), (0x61, 0x7A), (0xC0, 0x24F)],
    "Arab": [(0x600, 0x6FF), (0x750, 0x77F), (0x8A0, 0x8FF),
             (0xFB50, 0xFDFF), (0xFE70, 0xFEFF)],
    "Armn": [(0x530, 0x58F)], "Beng": [(0x980, 0x9FF)],
    "Cyrl": [(0x400, 0x4FF)], "Deva": [(0x900, 0x97F)],
    "Geor": [(0x10A0, 0x10FF)], "Grek": [(0x370, 0x3FF)],
    "Gujr": [(0xA80, 0xAFF)], "Guru": [(0xA00, 0xA7F)],
    "Hans": [(0x4E00, 0x9FFF)], "Hant": [(0x4E00, 0x9FFF)],
    "Jpan": [(0x3040, 0x30FF), (0x4E00, 0x9FFF)],
    "Knda": [(0xC80, 0xCFF)], "Kore": [(0x1100, 0x11FF), (0xAC00, 0xD7AF)],
    "Mlym": [(0xD00, 0xD7F)], "Sinh": [(0xD80, 0xDFF)],
    "Taml": [(0xB80, 0xBFF)], "Telu": [(0xC00, 0xC7F)],
    "Thai": [(0xE00, 0xE7F)]}
CONTENT_DIR = {"pa_Arab": "pa-Arab-PK", "tg": "tg-TJ"}
CONTENT_FILES = ("words", "verbs_index", "sentences", "verbs_tier1",
                 "verbs_tier2", "verbs_tier3", "verbs_tier4", "collocations",
                 "common_errors", "conversations", "exercises", "goal_tracks",
                 "graded_texts", "grammar", "idioms", "letters", "levels",
                 "listening", "numbers_time", "prepositions", "stories",
                 "synonyms_antonyms", "word_families")
EXPECTED = {"arb_identical_to_english": 719, "arb_no_own_script": 48,
            "content_banned_term_hit": 91, "hand_banned_term_hit": 29,
            "hand_nonlive_ipa_range_letters": 140}
SURFACE = re.compile(r"notif|onboard|semantics|accessib|settings|paywall|"
                     r"permission|error|empty|dialog|confirm|delete", re.I)

QUESTIONS = {
    "content_banned_term_hit":
        "This shipped learning content was flagged by the clean-content "
        "filter. Is the flagged word a real clean-content problem in your "
        "language, or a false alarm (different meaning/spelling)? "
        "accept = false alarm, keep as is (say why in note); "
        "replace = write clean text with the same learning meaning; "
        "reject = remove this item from the app (say why); "
        "note = unsure / depends on context (say what you need).",
    "arb_identical_to_english":
        "This app text is identical to the English source. Is it truly the "
        "same natural word/phrase in your exact dialect, or untranslated "
        "English fallback? accept = truly identical (write identical-ok in "
        "note); replace = write the natural text for your dialect, keeping "
        "every {placeholder} exactly; reject = this text should not appear "
        "(say why); note = unsure (say what context you need).",
    "arb_no_own_script":
        "This app text contains no letter of your language's script. Is "
        "that correct (brand name / genuine loanword written this way), or "
        "should it be written in your script? accept = correct as is (say "
        "why in note); replace = write it in your script/dialect, keeping "
        "every {placeholder} exactly; reject = should not appear (say "
        "why); note = unsure.",
    "hand_banned_term_hit":
        "This source word-list entry was flagged by the clean-content "
        "filter. Is it a real clean-content problem in your language, or a "
        "false alarm? accept = false alarm, keep (say why in note); "
        "replace = write a clean equivalent; reject = remove the entry "
        "(say why); note = unsure.",
    "hand_nonlive_ipa_range_letters":
        "OWNER/MECHANICAL ONLY - not for a native reviewer of the 81: "
        "non-live language source cell containing hooked/open letters. "
        "Decide: orthography of that language (keep, stays unshipped) or "
        "transliteration to purge before any future use. UNKNOWN until "
        "decided; do not guess a replacement.",
}


def git_show(path):
    """Read a repo file from the working tree (name kept from the ops
    original, which extracted a pinned commit read-only)."""
    return (REPO / path).read_text("utf-8")


def script_present(script, text):
    return any(lo <= ord(c) <= hi for c in text
               for lo, hi in SCRIPT_RANGES.get(script, []))


def impact(cat, key, current, section=""):
    """Transparent learner-impact score; higher = review first."""
    if cat == "content_banned_term_hit":
        return 100 + (5 if section in ("words", "sentences") else 0)
    if cat == "arb_identical_to_english":
        score = 70
        bare = PLACEHOLDER.sub("", current)
        if len(bare) >= 40:
            score += 15
        elif len(bare) >= 20:
            score += 8
        if PLACEHOLDER.search(current):
            score += 5
        if SURFACE.search(key):
            score += 5
        return score
    if cat == "arb_no_own_script":
        return 20 if current.strip() == "Deep Focus" else 60
    if cat == "hand_banned_term_hit":
        return 50
    return 10


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--langs", help="pilot subset, comma codes")
    ap.add_argument("--content-dir", type=pathlib.Path, required=True,
                    help="content-v2 folder of a content-packs checkout")
    ap.add_argument("--out", type=pathlib.Path, required=True)
    ap.add_argument("--base-label", default="working-tree")
    ap.add_argument("--expect-periodic", action="store_true",
                    help="assert 2026-12-31 periodic counts exactly")
    args = ap.parse_args()
    global CONTENT, OUT, COMMIT
    CONTENT, OUT, COMMIT = args.content_dir, args.out, args.base_label
    OUT.mkdir(parents=True, exist_ok=True)
    t0 = time.time()
    langs = json.loads(git_show("lib/l10n/languages.json"))
    assert len(langs) == 81, len(langs)
    for lang in langs:
        lang["direction"] = "rtl" if lang["script"] in RTL_SCRIPTS else "ltr"
    live = {l["code"] for l in langs}
    by_code = {l["code"]: l for l in langs}
    wanted = set(args.langs.split(",")) if args.langs else None

    def arb(code):
        data = json.loads(git_show(f"lib/l10n/app_{code}.arb"))
        return {k: v for k, v in data.items()
                if not k.startswith("@") and isinstance(v, str)}, data

    en, en_raw = arb("en")
    context = {k[1:]: v.get("description", "") for k, v in en_raw.items()
               if k.startswith("@") and not k.startswith("@@")
               and isinstance(v, dict)}
    items = []          # reviewer items (live 81)
    owner_items = []    # non-live hand items
    counts = collections.Counter()

    def add(lang_code, cat, kind, key, source, current, ctx, section=""):
        counts[cat] += 1
        lang = by_code.get(lang_code)
        item = {
            "item_id": f"{lang_code}:{cat}:{key}", "lang": lang_code,
            "tag": lang["tag"] if lang else lang_code,
            "native_name": lang["native"] if lang else "",
            "script": lang["script"] if lang else "",
            "direction": lang["direction"] if lang else "",
            "kind": kind, "category": cat, "key": key,
            "impact": impact(cat, key, current, section),
            "question": QUESTIONS[cat], "source_en": source,
            "current": current, "context": ctx,
            "placeholders": sorted(set(PLACEHOLDER.findall(source))),
            "decision": "", "replacement": "", "note": "",
            "naturalness": "UNKNOWN"}
        (items if lang else owner_items).append(item)

    # --- ARB: identical-to-English (719) + no-own-script (48) ---
    for lang in langs:
        code = lang["code"]
        if wanted and code not in wanted and code != "en":
            continue
        values, _ = arb(code)
        for key, value in values.items():
            if (lang["script"] != "Latn"
                    and len(LETTER.findall(PLACEHOLDER.sub("", value))) > 3
                    and not script_present(lang["script"], value)):
                add(code, "arb_no_own_script", "ui", key, en.get(key, ""),
                    value, context.get(key, ""))
            if code == "en" or key not in en:
                continue
            bare = PLACEHOLDER.sub("", value)
            if (value == en[key] and not code.startswith("en")
                    and len(LETTER.findall(bare)) > 3
                    and value != "Deep Focus"):
                add(code, "arb_identical_to_english", "ui", key, en[key],
                    value, context.get(key, ""))

    # --- packs/hand: banned hits (29) + non-live IPA-range (140) ---
    listing = sorted(str(p.relative_to(REPO))
                     for p in (REPO / "packs/hand").glob("*.csv"))
    for path in listing:
        rows = list(csv.DictReader(io.StringIO(git_show(path))))
        fname = path.rsplit("/", 1)[-1]
        for idx, row in enumerate(rows):
            if (row.get("rule") or "").strip() == "pronunciation":
                continue
            en_cell = (row.get("en") or "").strip()
            for col, cell in row.items():
                if cell is None or not cell.strip():
                    continue
                if col not in live and col not in ("en", "branch"):
                    ipa = set(IPA_RE.findall(cell)) - \
                        IPA_ALLOWED.get(col, set())
                    if ipa:
                        add(col, "hand_nonlive_ipa_range_letters", "hand",
                            f"{fname}:row{idx + 2}", en_cell, cell,
                            f"packs/hand/{fname} column {col}")
                if col != "en" and cell.isascii() and BANNED_RE.search(cell):
                    add(col, "hand_banned_term_hit", "hand",
                        f"{fname}:row{idx + 2}", en_cell, cell,
                        f"packs/hand/{fname} column {col}")

    # --- content-v2: banned hits (91), field path kept ---
    def walk(obj, path=""):
        if isinstance(obj, str):
            yield path, obj
        elif isinstance(obj, dict):
            for k, v in obj.items():
                yield from walk(v, f"{path}.{k}" if path else k)
        elif isinstance(obj, list):
            for i, v in enumerate(obj):
                yield from walk(v, f"{path}[{i}]")

    for lang in langs:
        code = lang["code"]
        if wanted and code not in wanted:
            continue
        folder = CONTENT / CONTENT_DIR.get(code, code)
        for name in CONTENT_FILES:
            path = folder / f"{name}.jsonl.gz"
            if name == "letters" and lang["script"] == "Latn":
                continue
            with gzip.open(path, "rt", encoding="utf-8") as fh:
                for line in fh:
                    low = line.lower()
                    if not any(t in low for t in BANNED_TERMS):
                        continue  # prefilter: no banned term, no parse
                    row = json.loads(line)
                    rid = next((row[k] for k in row
                                if k == "id" or k.endswith("_id")), "?")
                    for field, text in walk(row):
                        if text.isascii() and BANNED_RE.search(text):
                            add(code, "content_banned_term_hit", "content",
                                f"{name}:{rid}:{field}", "", text,
                                f"shipped content-v2 {code}/{name} {rid}",
                                section=name)

    # --- merge same lang+key across ARB categories, rank, write ---
    merged, seen = [], {}
    for item in items:
        ident = (item["lang"], item["kind"], item["key"])
        if ident in seen and item["kind"] == "ui":
            prev = seen[ident]
            prev["category"] += "+" + item["category"]
            prev["question"] += " ALSO: " + item["question"]
            prev["impact"] = max(prev["impact"], item["impact"]) + 5
            continue
        seen[ident] = item
        merged.append(item)
    for rank_items in (merged, owner_items):
        rank_items.sort(key=lambda i: (-i["impact"], -len(i["current"]),
                                       i["lang"], i["key"]))

    fields = ("rank_in_lang", "item_id", "lang", "tag", "native_name",
              "script", "direction", "kind", "category", "key", "impact",
              "question", "source_en", "current", "context", "placeholders",
              "decision", "replacement", "note", "naturalness")
    per_lang = {}
    pack_dir = OUT / ("packs_pilot" if wanted else "packs")
    pack_dir.mkdir(exist_ok=True)
    for lang in langs:
        code = lang["code"]
        if wanted and code not in wanted:
            continue
        mine = [i for i in merged if i["lang"] == code]
        for rank, item in enumerate(mine, 1):
            item["rank_in_lang"] = rank
        digest = hashlib.sha256(json.dumps(
            [{k: i[k] for k in ("item_id", "source_en", "current")}
             for i in mine], ensure_ascii=False,
            sort_keys=True).encode()).hexdigest()
        meta = {"lang": code, "tag": lang["tag"], "native": lang["native"],
                "english": lang["english"], "script": lang["script"],
                "direction": lang["direction"],
                "base": lang.get("base", ""),
                "base_pack_items": (sum(1 for i in merged
                                        if i["lang"] == lang["base"])
                                    if lang.get("base") else 0),
                "items": len(mine), "digest": digest,
                "naturalness": "UNKNOWN", "base_commit": COMMIT,
                "instructions": "Fill decision (accept/replace/reject/"
                "note), replacement (only for replace), note (required "
                "for reject/note). Keep {placeholder} exact. Own script "
                "only; no pronunciation/transliteration. Unsure = note, "
                "never guess. Partial packs welcome."}
        per_lang[code] = meta
        (pack_dir / f"{code}.json").write_text(json.dumps(
            {"meta": meta, "items": mine}, ensure_ascii=False, indent=1),
            encoding="utf-8")
        with (pack_dir / f"{code}.csv").open("w", encoding="utf-8",
                                             newline="") as fh:
            writer = csv.DictWriter(fh, fieldnames=fields,
                                    extrasaction="ignore")
            writer.writeheader()
            for item in mine:
                row = dict(item)
                row["placeholders"] = " ".join(item["placeholders"])
                writer.writerow(row)
    if not wanted:
        with (OUT / "owner_nonlive_hand.csv").open("w", encoding="utf-8",
                                                   newline="") as fh:
            writer = csv.DictWriter(fh, fieldnames=fields,
                                    extrasaction="ignore")
            writer.writeheader()
            for rank, item in enumerate(owner_items, 1):
                item["rank_in_lang"] = rank
                row = dict(item)
                row["placeholders"] = " ".join(item["placeholders"])
                writer.writerow(row)
        (OUT / "manifest.json").write_text(json.dumps({
            "base_commit": COMMIT, "counts": dict(counts),
            "expected": EXPECTED, "reviewer_items": len(merged),
            "owner_items": len(owner_items), "per_lang": per_lang,
            "naturalness": "UNKNOWN in 81/81"}, ensure_ascii=False,
            indent=1), encoding="utf-8")
    print(f"counts={dict(counts)}")
    print(f"expected={EXPECTED}")
    print(f"match={dict(counts) == EXPECTED} reviewer_items={len(merged)} "
          f"owner_items={len(owner_items)} langs={len(per_lang)} "
          f"secs={time.time() - t0:.1f}")
    for code in sorted(per_lang, key=lambda c: -per_lang[c]["items"])[:12]:
        print(code, per_lang[code]["items"])
    return 0 if wanted or not args.expect_periodic or dict(counts) == EXPECTED else 1


if __name__ == "__main__":
    raise SystemExit(main())
