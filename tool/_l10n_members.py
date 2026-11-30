#!/usr/bin/env python3
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parent.parent
APP_L10N = ROOT / "lib/l10n/gen/app_localizations.dart"
CUSTOM_L10N = ROOT / "lib/l10n/custom/custom_l10n.g.dart"


def extract_app_l10n_members(dart_text: str) -> tuple[list[str], list[tuple[str, str]]]:
    match = re.search(
        r"abstract class AppLocalizations\s*\{(.*?)\n\}",
        dart_text,
        flags=re.DOTALL,
    )
    if not match:
        raise RuntimeError("Could not locate abstract class AppLocalizations")
    body = match.group(1)

    getters: list[str] = []
    seen_getters: set[str] = set()
    for g in re.findall(r"^\s*String\s+get\s+(\w+)\s*;", body, flags=re.MULTILINE):
        if g not in seen_getters:
            seen_getters.add(g)
            getters.append(g)

    methods: list[tuple[str, str]] = []
    seen_methods: set[str] = set()
    for m in re.finditer(
        r"^\s*String\s+(\w+)\s*\(([^)]*)\)\s*;",
        body,
        flags=re.MULTILINE,
    ):
        name = m.group(1)
        params = " ".join(m.group(2).split())
        if name not in seen_methods:
            seen_methods.add(name)
            methods.append((name, params))

    return getters, methods
