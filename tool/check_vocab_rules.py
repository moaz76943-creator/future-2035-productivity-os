#!/usr/bin/env python3
from pathlib import Path
import json
import re
import sys

ROOT = Path(__file__).resolve().parent.parent
FORBIDDEN_LOCALES = {"he", "iw", "syr"}


def _is_forbidden_locale_name(name: str) -> bool:
    lower = name.lower()
    if lower in FORBIDDEN_LOCALES:
        return True
    parts = re.split(r"[^a-z0-9]+", lower)
    return any(p in FORBIDDEN_LOCALES for p in parts if p)


def main() -> int:
    violations: list[str] = []

    # 1. Check forbidden locales in l10n / packs / assets paths and filenames
    scan_dirs = [ROOT / "lib/l10n", ROOT / "packs", ROOT / "assets"]
    for base in scan_dirs:
        if not base.exists():
            continue
        for p in base.rglob("*"):
            if p.is_file():
                stem = p.stem.lower()
                if stem.startswith("app_"):
                    loc = stem[4:].split("_")[0]
                    if loc in FORBIDDEN_LOCALES:
                        violations.append(f"Forbidden locale file: {p.relative_to(ROOT)}")
                if base.name == "packs" and _is_forbidden_locale_name(p.stem):
                    violations.append(f"Forbidden pack locale: {p.relative_to(ROOT)}")

    # 2. Check written phonetic pronunciation in vocabulary pack JSON/CSV files
    for base in [ROOT / "packs", ROOT / "assets"]:
        if not base.exists():
            continue
        for p in base.rglob("*.json"):
            try:
                data = json.loads(p.read_text(encoding="utf-8"))
            except Exception:
                continue
            raw_str = json.dumps(data, ensure_ascii=False)
            if re.search(r'"(pron|pronunciation|phonetic|ipa)"\s*:\s*"[^"]+"', raw_str, flags=re.I):
                violations.append(f"Written pronunciation field found in {p.relative_to(ROOT)}")

    if violations:
        for v in violations:
            print(f"VOCAB_RULE_FAILED: {v}", file=sys.stderr)
        return 1

    print("Vocab and locale rules check OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
