#!/usr/bin/env python3
import pathlib, subprocess, sys

lazy_markers = ("// ...", "/* ... */", "// rest of", "// existing code", "// remaining code")
changed = subprocess.check_output(["git", "status", "--porcelain"], text=True).splitlines()
errors = []

for row in changed:
    parts = row.split()
    if not parts:
        continue
    fpath = parts[-1]
    p = pathlib.Path(fpath)
    if not p.exists() or p.suffix != ".dart":
        continue
    if p.name.endswith((".g.dart", ".freezed.dart")):
        continue
    new_txt = p.read_text(encoding="utf-8", errors="ignore")
    low = new_txt.lower()
    for m in lazy_markers:
        if m in low:
            errors.append(f"LAZY_TRUNCATION in {fpath}: found '{m}'")
    try:
        old_txt = subprocess.check_output(["git", "show", f"HEAD:{fpath}"], text=True, stderr=subprocess.DEVNULL)
        old_len = len(old_txt.splitlines())
        new_len = len(new_txt.splitlines())
        if old_len > 60 and new_len < int(old_len * 0.55) and "part '" not in new_txt:
            errors.append(f"SUSPICIOUS_SHRINK in {fpath}: {old_len} -> {new_len} lines without part split")
    except subprocess.CalledProcessError:
        pass

if errors:
    print("SKELETON_GUARD_FAILED:")
    for e in errors:
        print("  -", e)
    sys.exit(1)

print("SKELETON_GUARD_OK (No truncation or accidental deletion)")
