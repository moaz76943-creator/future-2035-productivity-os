#!/usr/bin/env python3
import pathlib
import sys


FORBIDDEN_PATTERNS = [
    "AccessibilityService",
]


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
