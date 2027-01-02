#!/usr/bin/env python3
"""Periodic localization review for all 81 Deep Focus locales.

One runnable gate the existing app cycle / CI calls as-is; it changes no
schedule of its own. Pure stdlib, no network, no writes unless asked.

    python3 tool/l10n_periodic/review.py                 # ARB + packs/hand
    python3 tool/l10n_periodic/review.py --content-dir <content-v2 checkout>
    python3 tool/l10n_periodic/review.py --langs ar,de,zh_Hant   # pilot

Severity ceiling (owner rule): BLOCKER = a learner-visible error, a
banned item, a loss, or a broken guard; it fails the run and is fixed
immediately with evidence. R2 = quality/consistency, recorded for the
next round, never a new layer of work. UNKNOWN = doubtful with no
evidence; it is named and counted, never rewritten by guessing.
Naturalness is UNKNOWN in 81/81 until a native speaker reviews; this
tool proves mechanical integrity only, per language, with denominators.

Scope: lib/l10n/languages.json (script/register/direction source),
every app_*.arb, packs/hand only (archive folders excluded, and any
rule=pronunciation row skipped), and, when given, the shipped
content-v2 packs (words, sentences, verbs, sections) for 81/81.
"""
import argparse
import collections
import csv
import gzip
import json
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent
                       / "native_review"))
from review_lib import (BANNED_AR, BANNED_BASES, BANNED_TERMS,  # noqa: E402
                        IPA_ALLOWED, IPA_RANGE, RTL_SCRIPTS, SCRIPT_RANGES)

ROOT = pathlib.Path(__file__).resolve().parents[2]
# content-v2 folder names that differ from languages.json codes.
CONTENT_DIR = {"pa_Arab": "pa-Arab-PK", "tg": "tg-TJ"}
CONTENT_FILES = (
    "words", "verbs_index", "sentences", "verbs_tier1", "verbs_tier2",
    "verbs_tier3", "verbs_tier4", "collocations", "common_errors",
    "conversations", "exercises", "goal_tracks", "graded_texts",
    "grammar", "idioms", "letters", "levels", "listening",
    "numbers_time", "prepositions", "stories", "synonyms_antonyms",
    "word_families")
REGISTERS = {"formal", "informal", "neutral"}
# An ICU argument opens after a non-word character; a branch body such
# as other{days} opens after the branch name and is text, not an argument.
PLACEHOLDER = re.compile(r"(?<![A-Za-z0-9_=])\{\s*([A-Za-z_][A-Za-z0-9_]*)"
                         r"\s*(?:,|\})")
IPA_RE = re.compile("[\u0250-\u02af]")
BANNED_RE = re.compile(r"\b(" + "|".join(BANNED_TERMS) + r")\b", re.I)
CONTROL = re.compile(r"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]")
LETTER = re.compile(r"[^\W\d_]", re.UNICODE)


class Report:
    def __init__(self):
        self.blockers = []          # (scope, detail)
        self.r2 = collections.Counter()
        self.known = collections.Counter()  # owner-decided, not work
        self.unknown = collections.Counter()
        self.checked = collections.Counter()   # denominators
        self.samples = collections.defaultdict(list)
        self.all_codes = set()
        self.per_lang = collections.defaultdict(
            lambda: {"blockers": 0, "r2": 0, "checked": 0})

    def block(self, scope, detail, lang=None):
        self.blockers.append((scope, detail))
        if lang:
            self.per_lang[lang]["blockers"] += 1

    def note(self, counter, kind, sample=None, lang=None):
        counter[kind] += 1
        if lang:
            self.per_lang[lang]["r2"] += 1
        if sample and len(self.samples[kind]) < 8:
            self.samples[kind].append(sample)


def ipa_chars(code, text):
    if not IPA_RE.search(text):
        return set()
    return set(IPA_RE.findall(text)) - IPA_ALLOWED.get(code, set())


def script_present(script, text):
    return any(lo <= ord(c) <= hi for c in text
               for lo, hi in SCRIPT_RANGES.get(script, []))


def scan_text(rep, scope, code, text, where):
    """Banned-item scan shared by every surface. Returns nothing."""
    rep.checked[f"{scope}_strings"] += 1
    if "حضرتك" in text:
        rep.block(scope, f"{where}: banned form حضرتك", code)
    ipa = ipa_chars(code, text)
    if ipa:
        rep.block(scope, f"{where}: IPA/transliteration {''.join(sorted(ipa))}",
                  code)
    if CONTROL.search(text):
        rep.block(scope, f"{where}: control character", code)


def load_languages(rep, root):
    langs = json.loads((root / "lib/l10n/languages.json").read_text("utf-8"))
    rep.checked["languages"] = len(langs)
    codes = [l["code"] for l in langs]
    if len(langs) != 81 or len(set(codes)) != len(codes):
        rep.block("languages", f"{len(langs)} locales, {len(set(codes))} unique")
    for lang in langs:
        lang["direction"] = "rtl" if lang["script"] in RTL_SCRIPTS else "ltr"
        if lang["code"].split("_")[0] in BANNED_BASES:
            rep.block("languages", f"banned language live: {lang['code']}")
        if lang["script"] not in SCRIPT_RANGES:
            rep.block("languages", f"{lang['code']}: unknown script "
                                   f"{lang['script']}", lang["code"])
    return langs


def review_arb(rep, root, langs):
    en = {}
    arb_files = sorted((root / "lib/l10n").glob("app_*.arb"))
    rep.checked["arb_files"] = len(arb_files)
    known = rep.all_codes or {l["code"] for l in langs}
    for path in arb_files:
        if path.stem[4:] not in known:
            rep.block("arb", f"{path.name}: not in languages.json")
    for lang in langs:
        code = lang["code"]
        path = root / f"lib/l10n/app_{code}.arb"
        if not path.exists():
            rep.block("arb", f"{code}: missing ARB file", code)
            continue
        try:
            data = json.loads(path.read_text("utf-8"))
        except (ValueError, UnicodeDecodeError) as exc:
            rep.block("arb", f"{code}: unparsable ARB ({exc})", code)
            continue
        values = {k: v for k, v in data.items()
                  if not k.startswith("@") and isinstance(v, str)}
        if code == "en":
            en = values
        rep.per_lang[code]["checked"] += len(values)
        for key, value in values.items():
            where = f"app_{code}.arb:{key}"
            scan_text(rep, "arb", code, value, where)
            if not value.strip():
                rep.block("arb", f"{where}: empty value", code)
            if value.count("{") != value.count("}"):
                rep.block("arb", f"{where}: unbalanced ICU braces", code)
            if (lang["script"] != "Latn"
                    and len(LETTER.findall(PLACEHOLDER.sub("", value))) > 3
                    and not script_present(lang["script"], value)):
                # Brand names / format-only strings are legitimately
                # Latin; a whole sentence with no own-script letter is
                # an English-fallback suspect for a reader, not a guess.
                rep.note(rep.unknown, "arb_no_own_script",
                         f"{where}={value[:60]!r}", code)
    if not en:
        rep.block("arb", "English template missing or empty")
        return
    rep.checked["arb_template_keys"] = len(en)
    for lang in langs:
        code = lang["code"]
        if code == "en":
            continue
        path = root / f"lib/l10n/app_{code}.arb"
        if not path.exists():
            continue
        data = json.loads(path.read_text("utf-8"))
        values = {k: v for k, v in data.items()
                  if not k.startswith("@") and isinstance(v, str)}
        extra = set(values) - set(en)
        if extra:
            rep.block("arb", f"{code}: {len(extra)} keys not in template "
                             f"{sorted(extra)[:5]}", code)
        if not lang.get("base"):  # full locale: no key may be missing
            missing = set(en) - set(values)
            if missing:
                rep.block("arb", f"{code}: {len(missing)} missing keys "
                                 f"{sorted(missing)[:5]}", code)
        for key, value in values.items():
            if key not in en:
                continue
            if set(PLACEHOLDER.findall(value)) != \
                    set(PLACEHOLDER.findall(en[key])):
                rep.block("arb", f"app_{code}.arb:{key}: placeholder set "
                                 f"differs from English", code)
            bare = PLACEHOLDER.sub("", value)
            if (value == en[key] and not code.startswith("en")
                    and len(LETTER.findall(bare)) > 3
                    and value != "Deep Focus"):
                rep.note(rep.r2, "arb_identical_to_english",
                         f"app_{code}.arb:{key}={value[:60]!r}", code)


def review_hand(rep, root, live_codes):
    """packs/hand only; archive folders and pronunciation rows excluded."""
    hand = root / "packs/hand"
    if not hand.is_dir():
        rep.note(rep.unknown, "packs_hand_absent", str(hand))
        return
    files = sorted(hand.glob("*.csv"))
    rep.checked["hand_files"] = len(files)
    for path in files:
        try:
            with path.open(encoding="utf-8", newline="") as fh:
                rows = list(csv.DictReader(fh))
        except (ValueError, UnicodeDecodeError, csv.Error) as exc:
            rep.block("hand", f"{path.name}: unparsable CSV ({exc})")
            continue
        for row in rows:
            if (row.get("rule") or "").strip() == "pronunciation":
                rep.checked["hand_pronunciation_rows_skipped"] += 1
                continue
            rep.checked["hand_rows"] += 1
            for col, cell in row.items():
                if cell is None:
                    continue
                if not cell.strip():
                    # Owner decision: empty hand cells stay empty.
                    rep.note(rep.known, "hand_empty_cells_left",
                             f"{path.name}:{col}")
                    continue
                if col in live_codes or col in ("en", "branch"):
                    scan_text(rep, "hand", col, cell, f"{path.name}:{col}")
                elif ipa_chars(col, cell):
                    # Hooked/open letters are the orthography of
                    # non-live languages (ha/ln/gn), not shipped IPA.
                    rep.note(rep.unknown, "hand_nonlive_ipa_range_letters",
                             f"{path.name}:{col}={cell[:40]!r}")
                else:
                    rep.checked["hand_strings"] += 1
                if col != "en" and cell.isascii() and BANNED_RE.search(cell):
                    rep.note(rep.unknown, "hand_banned_term_hit",
                             f"{path.name}:{col}={cell[:60]!r}")


def strings_of(obj):
    if isinstance(obj, str):
        yield obj
    elif isinstance(obj, dict):
        for v in obj.values():
            yield from strings_of(v)
    elif isinstance(obj, list):
        for v in obj:
            yield from strings_of(v)


def review_content(rep, content_dir, langs):
    for lang in langs:
        code = lang["code"]
        folder = content_dir / CONTENT_DIR.get(code, code)
        if not folder.is_dir():
            rep.block("content", f"{code}: pack folder missing", code)
            continue
        verb_ids = set()
        for name in CONTENT_FILES:
            path = folder / f"{name}.jsonl.gz"
            if name == "letters" and lang["script"] == "Latn":
                continue  # shipped only for non-Latin scripts (33/81)
            if not path.exists():
                rep.block("content", f"{code}: {name}.jsonl.gz missing", code)
                continue
            rep.checked["content_files"] += 1
            ids, rows = [], 0
            try:
                with gzip.open(path, "rt", encoding="utf-8") as fh:
                    for line in fh:
                        if not line.strip():
                            continue
                        row = json.loads(line)
                        rows += 1
                        rid = next((row[k] for k in row
                                    if k == "id" or k.endswith("_id")), None)
                        if rid is not None:
                            ids.append(str(rid))
                        for text in strings_of(row):
                            scan_text(rep, "content", code, text,
                                      f"{code}/{name}:{rid}")
                            if text.isascii() and BANNED_RE.search(text):
                                rep.note(rep.unknown, "content_banned_term_hit",
                                         f"{code}/{name}:{rid}={text[:60]!r}",
                                         code)
                        if name == "sentences":
                            if not (row.get("text") or "").strip():
                                rep.block("content",
                                          f"{code} {rid}: empty sentence", code)
                            if row.get("register") not in REGISTERS:
                                rep.block("content",
                                          f"{code} {rid}: register "
                                          f"{row.get('register')!r}", code)
                        if name == "words" and not (row.get("value") or "").strip():
                            rep.note(rep.r2, "content_empty_word_value",
                                     f"{code}:{rid}", code)
                        if name == "verbs_index":
                            verb_ids.add(str(row.get("verb_id")))
                        if name == "sentences":
                            links = row.get("verb_links") or {}
                            if isinstance(links, dict):
                                links = links.get("links") or []
                            for link in links:
                                vid = str(link.get("verb_id", link)
                                          if isinstance(link, dict) else link)
                                rep.checked["verb_links"] += 1
                                if verb_ids and vid not in verb_ids:
                                    rep.note(rep.unknown, "verb_link_unresolved",
                                             f"{code}:{rid}->{vid}", code)
            except (OSError, ValueError, UnicodeDecodeError) as exc:
                rep.block("content", f"{code}/{name}: unreadable ({exc})", code)
                continue
            rep.checked[f"content_rows_{name}"] += rows
            rep.per_lang[code]["checked"] += rows
            dup = [i for i, n in collections.Counter(ids).items() if n > 1]
            if dup:
                rep.block("content", f"{code}/{name}: {len(dup)} duplicate "
                                     f"ids {dup[:5]}", code)
            if name == "sentences":
                want = {f"S{i:04d}" for i in range(1, 5001)}
                if set(ids) != want:
                    rep.block("content",
                              f"{code}: sentence ids {len(set(ids))}/5000, "
                              f"missing {sorted(want - set(ids))[:5]}", code)


def render(rep, langs, content):
    lines = ["# Periodic localization review", "",
             f"Locales: {len(langs)}  Content packs: "
             f"{'yes' if content else 'no (ARB + packs/hand only)'}",
             f"BLOCKER: {len(rep.blockers)}  "
             f"R2: {sum(rep.r2.values())}  "
             f"KNOWN-LEFT: {sum(rep.known.values())}  "
             f"UNKNOWN: {sum(rep.unknown.values())}",
             "Naturalness: UNKNOWN in 81/81 (no native reviewer).", "",
             "## Denominators (checked)", ""]
    lines += [f"- {k}: {v}" for k, v in sorted(rep.checked.items())]
    lines += ["", "## Blockers", ""]
    lines += [f"- [{s}] {d}" for s, d in rep.blockers[:200]] or ["- none"]
    for title, counter in (("Known-left (owner decision)", rep.known),
                           ("R2 (quality/consistency)", rep.r2),
                           ("UNKNOWN (named, not guessed)", rep.unknown)):
        lines += ["", f"## {title}", ""]
        if not counter:
            lines.append("- none")
        for kind, count in sorted(counter.items()):
            lines.append(f"- {kind}: {count}")
            lines += [f"  - e.g. {s}"
                      for s in rep.samples.get(kind, [])[:3]]
    lines += ["", "## Per language (blockers / R2+UNKNOWN / checked)", ""]
    for lang in langs:
        p = rep.per_lang[lang["code"]]
        lines.append(f"- {lang['code']} ({lang['script']}/{lang['direction']}): "
                     f"{p['blockers']} / {p['r2']} / {p['checked']}")
    return "\n".join(lines) + "\n"


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--root", type=pathlib.Path, default=ROOT)
    ap.add_argument("--content-dir", type=pathlib.Path,
                    help="content-v2 folder of a content-packs checkout")
    ap.add_argument("--langs", help="comma codes for a pilot subset")
    ap.add_argument("--report", type=pathlib.Path, help="write markdown here")
    ap.add_argument("--json", type=pathlib.Path, help="write JSON here")
    args = ap.parse_args(argv)
    rep = Report()
    langs = load_languages(rep, args.root)
    rep.all_codes = {l["code"] for l in langs}
    if args.langs:
        wanted = set(args.langs.split(","))
        langs = [l for l in langs if l["code"] in wanted or l["code"] == "en"]
    review_arb(rep, args.root, langs)
    review_hand(rep, args.root, rep.all_codes)
    if args.content_dir:
        review_content(rep, args.content_dir, langs)
    text = render(rep, langs, bool(args.content_dir))
    print(text)
    if args.report:
        args.report.write_text(text, encoding="utf-8")
    if args.json:
        args.json.write_text(json.dumps({
            "blockers": rep.blockers, "r2": dict(rep.r2),
            "known": dict(rep.known),
            "unknown": dict(rep.unknown), "checked": dict(rep.checked),
            "per_lang": {k: dict(v) for k, v in rep.per_lang.items()}},
            ensure_ascii=False, indent=1), encoding="utf-8")
    print("L10N_PERIODIC_OK" if not rep.blockers else
          f"L10N_PERIODIC_BLOCKED {len(rep.blockers)}")
    return 1 if rep.blockers else 0


if __name__ == "__main__":
    raise SystemExit(main())
