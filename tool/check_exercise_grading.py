#!/usr/bin/env python3
"""Structural guard for the two exercises the app cannot prove wrong.

A word order that differs from the source, or a correction phrased
differently, must never become a red cross, a lost point or an Again. That
rule lives in one place (`ContentSrs.ratingFromExercise`), and the way it
would quietly break is not someone deleting it — it is a new screen calling
`recordProgress(total: 1)`, which reads a miss as an auto-graded answer, or
a tidy-up that drops the fixed tile by value and breaks the 179 items where
that tile occurs again.

So this checks the shape of the code, and says plainly that shape is all it
checks. Behaviour is in `test/unit/languages/word_order_dialects_test.dart`
and `test/widget/languages/word_order_test.dart`, which need Flutter.

Run `python3 tool/check_exercise_grading.py --self-test` to see it catch
each mutation it claims to catch.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LANG = ROOT / "lib" / "features" / "languages"


def read(rel):
    p = LANG / rel
    return p.read_text() if p.exists() else ""


def strip_comments(s):
    """Comments explain the rule by naming what must not happen, so a guard
    that reads them would fail on its own documentation."""
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return "\n".join(re.sub(r"//.*", "", line) for line in s.splitlines())


def problems(files):
    out = []
    code = {k: strip_comments(v) for k, v in files.items()}

    srs = code["domain/content_srs.dart"]
    if "ratingFromExercise" not in srs:
        out.append("content_srs: the exception to 'wrong means Again' is gone")
    if not re.search(r"notProvenWrong\s*=>\s*null", srs):
        out.append("content_srs: notProvenWrong no longer rates as no review")

    grading = code["domain/exercise_grading.dart"]
    if re.search(r"where\(\s*\(t\)\s*=>\s*t\s*!=", grading) or "removeWhere" in grading:
        out.append("exercise_grading: tiles removed by value; a repeated tile breaks the item")
    if "tray.remove(fixedFirst)" not in grading:
        out.append("exercise_grading: the tray no longer drops exactly one fixed tile")
    for stamp in ("show_source_order_not_proven_wrong", "reveal_and_self_check_not_wrong"):
        if stamp not in grading:
            out.append(f"exercise_grading: the {stamp} stamp is no longer read")

    for rel in ("presentation/exercise_card.dart", "presentation/record_exercise.dart"):
        if "recordProgress(" in code[rel]:
            out.append(f"{rel}: recordProgress grades a miss as Again; use recordExerciseOutcome")
    if "ratingFromExercise" not in code["presentation/record_exercise.dart"]:
        out.append("record_exercise: the rating no longer comes from the one exception")
    if "'opened'" not in code["presentation/record_exercise.dart"]:
        out.append("record_exercise: an ungraded item must stay opened, not done")

    panel = code["presentation/self_check_panel.dart"]
    for banned in ("lux.danger", "close_rounded", "studyWrong"):
        if banned in panel:
            out.append(f"self_check_panel: {banned} in a panel that must not give a verdict")
    for needed in ("learnSelfCheckContinue", "learnSelfCheckIWasWrong"):
        if needed not in panel:
            out.append(f"self_check_panel: {needed} is missing")

    tiles = code["presentation/word_order_tiles.dart"]
    if "directionOfTag" not in tiles:
        out.append("word_order_tiles: the row no longer takes the material's direction")
    if "removeAt(i)" not in tiles:
        out.append("word_order_tiles: placed tiles must come out by index, not by value")
    if not re.search(r"tray\.isNotEmpty", tiles):
        out.append("word_order_tiles: the check must wait for an empty tray")
    # Checking as tiles land is the silent refusal the specification bans:
    # onChecked belongs to the button and nowhere else.
    if tiles.count("widget.onChecked(") != 1:
        out.append("word_order_tiles: onChecked must be called once, from the check button")

    dialect = code["domain/dialect_compare.dart"]
    if "teachable'] != true" not in dialect:
        out.append("dialect_compare: the builder's teachable flag no longer governs")
    if "fragment_not_word_pair" not in dialect:
        out.append("dialect_compare: automatic fragments would be shown as word pairs")
    if "rephrasing" in re.search(r"teachableDiffCategories = \{([^}]*)\}", dialect).group(1):
        out.append("dialect_compare: rephrasing is not a difference between varieties")

    screen = code["presentation/dialect_compare_screen.dart"]
    if "compareWords" in screen or "'words'" in screen:
        out.append("dialect_compare_screen: back to comparing downloaded word packs")
    if "familyOf" not in screen:
        out.append("dialect_compare_screen: the family must come from the manifest")
    if re.search(r"split\(RegExp\('\[-_\]'\)\)\.first", screen):
        out.append("dialect_compare_screen: grouping by base tag loses Bokmal and Nynorsk")

    manifest = code["domain/content_manifest.dart"]
    if "dialect_compare" not in manifest:
        out.append("content_manifest: the packed families are unread again")
    if "content-packs/content-v2" not in code["data/content_store.dart"]:
        out.append("content_store: the base URL moved; that is Omran's hosting decision")
    return out


FILES = [
    "domain/content_srs.dart", "domain/exercise_grading.dart",
    "domain/dialect_compare.dart", "domain/content_manifest.dart",
    "data/content_store.dart", "presentation/exercise_card.dart",
    "presentation/record_exercise.dart", "presentation/self_check_panel.dart",
    "presentation/word_order_tiles.dart", "presentation/dialect_compare_screen.dart",
]

MUTATIONS = [
    ("domain/content_srs.dart", "notProvenWrong => null", "notProvenWrong => ReviewRating.again"),
    ("domain/exercise_grading.dart", "tray.remove(fixedFirst)", "tray.removeWhere((t) => t == fixedFirst)"),
    ("presentation/record_exercise.dart", "'opened'", "'done'"),
    ("presentation/self_check_panel.dart", "context.lux.recessed", "context.lux.danger"),
    ("presentation/word_order_tiles.dart", "removeAt(i)", "remove(t)"),
    ("domain/dialect_compare.dart", "teachable'] != true", "teachable'] == 'never'"),
    ("domain/dialect_compare.dart", "'local_reality'}", "'local_reality', 'rephrasing'}"),
    ("presentation/dialect_compare_screen.dart", "familyOf", "compareWords"),
]


def main():
    files = {rel: read(rel) for rel in FILES}
    missing = [rel for rel, s in files.items() if not s]
    if missing:
        print("missing:", ", ".join(missing))
        return 1
    if "--self-test" in sys.argv:
        failed = []
        for rel, old, new in MUTATIONS:
            if old not in files[rel]:
                failed.append(f"{rel}: mutation anchor gone ({old})")
                continue
            mutated = dict(files, **{rel: files[rel].replace(old, new, 1)})
            if not problems(mutated):
                failed.append(f"{rel}: guard missed {old} -> {new}")
        print("\n".join(failed) if failed else f"guard catches {len(MUTATIONS)}/{len(MUTATIONS)} mutations")
        return 1 if failed else 0
    found = problems(files)
    print("\n".join(found) if found else "exercise grading and dialect comparison OK")
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
