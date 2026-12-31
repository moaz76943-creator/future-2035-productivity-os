#!/usr/bin/env python3
"""Core guards for native-speaker review packs (Deep Focus, 81 locales).

Preparation only: no native speaker has reviewed anything through this
tool yet, and naturalness stays UNKNOWN until one does. The library is
pure stdlib so a reviewer pack can be built and checked anywhere.

What it guarantees mechanically (not linguistically):
- every pack is built from lib/l10n/languages.json, so language, dialect,
  script and direction come from the project source, never from a guess;
- a replacement can never drop or invent a {placeholder}, break ICU
  braces, smuggle IPA, fall back to the English source, use the wrong
  script, or pass the clean-content filter;
- a stale pack (current text changed since export) is refused on import.
"""
import csv
import functools
import hashlib
import io
import json
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parents[2]
DECISIONS = ("accept", "reject", "replace", "note")
RTL_SCRIPTS = {"Arab", "Hebr"}
BANNED_BASES = {"he", "iw", "syr", "aii", "ber", "zgh", "tzm", "shi", "rif"}

# Unicode ranges per ISO 15924 script used by the live 81. A replacement
# in a non-Latin locale must contain at least one character of its own
# script, so a Latin transliteration cannot slip in as a "translation".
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
    "Thai": [(0xE00, 0xE7F)],
}
# IPA Extensions block. Azerbaijani orthography legitimately uses schwa,
# so it is allowed for az only; everywhere else these letters mean IPA
# or transliteration, both banned in Deep Focus.
IPA_RANGE = (0x250, 0x2AF)
IPA_ALLOWED = {"az": {"ə", "Ə"}}
# Clean-content guard for replacements: explicit terms only, word-boundary
# matched. This is a mechanical backstop, not a meaning review; the human
# reviewer and the owner filter still decide borderline cases.
BANNED_TERMS = (
    "prayer", "mosque", "church", "temple", "synagogue", "ramadan",
    "christmas", "alcohol", "wine", "beer", "vodka", "whisky", "pork",
    "gambling", "casino", "lottery", "dating", "boyfriend", "girlfriend",
    "kiss", "romance", "romantic", "horoscope", "astrology", "tarot",
)
BANNED_AR = ("حضرتك",)  # owner rule: 0 occurrences in Arabic, ever
_PLACEHOLDER = re.compile(r"\{\s*([A-Za-z_][A-Za-z0-9_]*)\s*(,|\})")
_ICU_HEAD = re.compile(r"\{\s*(\w+)\s*,\s*(plural|select)\s*,")


def load_languages(root=ROOT):
    langs = json.loads((root / "lib/l10n/languages.json").read_text("utf-8"))
    for lang in langs:
        if lang["code"].split("_")[0] in BANNED_BASES:
            raise ValueError(f"banned language in live scope: {lang['code']}")
        lang["direction"] = "rtl" if lang["script"] in RTL_SCRIPTS else "ltr"
    return langs


@functools.lru_cache(maxsize=None)
def load_arb(code, root=ROOT):
    """ARB strings for a locale. Cached; callers must not mutate."""
    path = root / f"lib/l10n/app_{code}.arb"
    if not path.exists():
        return {}
    data = json.loads(path.read_text("utf-8"))
    return {k: v for k, v in data.items()
            if not k.startswith("@") and isinstance(v, str)}


def arb_context(root=ROOT):
    data = json.loads((root / "lib/l10n/app_en.arb").read_text("utf-8"))
    return {k[1:]: v.get("description", "") for k, v in data.items()
            if k.startswith("@") and not k.startswith("@@")
            and isinstance(v, dict)}


def placeholders(text):
    """Placeholder/ICU argument names, same semantics as check_l10n.py:
    branch literal text inside an ICU construct is not a placeholder."""
    names, depth = set(), 0
    text = text or ""
    for i, ch in enumerate(text):
        if ch == "{":
            if depth % 2 == 0:
                match = _PLACEHOLDER.match(text, i)
                if match:
                    names.add(match.group(1))
            depth += 1
        elif ch == "}":
            depth -= 1
    return names


def icu_signature(text):
    """(kind, argument, branch names) per ICU construct, in order.
    A replacement must keep this identical: translating a branch name
    would silently fall through to 'other' at runtime."""
    signature = []
    for head in _ICU_HEAD.finditer(text or ""):
        branches, depth, buf = [], 1, ""
        for ch in text[head.end():]:
            if ch == "{":
                if depth == 1:
                    branches.append(buf.strip())
                    buf = ""
                depth += 1
            elif ch == "}":
                depth -= 1
                if depth == 0:
                    break
            elif depth == 1:
                buf += ch
        signature.append((head.group(2), head.group(1), tuple(branches)))
    return signature


def _in_ranges(ch, ranges):
    return any(lo <= ord(ch) <= hi for lo, hi in ranges)


def replacement_problems(lang, source_en, current, replacement, note=""):
    """Mechanical guards on one reviewer replacement. Returns problems."""
    problems = []
    text = (replacement or "").strip()
    if not text:
        return ["replace decision without replacement text"]
    want = placeholders(source_en) or placeholders(current)
    if placeholders(text) != want:
        problems.append(
            f"placeholder mismatch: want {sorted(want)}, "
            f"got {sorted(placeholders(text))}")
    if text.count("{") != text.count("}"):
        problems.append("unbalanced ICU braces")
    # Compare with the current locale text, not English: plural
    # categories are locale-specific (Arabic zero/one/two/few/many).
    want_icu = icu_signature(current) or icu_signature(source_en)
    if icu_signature(text) != want_icu:
        problems.append(
            "ICU structure changed (kind/argument/branch names must "
            "match the current locale text; translate branch text only)")
    allowed = IPA_ALLOWED.get(lang["code"], set())
    ipa = sorted({c for c in text
                   if IPA_RANGE[0] <= ord(c) <= IPA_RANGE[1]} - allowed)
    if ipa:
        problems.append(f"IPA/transliteration characters: {''.join(ipa)}")
    if lang["script"] != "Latn" and "latin-ok" not in note:
        ranges = SCRIPT_RANGES.get(lang["script"], [])
        if ranges and not any(_in_ranges(c, ranges) for c in text):
            problems.append(
                f"no {lang['script']} character: wrong script or "
                "transliteration (add 'latin-ok' to note only for a "
                "genuine brand/loanword the owner approved)")
    if not lang["code"].startswith("en") and source_en \
            and text == source_en.strip() and "identical-ok" not in note:
        problems.append("replacement is the English source (fallback); "
                        "add 'identical-ok' to note only if truly identical")
    low = text.lower()
    for term in BANNED_TERMS:
        if re.search(rf"\b{re.escape(term)}\b", low):
            problems.append(f"clean-content filter: '{term}'")
    if lang["code"] == "ar":
        for term in BANNED_AR:
            if term in text:
                problems.append(f"banned Arabic form: {term}")
    return problems


def decision_problems(lang, item, decision, replacement, note):
    problems = []
    if decision not in DECISIONS:
        return [f"unknown decision '{decision}' (use {DECISIONS} or empty)"]
    if decision == "replace":
        problems += replacement_problems(
            lang, item.get("source_en", ""), item.get("current", ""),
            replacement, note)
    elif decision in ("reject", "note") and not (note or "").strip():
        problems.append(f"'{decision}' decision needs a note saying why")
    elif decision == "accept" and (replacement or "").strip():
        problems.append("'accept' with replacement text: use 'replace'")
    return problems


def parse_doubtful(path, live_codes):
    """Parse DOUBTFUL_WORDS.md table rows: | id | branch | en | lang | variants |.

    Rows without a live language column (e.g. the religious-concepts
    section, which is an owner decision, not review material) and rows
    for non-live languages are skipped and counted, never guessed at.
    """
    rows, skipped = [], 0
    for line in pathlib.Path(path).read_text("utf-8").splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) != 5 or not re.fullmatch(r"W\d+", cells[0]):
            continue
        wid, branch, en, lang, variants = cells
        if lang not in live_codes:
            skipped += 1
            continue
        rows.append({"key": wid, "branch": branch, "source_en": en,
                     "lang": lang, "current": variants})
    return rows, skipped


def sample_rank(lang_code, key):
    return hashlib.sha256(f"{lang_code}:{key}".encode()).hexdigest()


def build_items(lang, en_arb, context, doubtful, cap, root=ROOT):
    """Prioritised review items for one locale.

    P1 doubtful words, P2 placeholder strings (breakage risk),
    P3 strings identical to English (possible fallback), P4 a
    deterministic stratified sample of the rest. Variant locales review
    their delta keys plus inherited base text, marked as inherited so
    the reviewer judges the dialect, not the base language.
    """
    own = load_arb(lang["code"], root)
    base = load_arb(lang["base"], root) if lang.get("base") else {}
    items, seen = [], set()

    def add(kind, key, source, current, priority, reason, ctx=""):
        ident = f"{lang['code']}:{kind}:{key}"
        if ident in seen:
            return
        seen.add(ident)
        items.append({
            "item_id": ident, "lang": lang["code"], "tag": lang["tag"],
            "native_name": lang["native"], "script": lang["script"],
            "direction": lang["direction"], "kind": kind, "key": key,
            "source_en": source, "current": current, "context": ctx,
            "placeholders": sorted(placeholders(source)),
            "priority": priority, "reason": reason,
            "decision": "", "replacement": "", "note": ""})

    for row in doubtful:
        if row["lang"] == lang["code"]:
            add("doubtful", row["key"], row["source_en"], row["current"], 1,
                "doubtful word: variants disagree, pick or replace",
                row["branch"])
    keys = sorted(en_arb)
    effective = {k: own.get(k, base.get(k, "")) for k in keys}
    for key in keys:
        if placeholders(en_arb[key]):
            add("ui", key, en_arb[key], effective[key], 2,
                "has {placeholder}: check word order and grammar around it",
                context.get(key, ""))
    for key in keys:
        if effective[key] == en_arb[key] and not lang["code"].startswith("en"):
            add("ui", key, en_arb[key], effective[key], 3,
                "identical to English: real translation or fallback?",
                context.get(key, ""))
    rest = [k for k in keys
            if f"{lang['code']}:ui:{k}" not in seen]
    rest.sort(key=lambda k: sample_rank(lang["code"], k))
    for key in rest:
        origin = "delta" if key in own else (
            "inherited from " + lang["base"] if lang.get("base") else "own")
        add("ui", key, en_arb[key], effective[key], 4,
            f"stratified sample ({origin})", context.get(key, ""))
    items.sort(key=lambda i: (i["priority"],
                              sample_rank(lang["code"], i["key"])))
    if not cap:
        return items
    # Quota per tier so placeholder strings (237 keys) cannot crowd out
    # the identical-to-English check and the general sample; unused
    # quota flows to the next tier, then to any leftover by priority.
    quota = {1: max(1, cap * 2 // 5), 2: max(1, cap * 3 // 10),
             3: max(1, cap * 3 // 20)}
    quota[4] = max(0, cap - sum(quota.values()))
    picked, leftover = [], []
    for priority in (1, 2, 3, 4):
        tier = [i for i in items if i["priority"] == priority]
        picked += tier[:quota[priority]]
        leftover += tier[quota[priority]:]
    picked += leftover[:cap - len(picked)]
    picked.sort(key=lambda i: (i["priority"],
                               sample_rank(lang["code"], i["key"])))
    return picked[:cap]


def pack_digest(items):
    canon = json.dumps(
        [{k: i[k] for k in ("item_id", "source_en", "current")}
         for i in items], ensure_ascii=False, sort_keys=True)
    return hashlib.sha256(canon.encode()).hexdigest()


CSV_FIELDS = ("item_id", "lang", "tag", "native_name", "script",
              "direction", "kind", "key", "priority", "reason",
              "source_en", "current", "context", "placeholders",
              "decision", "replacement", "note")


def items_to_csv(items):
    buf = io.StringIO()
    writer = csv.DictWriter(buf, fieldnames=CSV_FIELDS, extrasaction="ignore")
    writer.writeheader()
    for item in items:
        row = dict(item)
        row["placeholders"] = " ".join(item["placeholders"])
        writer.writerow(row)
    return buf.getvalue()


def read_decisions(path):
    """Read a filled pack back: .csv, .json (list or {items:[...]}), .jsonl."""
    text = pathlib.Path(path).read_text("utf-8")
    if str(path).endswith(".csv"):
        return list(csv.DictReader(io.StringIO(text)))
    if str(path).endswith(".jsonl"):
        return [json.loads(l) for l in text.splitlines() if l.strip()]
    data = json.loads(text)
    return data["items"] if isinstance(data, dict) else data
