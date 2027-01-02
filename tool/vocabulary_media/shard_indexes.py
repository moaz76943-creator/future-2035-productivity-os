#!/usr/bin/env python3
"""Validate existing format-1 vocabulary indexes and emit bounded format-2 pairs.

No network, publishing or archive writes. Run complete validation before output.
If publishing later, keep generations immutable, upload shards before their roots,
and retain previous generations for offline clients. Existing v1 remains accepted.
"""
import argparse
from collections import defaultdict
from hashlib import sha256
import json
from pathlib import Path
import re

MAX_ROOT = 16 << 10
MAX_SHARD = 256 << 10
MAX_ITEMS = 512
MAX_ZIP = 4 << 20
KEY = re.compile(r"[a-z0-9_-]+(?:\.[a-z0-9_-]+){2,5}")
REF = re.compile(r"(?:claude-dev|[0-9a-f]{40})")
V1 = re.compile(r"deep-focus-vocabulary-webp-[a-z0-9-]{1,80}\.zip")
RECENT = re.compile(r"deep-focus-dfs-approved-[0-9]{8}-(256|512)\.zip")
DUAL = re.compile(r"deep-focus-legacy-dual-(256|512)-[0-9]{2}\.zip")
LOCALE = re.compile(r"[a-zA-Z0-9]+(?:[-_][a-zA-Z0-9]+)*")


def bucket(key):
    value = 0xC5
    for byte in key.encode("ascii"):
        value = ((value ^ byte) * 0x93) & 0xFF
    return f"{value:02x}"


def encoded(value):
    return json.dumps(value, sort_keys=True, separators=(",", ":")).encode()


def check(condition, problem):
    if not condition:
        raise ValueError(problem)


def validate(doc, scale):
    check(doc.get("format") == 1, "expected input format 1")
    for field in ("items", "files", "archives", "locale_holds"):
        check(isinstance(doc.get(field, {} if field == "locale_holds" else None), dict),
              f"expected object: {field}")
    items, files, archives = (doc[x] for x in ("items", "files", "archives"))
    for key, ident in items.items():
        check(len(key) <= 160 and KEY.fullmatch(key), f"invalid concept key: {key}")
        check(isinstance(ident, str) and ident in files, f"missing file: {key}")
    for pack in archives.values():
        name, ref, size = (pack.get(x) for x in ("name", "ref", "bytes"))
        check(isinstance(ref, str) and REF.fullmatch(ref), "invalid archive ref")
        check(isinstance(name, str), "missing archive name")
        matched = RECENT.fullmatch(name) or DUAL.fullmatch(name)
        check(V1.fullmatch(name) or matched and matched[1] == str(scale),
              f"invalid archive filename for {scale}: {name}")
        check(type(size) is int and 1 <= size <= MAX_ZIP, f"invalid ZIP size: {name}")
    for ident, member in files.items():
        pack = archives.get(member.get("archive"))
        check(pack is not None, f"unknown archive: {ident}")
        off, length, size, method = (member.get(x) for x in ("offset", "length", "size", "method"))
        check(all(type(x) is int for x in (off, length, size, method)) and
              off >= 30 and length > 0 and off + length <= pack["bytes"] and
              12 <= size <= 200000 and method in (0, 8) and (method != 0 or length == size),
              f"invalid ZIP range: {ident}")
    for locale, keys in doc.get("locale_holds", {}).items():
        check(LOCALE.fullmatch(locale) and isinstance(keys, list) and
              all(isinstance(k, str) and len(k) <= 160 and KEY.fullmatch(k) for k in keys),
              f"invalid locale hold: {locale}")


def build(primary, zoom):
    validate(primary, 256)
    validate(zoom, 512)
    check(all(primary["items"].get(k) == v for k, v in zoom["items"].items()),
          "512 keys/asset IDs must be the same as their 256 entries")
    generation = sha256(b"vocabulary-media-v2\0" + encoded(primary) + b"\0" + encoded(zoom)).hexdigest()[:16]
    result = {}
    for stem, doc in (("app_media_index", primary), ("app_media_index_512", zoom)):
        partitions = defaultdict(dict)
        primary_policy = primary.get("locale_holds", {})
        policy = doc.get("locale_holds", {})
        for key, ident in doc["items"].items():
            partitions[bucket(key)][key] = ident
        for slot, items in partitions.items():
            files = {id_: doc["files"][id_] for id_ in set(items.values())}
            archives = {f["archive"]: doc["archives"][f["archive"]] for f in files.values()}
            holds = {}
            for locale in primary_policy.keys() | policy.keys():
                selected = sorted((set(primary_policy.get(locale, [])) |
                                   set(policy.get(locale, []))) & items.keys())
                if selected:
                    holds[locale] = selected
            payload = encoded(dict(format=1, generation=generation, bucket=slot,
                                   items=items, files=files, archives=archives,
                                   locale_holds=holds))
            check(len(items) <= MAX_ITEMS and len(payload) <= MAX_SHARD,
                  f"bucket {slot} too large; version and rebucket, do not lift caps")
            result[f"{stem}-{generation}-{slot}.json"] = payload
        root = encoded(dict(format=2, generation=generation, shards=sorted(partitions)))
        check(len(root) <= MAX_ROOT, "catalog root too large")
        result[stem + ".json"] = root
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("primary", type=Path)
    parser.add_argument("zoom", type=Path)
    parser.add_argument("--out", type=Path)
    args = parser.parse_args()
    output = build(json.loads(args.primary.read_text()), json.loads(args.zoom.read_text()))
    if args.out:
        args.out.mkdir(parents=True, exist_ok=True)
        for name, data in output.items():
            target = args.out / name
            check(target.resolve() not in {args.primary.resolve(), args.zoom.resolve()},
                  "output must not overwrite input indexes")
            if name.count("-") and target.exists():
                check(target.read_bytes() == data, "existing immutable shard differs: " + name)
        for name, data in output.items():
            (args.out / name).write_bytes(data)
    print(json.dumps({"files": len(output), "bytes": sum(map(len, output.values())),
                      "largest_file_bytes": max(map(len, output.values()))}))


if __name__ == "__main__":
    main()
