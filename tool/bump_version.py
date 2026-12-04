#!/usr/bin/env python3
import pathlib, re, sys

pub = pathlib.Path("pubspec.yaml")
txt = pub.read_text(encoding="utf-8")
m = re.search(r'^(version:\s*\d+\.\d+\.\d+\+)(\d+)', txt, re.M)
if not m:
    print("Could not find version: X.Y.Z+N in pubspec.yaml")
    sys.exit(1)

old_v = m.group(0)
new_num = int(m.group(2)) + 1
new_v = f"{m.group(1)}{new_num}"
pub.write_text(txt.replace(old_v, new_v, 1), encoding="utf-8")
print(f"BUMPED: {old_v} -> {new_v}")
