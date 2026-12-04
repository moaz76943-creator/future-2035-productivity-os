#!/usr/bin/env python3
"""Regenerates docs/ui_map.txt: every hand-written lib/*.dart file with its line count and
main declarations, so agents find the right file without scanning the repo.

    python3 tool/gen_ui_map.py          # rewrite docs/ui_map.txt
    python3 tool/gen_ui_map.py --check  # fail if it is out of date (used by check_all.sh)
"""
import pathlib
import re
import sys

root = pathlib.Path(__file__).resolve().parent.parent
DECL = re.compile(r"^(?:abstract |final |sealed |base )*(?:class|enum|mixin|extension type|extension)\s+(\w+)", re.M)


def build() -> str:
    rows = []
    for p in sorted((root / "lib").rglob("*.dart")):
        rel = p.relative_to(root).as_posix()
        if rel.endswith((".g.dart", ".freezed.dart")) or rel.startswith("lib/l10n/gen/"):
            continue
        txt = p.read_text(encoding="utf-8", errors="ignore")
        names = ",".join(DECL.findall(txt)[:3])
        rows.append(f"{len(txt.splitlines()):>6} {rel}" + (f"  [{names}]" if names else ""))
    return "\n".join(rows) + "\n"


out = root / "docs" / "ui_map.txt"
new = build()
if "--check" in sys.argv:
    if not out.exists() or out.read_text() != new:
        print("docs/ui_map.txt is out of date: run `python3 tool/gen_ui_map.py` and commit it.")
        sys.exit(1)
    print("ui_map OK")
else:
    out.write_text(new)
    print(f"wrote {out.relative_to(root)} ({new.count(chr(10))} files)")
