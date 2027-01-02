#!/usr/bin/env python3
"""Price opening a content pack, reproducibly.

The app downloads one gzip JSONL file per language and section and parses
it on the phone. This measures that shape on real built packs: bytes on
disk, gunzip time, JSONL parse time, record count, and approximate peak
memory of the parse, as medians over repeated runs so the same command
on the same packs prints comparable numbers instead of weather.

Usage:
    python3 tool/pack_perf.py <content-v2 dir> [--langs de,ar,ja] [--repeats 5]

The pack directory is the builder output (manifest.json plus one folder
per language). Nothing here downloads, writes or phones home; it reads
the files it is pointed at and prints a table.
"""

import argparse
import gzip
import json
import resource
import statistics
import sys
import time
import tracemalloc
from pathlib import Path


def measure_file(path: Path, repeats: int) -> dict:
    raw = path.read_bytes()
    gunzip_ms, parse_ms, records, peak_kb = [], [], 0, 0
    for _ in range(repeats):
        t0 = time.perf_counter()
        text = gzip.decompress(raw)
        t1 = time.perf_counter()
        count = 0
        for line in text.splitlines():
            if line.strip():
                json.loads(line)
                count += 1
        t2 = time.perf_counter()
        gunzip_ms.append((t1 - t0) * 1000)
        parse_ms.append((t2 - t1) * 1000)
        records = count
    # Memory in its own pass: tracemalloc roughly doubles parse time, so
    # timing with it on would price the instrument, not the pack.
    text = gzip.decompress(raw)
    tracemalloc.start()
    for line in text.splitlines():
        if line.strip():
            json.loads(line)
    _, peak = tracemalloc.get_traced_memory()
    tracemalloc.stop()
    peak_kb = peak // 1024
    return {
        "file": path.name,
        "bytes": len(raw),
        "records": records,
        "gunzip_ms": statistics.median(gunzip_ms),
        "parse_ms": statistics.median(parse_ms),
        "peak_kb": peak_kb,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("pack_dir", type=Path)
    ap.add_argument("--langs", default="de,ar,ja,zh,ru,es")
    ap.add_argument("--repeats", type=int, default=5)
    args = ap.parse_args()
    root = args.pack_dir
    if not (root / "manifest.json").exists():
        print(f"no manifest.json under {root}", file=sys.stderr)
        return 2

    manifest_raw = (root / "manifest.json").read_bytes()
    times = []
    for _ in range(args.repeats):
        t0 = time.perf_counter()
        manifest = json.loads(manifest_raw)
        times.append((time.perf_counter() - t0) * 1000)
    print(
        f"manifest: {len(manifest_raw)} bytes, "
        f"{len(manifest.get('languages', {}))} languages, "
        f"parse median {statistics.median(times):.1f} ms"
    )

    grand = {"bytes": 0, "records": 0, "gunzip_ms": 0.0, "parse_ms": 0.0}
    for lang in [x.strip() for x in args.langs.split(",") if x.strip()]:
        folder = root / lang
        files = sorted(folder.glob("*.jsonl.gz"))
        if not files:
            print(f"{lang}: no pack files under {folder}")
            continue
        rows = [measure_file(f, args.repeats) for f in files]
        total = {
            k: sum(r[k] for r in rows)
            for k in ("bytes", "records", "gunzip_ms", "parse_ms")
        }
        for k in grand:
            grand[k] += total[k]
        slowest = max(rows, key=lambda r: r["gunzip_ms"] + r["parse_ms"])
        print(
            f"{lang}: {len(files)} files, {total['bytes'] / 1e6:.2f} MB, "
            f"{total['records']} records, gunzip {total['gunzip_ms']:.0f} ms, "
            f"parse {total['parse_ms']:.0f} ms, "
            f"open-all {total['gunzip_ms'] + total['parse_ms']:.0f} ms; "
            f"slowest {slowest['file']} "
            f"{slowest['gunzip_ms'] + slowest['parse_ms']:.0f} ms "
            f"({slowest['records']} records, peak ~{slowest['peak_kb']} KB)"
        )
        for r in rows:
            print(
                f"  {r['file']:<28} {r['bytes']:>9} B {r['records']:>6} rec "
                f"gunzip {r['gunzip_ms']:7.1f} ms parse {r['parse_ms']:7.1f} ms "
                f"peak ~{r['peak_kb']} KB"
            )
    rss_kb = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss
    print(
        f"sample total: {grand['bytes'] / 1e6:.2f} MB, {grand['records']} records, "
        f"open-all {grand['gunzip_ms'] + grand['parse_ms']:.0f} ms; "
        f"process peak RSS ~{rss_kb // 1024} MB (this machine, not a phone)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
