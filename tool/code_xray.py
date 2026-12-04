#!/usr/bin/env python3
import pathlib, re, sys

pub = pathlib.Path("pubspec.yaml").read_text(encoding="utf-8")
m_pkg = re.search(r'^name:\s*(\S+)', pub, re.M)
pkg = m_pkg.group(1) if m_pkg else "future_os"

errors = []
dart_files = sorted(pathlib.Path("lib").rglob("*.dart"))
imp_re = re.compile(r"""^import\s+['"]([^'"]+)['"]""")
ast_re = re.compile(r"""['"](assets/[^'"$]+\.(?:png|jpg|jpeg|webp|svg|mp3|ogg|wav|json))['"]""")

for f in dart_files:
    if f.name.endswith((".g.dart", ".freezed.dart")):
        continue
    lines = f.read_text(encoding="utf-8", errors="ignore").splitlines()
    seen = set()
    for idx, raw in enumerate(lines, 1):
        line = raw.strip()
        if line.startswith("//"):
            continue
        m = imp_re.match(line)
        if m:
            uri = m.group(1)
            if uri in seen:
                errors.append(f"DUPLICATE_IMPORT: {f}:{idx} -> {uri}")
            seen.add(uri)
            if uri.startswith(f"package:{pkg}/"):
                rel = uri.split("/", 1)[1]
                if not (pathlib.Path("lib") / rel).exists():
                    errors.append(f"BROKEN_PKG_IMPORT: {f}:{idx} -> {uri}")
            elif not uri.startswith(("dart:", "package:")):
                target = (f.parent / uri).resolve()
                if not target.exists():
                    errors.append(f"BROKEN_REL_IMPORT: {f}:{idx} -> {uri}")
        for ma in ast_re.finditer(line):
            ap = pathlib.Path(ma.group(1))
            if not ap.exists():
                errors.append(f"MISSING_ASSET: {f}:{idx} -> {ap}")

if errors:
    print("CODE_XRAY_FAILED:")
    for e in errors[:25]:
        print("  -", e)
    sys.exit(1)

print(f"CODE_XRAY_OK ({len(dart_files)} dart files, imports & assets verified)")
