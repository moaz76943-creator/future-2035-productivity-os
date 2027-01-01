#!/usr/bin/env python3
import pathlib
import re
import sys


FORBIDDEN_PATTERNS = [
    "AccessibilityService",
    # Unbounded decompression of untrusted files (zip/PDF bombs). Use
    # inflateCapped (lib/core/files/zip_reader.dart) with an explicit cap.
    "ZLibDecoder(raw: true).convert",
    "ZLibDecoder().convert",
    "zlib.decoder.convert",
    "GZipDecoder().convert",
]

# AdMob ids allowed anywhere in lib/ and android/app/src. They are pinned on purpose: the
# banner unit must stay the one in the AdMob console (bottom_banner), the app id must not
# change, and the old wrong unit (7991944943) must never come back. Changing an ad id means
# changing this list in the same commit, so it can never happen by accident.
ALLOWED_AD_IDS = {
    "ca-app-pub-1427592517924252~6873282990",  # AdMob app id (AndroidManifest.xml)
    "ca-app-pub-1427592517924252/6106996237",  # bottom_banner, production unit
    "ca-app-pub-3940256099942544/6300978111",  # Google's test banner unit
}
AD_ID_RE = re.compile(r"ca-app-pub-\d+[~/]\d+")


def main() -> int:
    root = pathlib.Path(__file__).resolve().parent.parent
    errors = []

    scan_dirs = [
        root / "lib",
        root / "android/app/src",
    ]
    for sdir in scan_dirs:
        if not sdir.exists():
            continue
        for path in sorted(sdir.rglob("*")):
            if not path.is_file():
                continue
            if path.suffix not in {".dart", ".kt", ".java", ".xml"}:
                continue
            txt = path.read_text(encoding="utf-8", errors="ignore")
            rel = path.relative_to(root)
            for found in sorted(set(AD_ID_RE.findall(txt))):
                if found not in ALLOWED_AD_IDS:
                    errors.append(f"Unexpected AdMob id '{found}' in {rel} (see ALLOWED_AD_IDS)")
            for pat in FORBIDDEN_PATTERNS:
                if pat in txt:
                    rel = path.relative_to(root)
                    errors.append(f"Forbidden pattern '{pat}' found in {rel}")
            if 'android:name="android.permission.BIND_ACCESSIBILITY_SERVICE"' in txt:
                rel = path.relative_to(root)
                errors.append(f"Forbidden permission declaration BIND_ACCESSIBILITY_SERVICE in {rel}")

    if errors:
        for err in errors:
            print(f"GUARDRAIL_CHECK_FAILED: {err}", file=sys.stderr)
        return 1

    print("Project guardrails check OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
