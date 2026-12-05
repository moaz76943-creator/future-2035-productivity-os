#!/usr/bin/env python3
"""Fast UI lint (no Flutter, < 1 s) for lib/features/**/presentation/** and lib/core/widgets/**.

    python3 tool/ui_xray.py                    # scan every UI file, report, exit 0
    python3 tool/ui_xray.py --strict [files]   # exit 1 on ERRORs (used by tool/fast_check.sh)

ERROR: dark/black colours, left/right instead of directional APIs, file over 400 lines.
WARN : a bare Text directly inside a Row (no Expanded/Flexible/FittedBox): may overflow sideways.
Add `// xray:ok` to a line to silence a deliberate exception.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
MAX_LINES = 400
SCOPES = ("lib/features/", "lib/core/widgets/")

DARK_API = re.compile(r"Colors\.black(?![\w])|Brightness\.dark|ThemeMode\.dark|ThemeData\.dark\s*\(|darkTheme\s*:")
HEX = re.compile(r"Color\(\s*0x([0-9A-Fa-f]{8})\s*\)")
LEFT_RIGHT = [
    (re.compile(r"EdgeInsets\.only\([^)]*\b(left|right)\s*:"), "EdgeInsets.only(left/right) -> EdgeInsetsDirectional.only(start/end)"),
    (re.compile(r"Alignment\.(?:center|top|bottom)(?:Left|Right)\b"), "Alignment.*Left/Right -> AlignmentDirectional"),
    (re.compile(r"\bBorderRadius\.only\([^)]*\b(?:topLeft|topRight|bottomLeft|bottomRight)\s*:"), "BorderRadius.only(left/right) -> BorderRadiusDirectional"),
]
PROTECT = ("Expanded", "Flexible", "FittedBox", "SizedBox", "Spacer")


def in_scope(rel: str) -> bool:
    if not rel.endswith(".dart") or rel.endswith((".g.dart", ".freezed.dart")) or "/gen/" in rel:
        return False
    if rel.startswith("lib/core/widgets/"):
        return True
    return rel.startswith("lib/features/") and "/presentation/" in rel


def luminance(argb: str) -> float:
    r, g, b = (int(argb[i:i + 2], 16) / 255 for i in (2, 4, 6))
    lin = [c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4 for c in (r, g, b)]
    return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]


def match_paren(src: str, open_idx: int) -> int:
    depth, i, n = 0, open_idx, len(src)
    while i < n:
        c = src[i]
        if c in "'\"":  # skip a string literal
            q, i = c, i + 1
            while i < n and src[i] != q:
                i += 2 if src[i] == "\\" else 1
        elif c in "([{":
            depth += 1
        elif c in ")]}":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return -1


def top_level_items(body: str):
    """Split the inside of a `[...]` list on its top-level commas."""
    items, depth, start, i, n = [], 0, 0, 0, len(body)
    while i < n:
        c = body[i]
        if c in "'\"":
            q, i = c, i + 1
            while i < n and body[i] != q:
                i += 2 if body[i] == "\\" else 1
        elif c in "([{":
            depth += 1
        elif c in ")]}":
            depth -= 1
        elif c == "," and depth == 0:
            items.append(body[start:i])
            start = i + 1
        i += 1
    items.append(body[start:])
    return [x.strip() for x in items if x.strip()]


def row_text_warnings(src: str):
    for m in re.finditer(r"\bRow\(", src):
        end = match_paren(src, m.end() - 1)
        if end < 0:
            continue
        call = src[m.end():end]
        ch = re.search(r"\bchildren\s*:\s*(?:const\s*)?\[", call)
        if not ch:
            continue
        lo = ch.end() - 1
        hi = match_paren(call, lo)
        if hi < 0:
            continue
        line = src.count("\n", 0, m.start()) + 1
        for item in top_level_items(call[lo + 1:hi]):
            core = re.sub(r"^(?:const\s+)", "", item)
            if re.match(r"Text\(", core) and "overflow:" not in core and "maxLines" not in core:
                if "mainAxisSize: MainAxisSize.min" in call[:lo]:
                    continue
                yield line, "bare Text in Row (wrap in Expanded/Flexible): " + " ".join(core.split())[:48]


def scan(path: pathlib.Path):
    rel = path.relative_to(ROOT).as_posix()
    src = path.read_text(encoding="utf-8", errors="ignore")
    lines = src.splitlines()
    out = []  # (level, line, message)
    if len(lines) > MAX_LINES:
        out.append(("ERROR", len(lines), f"file has {len(lines)} lines (> {MAX_LINES}): split with part/part of"))
    for no, text in enumerate(lines, 1):
        if "xray:ok" in text or text.lstrip().startswith("//"):
            continue
        if DARK_API.search(text):
            out.append(("ERROR", no, "dark/black API (Light UI only): " + text.strip()[:60]))
        for h in HEX.findall(text):
            if int(h[:2], 16) >= 0xB0 and luminance(h) < 0.03:
                out.append(("ERROR", no, f"dark colour 0x{h} (Light UI only)"))
        for rx, msg in LEFT_RIGHT:
            if rx.search(text):
                out.append(("ERROR", no, "breaks RTL: " + msg))
    for no, msg in row_text_warnings(src):
        if "xray:ok" not in lines[no - 1]:
            out.append(("WARN", no, msg))
    return rel, out


def main(argv):
    strict = "--strict" in argv
    names = [a for a in argv if not a.startswith("--")]
    if names:
        paths = [ROOT / n for n in names if in_scope(pathlib.Path(n).as_posix()) and (ROOT / n).is_file()]
    else:
        paths = [p for p in sorted((ROOT / "lib").rglob("*.dart")) if in_scope(p.relative_to(ROOT).as_posix())]
    errors = warns = 0
    for p in paths:
        rel, found = scan(p)
        for level, no, msg in found:
            print(f"{level:5} {rel}:{no}  {msg}")
            errors += level == "ERROR"
            warns += level == "WARN"
    print(f"ui_xray: {len(paths)} files, {errors} errors, {warns} warnings")
    return 1 if strict and errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
