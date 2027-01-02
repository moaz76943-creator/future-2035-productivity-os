#!/usr/bin/env python3
"""Validate and import a filled native-review pack.

    python3 tool/native_review/import_decisions.py --pack DIR/ar.json \
        --decisions filled.csv [--apply-arb] [--report report.json]

Default is a dry run: it validates every decision (placeholders, ICU
braces, IPA, script, English fallback, clean-content filter, stale
pack) and writes a patch plan. --apply-arb additionally writes accepted
'replace' decisions for UI strings into lib/l10n/app_<code>.arb (delta
file for variants), preserving key order and metadata. Doubtful/content
decisions are never auto-applied: they go to the patch plan for the
content owner, because word packs rebuild from their own sources.
Any invalid decision fails the whole import: nothing is half-applied.
"""
import argparse
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from review_lib import (ROOT, decision_problems, load_languages,
                        pack_digest, read_decisions)


def validate(pack, rows):
    langs = {l["code"]: l for l in load_languages()}
    items = {i["item_id"]: i for i in pack["items"]}
    if pack.get("digest") != pack_digest(pack["items"]):
        return ["pack digest mismatch: pack was edited after export"], []
    problems, decided = [], []
    seen = set()
    for row in rows:
        ident = (row.get("item_id") or "").strip()
        decision = (row.get("decision") or "").strip().lower()
        if not decision:
            continue  # pending is a valid state, not an error
        if ident in seen:
            problems.append(f"{ident}: duplicate decision row")
            continue
        seen.add(ident)
        item = items.get(ident)
        if item is None:
            problems.append(f"{ident}: not in this pack (wrong pack?)")
            continue
        # Stale-pack guard: the text the reviewer saw must still be the
        # text in the pack; if the CSV round-trip altered it, refuse.
        for field in ("source_en", "current"):
            if field in row and row[field] is not None \
                    and str(row[field]) != item[field]:
                problems.append(
                    f"{ident}: {field} differs from exported pack "
                    "(stale or edited pack)")
        lang = langs[item["lang"]]
        replacement = row.get("replacement") or ""
        note = row.get("note") or ""
        for problem in decision_problems(
                lang, item, decision, replacement, note):
            problems.append(f"{ident}: {problem}")
        decided.append({**item, "decision": decision,
                        "replacement": replacement.strip(),
                        "note": note.strip()})
    return problems, decided


def apply_arb(decided, root=ROOT):
    """Write UI 'replace' decisions into their ARB files. Returns count."""
    by_lang = {}
    for d in decided:
        if d["kind"] == "ui" and d["decision"] == "replace":
            by_lang.setdefault(d["lang"], []).append(d)
    applied = 0
    for code, rows in by_lang.items():
        path = root / f"lib/l10n/app_{code}.arb"
        data = json.loads(path.read_text("utf-8"))
        for row in rows:
            data[row["key"]] = row["replacement"]
            applied += 1
        path.write_text(json.dumps(data, ensure_ascii=False, indent=2)
                        + "\n", "utf-8")
    return applied


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--pack", required=True)
    ap.add_argument("--decisions", required=True)
    ap.add_argument("--apply-arb", action="store_true")
    ap.add_argument("--report", default="")
    args = ap.parse_args()
    pack = json.loads(pathlib.Path(args.pack).read_text("utf-8"))
    rows = read_decisions(args.decisions)
    problems, decided = validate(pack, rows)
    counts = {}
    for d in decided:
        counts[d["decision"]] = counts.get(d["decision"], 0) + 1
    report = {"pack_lang": pack["lang"]["code"],
              "items": len(pack["items"]), "decided": len(decided),
              "pending": len(pack["items"]) - len(decided),
              "by_decision": counts, "problems": problems,
              "patch_plan": [
                  {k: d[k] for k in ("item_id", "kind", "key", "decision",
                                     "current", "replacement", "note")}
                  for d in decided if d["decision"] != "accept"],
              "applied_to_arb": 0}
    if problems:
        for problem in problems:
            print("INVALID", problem)
        print(f"IMPORT_FAILED problems={len(problems)} nothing applied")
    else:
        if args.apply_arb:
            report["applied_to_arb"] = apply_arb(decided)
        print(f"IMPORT_OK decided={len(decided)} {counts} "
              f"applied_to_arb={report['applied_to_arb']}")
    if args.report:
        pathlib.Path(args.report).write_text(
            json.dumps(report, ensure_ascii=False, indent=1), "utf-8")
    sys.exit(1 if problems else 0)


if __name__ == "__main__":
    main()
