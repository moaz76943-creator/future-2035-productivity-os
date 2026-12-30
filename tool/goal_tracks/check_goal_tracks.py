# -*- coding: utf-8 -*-
"""Guard for the work/travel/study goal-track deepening manifest.

The track data itself ships in content packs (references by shared ID plus
authored specialist items per language); this guard pins the measured
coverage in coverage_manifest.json against lib/l10n/languages.json so a
language can never silently drop out, and the formerly starved modules
can never silently return to zero in the kind that was deepened.
"""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))

# module -> kinds that must be non-zero after deepening, for every language
REQUIRED = {
    "WK1": ("sent", "words", "coll"),
    "WK2": ("sent", "words", "coll"),
    "TR6": ("sent", "words", "coll", "conv"),
    "ST3": ("sent", "words", "coll"),
    "ST5": ("sent", "words", "coll", "conv"),
    "ST6": ("sent", "words", "coll", "conv"),
}
# specialist dialogue coverage for modules with no existing dialogue refs
SPECIALIST_DIALOGUE = ("WK1", "WK2", "ST3", "TR6")


def check(manifest, languages):
    errors = []
    codes = [x["code"] for x in languages]
    langs = manifest.get("languages", {})
    if sorted(langs) != sorted(codes):
        errors.append(
            f"manifest languages {sorted(langs)} != languages.json {sorted(codes)}")
    for code in codes:
        entry = langs.get(code)
        if not entry:
            continue
        for module, kinds in REQUIRED.items():
            after = entry["modules"][module]["after"]
            for kind in kinds:
                if after.get(kind, 0) <= 0:
                    errors.append(f"{code} {module} {kind} is zero after deepening")
        for module in SPECIALIST_DIALOGUE:
            if entry["specialist"][module].get("dialogue", 0) <= 0:
                errors.append(f"{code} {module} has no specialist dialogue")
        if entry["missing_editorial"]:
            errors.append(
                f"{code} missing editorial refs {entry['missing_editorial']}")
        if entry["duplicates"] or entry["banned_present"]:
            errors.append(
                f"{code} duplicates={entry['duplicates']} "
                f"banned={entry['banned_present']}")
        if entry["total_after"] < entry["total_before"]:
            errors.append(f"{code} total refs shrank")
    return errors


def main():
    manifest = json.load(open(os.path.join(HERE, "coverage_manifest.json"),
                              encoding="utf-8"))
    languages = json.load(open(os.path.join(ROOT, "lib/l10n/languages.json"),
                               encoding="utf-8"))
    errors = check(manifest, languages)
    if errors:
        print("GOAL_TRACKS_FAIL")
        for e in errors:
            print(" ", e)
        return 1
    print(f"GOAL_TRACKS_OK languages={len(languages)} "
          f"modules={','.join(REQUIRED)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
