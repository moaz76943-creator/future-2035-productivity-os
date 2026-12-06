#!/usr/bin/env python3
"""Asset guard (no Flutter needed).

1. Every 'assets/...' path declared in deep_focus_visuals.dart exists.
2. Every GlassArt entry (glass_art.dart) uses a declared path and its width x
   height equal the real WebP size (a wrong size would stretch the art).
3. Every WebP in the glass-kit folders is used by a GlassArt entry.
4. The glass-kit folders are listed in pubspec.yaml.
"""
import pathlib
import re
import struct
import sys

root = pathlib.Path(__file__).resolve().parent.parent
src = (root / "lib/core/theme/deep_focus_visuals.dart").read_text(encoding="utf-8")
art_src = (root / "lib/core/widgets/glass_kit/glass_art.dart").read_text(encoding="utf-8")
pubspec = (root / "pubspec.yaml").read_text(encoding="utf-8")
errors = []

paths = re.findall(r"'(assets/[^']+)'", src)
errors += [f"Missing asset: {p}" for p in paths if not (root / p).is_file()]


def webp_size(path: pathlib.Path):
    d = path.read_bytes()[:40]
    if d[:4] != b"RIFF" or d[8:12] != b"WEBP":
        return None
    kind = d[12:16]
    if kind == b"VP8X":
        return (1 + int.from_bytes(d[24:27], "little"), 1 + int.from_bytes(d[27:30], "little"))
    if kind == b"VP8 ":
        w, h = struct.unpack("<HH", d[26:30])
        return (w & 0x3FFF, h & 0x3FFF)
    if kind == b"VP8L":
        bits = int.from_bytes(d[21:25], "little")
        return ((bits & 0x3FFF) + 1, ((bits >> 14) & 0x3FFF) + 1)
    return None


const_map = dict(re.findall(r"static const String (\w+) = '(assets/[^']+)'", src))
used = set()
for name, const, w, h in re.findall(r"^\s+(\w+)\(DeepFocusAssets\.(\w+),\s*(\d+),\s*(\d+)\)", art_src, re.M):
    rel = const_map.get(const)
    if rel is None:
        errors.append(f"GlassArt.{name}: unknown DeepFocusAssets.{const}")
        continue
    used.add(rel)
    f = root / rel
    size = webp_size(f) if f.is_file() else None
    if size is None:
        errors.append(f"GlassArt.{name}: cannot read WebP size of {rel}")
    elif size != (int(w), int(h)):
        errors.append(f"GlassArt.{name}: declared {w}x{h} but {rel} is {size[0]}x{size[1]}")

for folder in ("decks", "glass", "scenery"):
    if f"assets/images/{folder}/" not in pubspec:
        errors.append(f"pubspec.yaml does not list assets/images/{folder}/")
    for f in sorted((root / "assets/images" / folder).glob("*")):
        rel = f.relative_to(root).as_posix()
        if rel not in used:
            errors.append(f"Unused glass-kit asset (add a GlassArt entry or delete): {rel}")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print(f"asset files OK ({len(paths)} declared paths exist, {len(used)} GlassArt sizes match)")
