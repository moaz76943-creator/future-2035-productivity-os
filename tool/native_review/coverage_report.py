#!/usr/bin/env python3
"""Per-locale native-review coverage for all 81 locales.

    python3 tool/native_review/coverage_report.py [--packs DIR]
        [--reports DIR] [--json]

Counts come from the repo itself (languages.json + ARB files): UI keys
owned vs inherited from a base variant, placeholder strings, strings
identical to English. With --packs/--reports it folds in exported pack
sizes and imported decision counts. A locale with no imported decisions
is NOT reviewed: naturalness stays UNKNOWN, never inferred.
"""
import argparse
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from review_lib import load_arb, load_languages, placeholders


def coverage(packs_dir="", reports_dir=""):
    langs = load_languages()
    en = load_arb("en")
    packs = {}
    if packs_dir:
        manifest = pathlib.Path(packs_dir) / "manifest.json"
        if manifest.exists():
            packs = json.loads(manifest.read_text("utf-8"))["packs"]
    decided = {}
    if reports_dir:
        for path in pathlib.Path(reports_dir).glob("*.json"):
            try:
                rep = json.loads(path.read_text("utf-8"))
            except (ValueError, OSError):
                continue
            if "pack_lang" in rep and not rep.get("problems"):
                decided[rep["pack_lang"]] = rep.get("by_decision", {})
    rows = []
    for lang in langs:
        own = load_arb(lang["code"])
        base = load_arb(lang["base"]) if lang.get("base") else {}
        effective = {k: own.get(k, base.get(k, "")) for k in en}
        rows.append({
            "code": lang["code"], "tag": lang["tag"],
            "native": lang["native"], "script": lang["script"],
            "direction": lang["direction"],
            "base": lang.get("base", ""),
            "ui_keys_total": len(en), "ui_keys_own": len(own),
            "ui_keys_inherited": len(en) - len(own),
            "placeholder_keys": sum(1 for v in en.values()
                                    if placeholders(v)),
            "identical_to_english": sum(
                1 for k, v in effective.items() if v == en[k])
            if not lang["code"].startswith("en") else 0,
            "pack_items": packs.get(lang["code"], {}).get("items", 0),
            "decisions": decided.get(lang["code"], {}),
            "native_reviewed": bool(decided.get(lang["code"])),
            "naturalness": "reviewed-in-part"
            if decided.get(lang["code"]) else "UNKNOWN"})
    return rows


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--packs", default="")
    ap.add_argument("--reports", default="")
    ap.add_argument("--json", action="store_true")
    args = ap.parse_args()
    rows = coverage(args.packs, args.reports)
    if args.json:
        print(json.dumps(rows, ensure_ascii=False, indent=1))
        return
    print("| code | tag | script | dir | own | inherited | =EN | pack | "
          "decisions | naturalness |")
    print("|---|---|---|---|---|---|---|---|---|---|")
    for r in rows:
        print(f"| {r['code']} | {r['tag']} | {r['script']} | "
              f"{r['direction']} | {r['ui_keys_own']} | "
              f"{r['ui_keys_inherited']} | {r['identical_to_english']} | "
              f"{r['pack_items']} | {sum(r['decisions'].values())} | "
              f"{r['naturalness']} |")
    reviewed = sum(1 for r in rows if r["native_reviewed"])
    print(f"\nCOVERAGE locales={len(rows)} with_decisions={reviewed} "
          f"naturalness_unknown={len(rows) - reviewed}")


if __name__ == "__main__":
    main()
