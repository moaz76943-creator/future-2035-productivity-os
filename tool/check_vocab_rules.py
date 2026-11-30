#!/usr/bin/env python3
import pathlib
import sys


FORBIDDEN_LOCALES = {"he", "iw", "syr"}


def main() -> int:
    root = pathlib.Path(__file__).resolve().parent.parent
    errors = []

    packs_dir = root / "packs"
    if packs_dir.exists():
        for p in sorted(packs_dir.rglob("*")):
            if not p.is_file():
                continue
            name = p.name.lower()
            for loc in FORBIDDEN_LOCALES:
                if name == f"{loc}.json" or name.startswith(f"{loc}_"):
                    errors.append(f"Forbidden locale pack found: {p.relative_to(root)}")

    for arb in sorted((root / "lib/l10n").glob("*.arb")) if (root / "lib/l10n").exists() else []:
        stem = arb.stem.lower()
        base = stem.split("_")[0]
        if base in FORBIDDEN_LOCALES:
            errors.append(f"Forbidden arb locale found: {arb.relative_to(root)}")

    if errors:
        for e in errors:
            print(f"VOCAB_RULE_FAILED: {e}", file=sys.stderr)
        return 1

    print("Vocab and locale rules check OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
