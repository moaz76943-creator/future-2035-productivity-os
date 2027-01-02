#!/usr/bin/env python3
"""Guard: release builds must obfuscate and split debug info.

Why: docs/architecture/ARCHITECTURE.md requires `--obfuscate
--split-debug-info` on release builds, and Flutter's official docs say
--split-debug-info can dramatically reduce code size while --obfuscate
hides Dart symbol names. On 2027-01-02 the release workflow built
apk/appbundle with neither flag, so the documented rule had silently
drifted from the shipped build. This guard makes that drift fail loudly
instead of being rediscovered by a research cycle.

Scope: only `flutter build apk|appbundle --release` command lines in
.github/workflows/*.yml. Profile/debug builds are exempt (DevTools and
stack traces need symbols). This file does not edit any workflow; the
release workflow owner adds the flags, e.g.:

  flutter build appbundle --release --obfuscate \
      --split-debug-info=build/symbols --build-number=$AUTO_BUILD

The SYMBOLS output must be archived with the release so obfuscated
stack traces can be symbolized later (flutter symbolize).
"""
import pathlib
import re
import sys

RELEASE_BUILD_RE = re.compile(
    r"flutter\s+build\s+(apk|appbundle)\b[^\n]*--release\b[^\n]*"
)
REQUIRED_FLAGS = ("--obfuscate", "--split-debug-info")


def find_violations(text: str, source: str) -> list[str]:
    """Return one violation per release build line missing a flag."""
    if not text.strip():
        return [f"{source}: empty input, cannot verify release flags"]
    violations = []
    for match in RELEASE_BUILD_RE.finditer(text):
        line = match.group(0)
        missing = [flag for flag in REQUIRED_FLAGS if flag not in line]
        if missing:
            violations.append(
                f"{source}: release build missing {' '.join(missing)}: "
                f"{line.strip()}"
            )
    return violations


def main() -> int:
    root = pathlib.Path(__file__).resolve().parent.parent
    workflows = sorted((root / ".github" / "workflows").glob("*.yml"))
    if not workflows:
        print("FAIL: no workflow files found, cannot verify release flags")
        return 1
    violations: list[str] = []
    checked = 0
    for path in workflows:
        text = path.read_text(encoding="utf-8", errors="ignore")
        checked += len(RELEASE_BUILD_RE.findall(text))
        violations.extend(
            find_violations(text, str(path.relative_to(root)))
        )
    if checked == 0:
        print("FAIL: no release build command found, nothing verified")
        return 1
    if violations:
        for violation in violations:
            print(f"FAIL: {violation}")
        return 1
    print(f"PASS: {checked} release build command(s) obfuscated, "
          "debug info split")
    return 0


if __name__ == "__main__":
    sys.exit(main())
