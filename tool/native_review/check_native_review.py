#!/usr/bin/env python3
"""Gate: native-review tooling stays ready for all 81 locales.

    python3 tool/native_review/check_native_review.py

Builds a small pack for every locale in lib/l10n/languages.json and
proves the import guards reject placeholder loss, IPA, wrong script,
English fallback and banned terms, while accepting a clean replacement.
This proves readiness only: no native review has happened, and the gate
fails if any pack ever claims otherwise.
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from review_lib import (arb_context, build_items, load_arb, load_languages,
                        replacement_problems)

HERE = pathlib.Path(__file__).resolve().parent


def main():
    problems = []
    langs = load_languages()
    if len(langs) != 81:
        problems.append(f"live locales = {len(langs)}, expected 81")
    for name in ("README.md", "REVIEWER_GUIDE.md", "export_pack.py",
                 "import_decisions.py", "coverage_report.py"):
        if not (HERE / name).exists():
            problems.append(f"missing {name}")
    en, context = load_arb("en"), arb_context()
    total = 0
    for lang in langs:
        items = build_items(lang, en, context, [], cap=25)
        total += len(items)
        if len(items) != 25:
            problems.append(f"{lang['code']}: pack has {len(items)} items")
        for item in items:
            if item["decision"] or item["replacement"]:
                problems.append(f"{item['item_id']}: pre-filled decision")
            if item["direction"] != lang["direction"] or \
                    item["script"] != lang["script"]:
                problems.append(f"{item['item_id']}: script/dir drift")
    by_code = {l["code"]: l for l in langs}
    probes = [
        # (lang, source, current, replacement, must_be_rejected)
        ("de", "{count} cards", "{count} Karten", "Karten", True),
        ("de", "Home", "Start", "həʊm", True),          # IPA
        ("ar", "Home", "الرئيسية", "al-ra'isiyya", True),  # transliteration
        ("de", "Home", "Start", "Home", True),          # English fallback
        ("de", "Drink", "Getränk", "wine", True),       # clean filter
        ("ar", "Please", "يرجى", "حضرتك", True),        # banned form
        ("az", "Home", "Ana səhifə", "Əsas səhifə", False),  # az schwa ok
        ("de", "{count} cards", "{count} Karten",
         "{count} Karten gesamt", False),
        ("pt_PT", "Bus", "Autocarro", "Autocarro", False),
    ]
    for code, source, current, replacement, rejected in probes:
        found = replacement_problems(by_code[code], source, current,
                                     replacement)
        if rejected and not found:
            problems.append(f"guard probe not rejected: {code} {replacement}")
        if not rejected and found:
            problems.append(f"guard probe wrongly rejected: {code} "
                            f"{replacement}: {found}")
    if problems:
        for problem in problems:
            print("FAIL", problem)
        print(f"NATIVE_REVIEW_FAILED problems={len(problems)}")
        return 1
    print(f"NATIVE_REVIEW_OK locales={len(langs)} sample_items={total} "
          f"guard_probes={len(probes)} native_reviewed=0 "
          "naturalness=UNKNOWN")
    return 0


if __name__ == "__main__":
    sys.exit(main())
