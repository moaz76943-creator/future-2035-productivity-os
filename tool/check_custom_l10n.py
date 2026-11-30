#!/usr/bin/env python3
import pathlib
import re
import sys


def main() -> int:
    root = pathlib.Path(__file__).resolve().parent.parent
    gen_path = root / "lib/l10n/gen/app_localizations.dart"
    custom_path = root / "lib/l10n/custom/custom_l10n.g.dart"

    if not gen_path.exists():
        print("ERROR: missing lib/l10n/gen/app_localizations.dart", file=sys.stderr)
        return 1
    if not custom_path.exists():
        print("ERROR: missing lib/l10n/custom/custom_l10n.g.dart", file=sys.stderr)
        return 1

    src = gen_path.read_text(encoding="utf-8")
    start = src.find("abstract class AppLocalizations {")
    end = src.find("\nclass _AppLocalizationsDelegate")
    if start == -1 or end == -1:
        print("ERROR: unable to locate AppLocalizations class bounds", file=sys.stderr)
        return 1

    body = src[start:end]
    expected_getters = set(re.findall(r"^  String get (\w+);", body, re.M))
    expected_methods = set(re.findall(r"^  String (\w+)\(", body, re.M))

    custom_txt = custom_path.read_text(encoding="utf-8")
    actual_getters = set(re.findall(r"^  String get (\w+) =>", custom_txt, re.M))
    actual_methods = set(re.findall(r"^  String (\w+)\(", custom_txt, re.M))

    missing_getters = sorted(expected_getters - actual_getters)
    extra_getters = sorted(actual_getters - expected_getters)
    missing_methods = sorted(expected_methods - actual_methods)
    extra_methods = sorted(actual_methods - expected_methods)

    errors = []
    if missing_getters:
        errors.append(f"Missing getters ({len(missing_getters)}): {missing_getters[:10]}")
    if extra_getters:
        errors.append(f"Extra getters ({len(extra_getters)}): {extra_getters[:10]}")
    if missing_methods:
        errors.append(f"Missing methods ({len(missing_methods)}): {missing_methods[:10]}")
    if extra_methods:
        errors.append(f"Extra methods ({len(extra_methods)}): {extra_methods[:10]}")
    if "const customWordKeys = <String>[" not in custom_txt:
        errors.append("Missing 'const customWordKeys = <String>['")
    if "String customWordBase(AppLocalizations l, String key) => switch (key) {" not in custom_txt:
        errors.append("Missing 'customWordBase' switch expression")

    cls_idx = custom_txt.find("class _CustomL10n extends AppLocalizations {")
    keys_idx = custom_txt.find("const customWordKeys = <String>[")
    if cls_idx != -1 and keys_idx != -1:
        between = custom_txt[cls_idx:keys_idx]
        if "\n}\n" not in between:
            errors.append("Missing closing '}' for _CustomL10n before customWordKeys")

    if errors:
        for err in errors:
            print(f"CUSTOM_L10N_CHECK_FAILED: {err}", file=sys.stderr)
        return 1

    print(
        f"Custom L10n sync OK: getters={len(actual_getters)}, methods={len(actual_methods)}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
