#!/usr/bin/env python3
"""Export native-speaker review packs, one per locale (all 81 by default).

    python3 tool/native_review/export_pack.py --out DIR [--cap 200]
        [--lang ar,pt_PT] [--doubtful PATH/DOUBTFUL_WORDS.md]
        [--base COMMIT]

Each pack is DIR/<code>.json + DIR/<code>.csv with the same items, plus
DIR/manifest.json. Priority: P1 doubtful words, P2 {placeholder}
strings, P3 identical-to-English strings, P4 deterministic sample.
Nothing here claims a native review happened: packs are preparation,
naturalness stays UNKNOWN until a speaker fills the decision columns.
"""
import argparse
import datetime
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from review_lib import (ROOT, arb_context, build_items, items_to_csv,
                        load_arb, load_languages, pack_digest,
                        parse_doubtful)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--out", required=True)
    ap.add_argument("--cap", type=int, default=200,
                    help="max items per locale (0 = everything)")
    ap.add_argument("--lang", default="", help="comma codes; default all 81")
    ap.add_argument("--doubtful", default="",
                    help="optional DOUBTFUL_WORDS.md to prioritise")
    ap.add_argument("--base", default="", help="base commit, for the record")
    args = ap.parse_args()

    langs = load_languages()
    if args.lang:
        want = {c.strip() for c in args.lang.split(",") if c.strip()}
        unknown = want - {l["code"] for l in langs}
        if unknown:
            sys.exit(f"unknown locale codes: {sorted(unknown)}")
        langs = [l for l in langs if l["code"] in want]
    doubtful, skipped = [], 0
    if args.doubtful:
        doubtful, skipped = parse_doubtful(
            args.doubtful, {l["code"] for l in load_languages()})
    en_arb, context = load_arb("en"), arb_context()
    out = pathlib.Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    manifest = {
        "generated_at": datetime.datetime.now(
            datetime.timezone(datetime.timedelta(hours=3))).isoformat(),
        "base_commit": args.base, "cap": args.cap,
        "native_reviewed": False, "naturalness": "UNKNOWN",
        "doubtful_rows_used": len(doubtful),
        "doubtful_rows_skipped_non_live": skipped, "packs": {}}
    for lang in langs:
        items = build_items(lang, en_arb, context, doubtful, args.cap)
        pack = {"lang": lang, "native_reviewed": False,
                "naturalness": "UNKNOWN", "digest": pack_digest(items),
                "items": items}
        (out / f"{lang['code']}.json").write_text(
            json.dumps(pack, ensure_ascii=False, indent=1), "utf-8")
        (out / f"{lang['code']}.csv").write_text(
            items_to_csv(items), "utf-8")
        by_priority = {}
        for item in items:
            by_priority[item["priority"]] = \
                by_priority.get(item["priority"], 0) + 1
        manifest["packs"][lang["code"]] = {
            "items": len(items), "by_priority": by_priority,
            "digest": pack["digest"]}
        print(f"{lang['code']}: {len(items)} items {by_priority}")
    (out / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=1), "utf-8")
    total = sum(p["items"] for p in manifest["packs"].values())
    print(f"EXPORT_OK locales={len(langs)} items={total} out={out}")


if __name__ == "__main__":
    main()
