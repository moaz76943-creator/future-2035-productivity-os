#!/usr/bin/env python3
from pathlib import Path
import csv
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

    # Seed files are live inputs. Historical snapshots in backup/ stay unmodified.
    for path in sorted((ROOT / "packs" / "seed").glob("master*.csv")):
        with path.open(encoding="utf-8-sig", newline="") as source:
            rows = csv.reader(source, strict=True)
            if next(rows, []) != ["lang", "id", "lvl", "pos", "main", "sub", "ar", "target", "pron"]:
                violations.append(f"Unexpected vocabulary header in {path.name}")
                continue
            for row in rows:
                if len(row) != 9 or row[-1]:
                    violations.append(f"Invalid column count or written pronunciation: {path.name}:{rows.line_num}")
                    break

    # 3. German nouns must carry der/die/das (target prefix + gender_article); bare 'n' rows are refused
    de_path = ROOT / "packs/built/de.json"
    if de_path.exists():
        for it in json.loads(de_path.read_text(encoding="utf-8")).get("items", []):
            t = str(it.get("target", ""))
            if it.get("pos") == "n" or (
                it.get("pos") == "noun" and not re.match(r"^(der|die|das) \S", t)
            ):
                violations.append(f"German noun without der/die/das: {it.get('id')} {t}")

    if violations:
        for v in violations:
            print(f"VOCAB_RULE_FAILED: {v}", file=sys.stderr)
        return 1

    print("Vocab and locale rules check OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
