#!/usr/bin/env python3
import json, pathlib, re

root = pathlib.Path("lib")
class_re = re.compile(r'^(?:abstract\s+)?class\s+([A-Za-z0-9_]+)')
prov_re = re.compile(r'^final\s+([a-zA-Z0-9_]+Provider)\s*=')
imp_re = re.compile(r"""^import\s+['"]([^'"]+)['"]""")
part_re = re.compile(r"""^part\s+['"]([^'"]+)['"]""")

reverse_deps = {}
file_info = {}

for f in sorted(root.rglob("*.dart")):
    if f.name.endswith((".g.dart", ".freezed.dart")):
        continue
    rel = str(f)
    syms, parts = [], []
    for line in f.read_text(encoding="utf-8", errors="ignore").splitlines():
        s = line.strip()
        mc = class_re.match(s)
        if mc and not mc.group(1).startswith("_"):
            syms.append(f"class {mc.group(1)}")
        mp = prov_re.match(s)
        if mp:
            syms.append(f"provider {mp.group(1)}")
        mpa = part_re.match(s)
        if mpa:
            parts.append(str((f.parent / mpa.group(1)).as_posix()))
        mi = imp_re.match(s)
        if mi:
            uri = mi.group(1)
            if uri.startswith("package:future_os/"):
                tgt = "lib/" + uri.split("/", 1)[1]
                reverse_deps.setdefault(tgt, set()).add(rel)
            elif not uri.startswith(("dart:", "package:")):
                tgt = (f.parent / uri).as_posix()
                reverse_deps.setdefault(tgt, set()).add(rel)
    file_info[rel] = {"symbols": syms[:10], "parts": parts}

index_data = {}
lines = ["# DEEP FOCUS DEPENDENCY & SYMBOL INDEX\n"]
for rel, info in file_info.items():
    callers = sorted(reverse_deps.get(rel, []))
    index_data[rel] = {
        "symbols": info["symbols"],
        "parts": info["parts"],
        "used_by": callers,
    }
    if info["symbols"] or callers:
        lines.append(f"FILE: {rel}")
        if info["symbols"]:
            lines.append(f"  EXPORTS: {', '.join(info['symbols'])}")
        if info["parts"]:
            lines.append(f"  PARTS: {', '.join(info['parts'])}")
        if callers:
            lines.append(f"  USED_BY ({len(callers)}): {', '.join(callers[:8])}")

pathlib.Path("docs/symbol_index.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")
pathlib.Path("tool/.index.json").write_text(json.dumps(index_data, indent=2), encoding="utf-8")
print(f"INDEX_OK: {len(file_info)} files mapped")
