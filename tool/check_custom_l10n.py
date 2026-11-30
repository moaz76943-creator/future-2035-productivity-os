#!/usr/bin/env python3
from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _l10n_members import APP_L10N, CUSTOM_L10N, extract_app_l10n_members


def main() -> int:
    if not APP_L10N.exists():
        print(f"CUSTOM_L10N_CHECK_FAILED: missing {APP_L10N}", file=sys.stderr)
        return 1
    if not CUSTOM_L10N.exists():
        print(f"CUSTOM_L10N_CHECK_FAILED: missing {CUSTOM_L10N}", file=sys.stderr)
        return 1

    expected_getters_list, expected_methods_list = extract_app_l10n_members(
        APP_L10N.read_text(encoding="utf-8")
    )
    expected_getters = set(expected_getters_list)
    expected_methods = {name for name, _ in expected_methods_list}

    custom_txt = CUSTOM_L10N.read_text(encoding="utf-8")
    cls_start = custom_txt.find("class _CustomL10n extends AppLocalizations {")
    keys_idx = custom_txt.find("const customWordKeys = <String>[")
    if cls_start == -1:
        print("CUSTOM_L10N_CHECK_FAILED: missing class _CustomL10n", file=sys.stderr)
        return 1

    cls_end = keys_idx if keys_idx != -1 else len(custom_txt)
    cls_body = custom_txt[cls_start:cls_end]

    actual_getters = set(re.findall(r"^\s*String\s+get\s+(\w+)\s*=>", cls_body, flags=re.M))
    actual_methods = set(re.findall(r"^\s*String\s+(\w+)\s*\(", cls_body, flags=re.M))

    missing_getters = sorted(expected_getters - actual_getters)
    extra_getters = sorted(actual_getters - expected_getters)
    missing_methods = sorted(expected_methods - actual_methods)
    extra_methods = sorted(actual_methods - expected_methods)

    errors: list[str] = []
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
    if keys_idx != -1 and "\n}\n" not in custom_txt[cls_start:keys_idx]:
        errors.append("Missing closing '}' for _CustomL10n before customWordKeys")

    if errors:
        for err in errors:
            print(f"CUSTOM_L10N_CHECK_FAILED: {err}", file=sys.stderr)
        return 1

    print(
        f"Custom L10n sync OK: getters={len(expected_getters)}, methods={len(expected_methods)}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
