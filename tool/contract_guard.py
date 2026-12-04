#!/usr/bin/env python3
import json, pathlib, re, subprocess, sys

mode = sys.argv[1] if len(sys.argv) > 1 else "check"
snap_file = pathlib.Path("tool/.contracts_snap.json")
idx_file = pathlib.Path("tool/.index.json")

sym_re = re.compile(r'^(?:abstract\s+)?(?:class|enum|mixin)\s+([A-Za-z0-9_]+)|^final\s+([a-zA-Z0-9_]+Provider)\s*=')
fn_re = re.compile(r'^\s*(?:Future<[^>]+>|Stream<[^>]+>|Widget|void|bool|int|double|String|[A-Z][A-Za-z0-9_<>?]*)\s+([a-z][A-Za-z0-9_]*)\s*\(')

def extract_symbols(path):
    syms = set()
    if not path.exists():
        return syms
    for line in path.read_text(encoding="utf-8", errors="ignore").splitlines():
        s = line.strip()
        if s.startswith("//"):
            continue
        m1 = sym_re.match(s)
        if m1:
            name = m1.group(1) or m1.group(2)
            if name and not name.startswith("_"):
                syms.add(name)
        m2 = fn_re.match(line)
        if m2:
            fn = m2.group(1)
            if fn not in ("build", "initState", "dispose", "didChangeDependencies", "didUpdateWidget", "if", "for", "while", "switch"):
                syms.add(f"fn:{fn}")
    return syms

if mode == "snap":
    snap = {}
    for f in pathlib.Path("lib").rglob("*.dart"):
        if not f.name.endswith((".g.dart", ".freezed.dart")):
            snap[str(f)] = sorted(extract_symbols(f))
    snap_file.write_text(json.dumps(snap, indent=2), encoding="utf-8")
    print("CONTRACTS_SNAPPED")
    sys.exit(0)

if not snap_file.exists() or not idx_file.exists():
    sys.exit(0)

old_snap = json.loads(snap_file.read_text(encoding="utf-8"))
index_data = json.loads(idx_file.read_text(encoding="utf-8"))

changed = subprocess.check_output(["git", "status", "--porcelain"], text=True).splitlines()
errors = []

for row in changed:
    parts = row.split()
    if not parts:
        continue
    fpath = parts[-1]
    if fpath in old_snap:
        callers = index_data.get(fpath, {}).get("used_by", [])
        if not callers:
            continue
        new_syms = extract_symbols(pathlib.Path(fpath))
        removed = [s for s in old_snap[fpath] if s not in new_syms]
        if removed:
            errors.append(f"{fpath} removed {removed} which is USED_BY: {callers[:5]}")

if errors:
    print("CONTRACT_GUARD_FAILED (Regression Risk):")
    for e in errors:
        print("  -", e)
    sys.exit(1)

print("CONTRACT_GUARD_OK (Zero broken callers)")
