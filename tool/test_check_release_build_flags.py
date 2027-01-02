#!/usr/bin/env python3
"""Tests for check_release_build_flags (run: python3 -m pytest tool/test_check_release_build_flags.py)."""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from check_release_build_flags import find_violations  # noqa: E402


def test_release_without_flags_fails():
    text = "run: flutter build appbundle --release --build-number=1\n"
    violations = find_violations(text, "w.yml")
    assert len(violations) == 1
    assert "--obfuscate" in violations[0]
    assert "--split-debug-info" in violations[0]


def test_release_with_both_flags_passes():
    text = (
        "run: flutter build apk --release --obfuscate "
        "--split-debug-info=build/symbols\n"
    )
    assert find_violations(text, "w.yml") == []


def test_profile_build_is_exempt():
    text = "run: flutter build apk --profile --split-per-abi\n"
    assert find_violations(text, "w.yml") == []


def test_empty_input_fails_explicitly():
    violations = find_violations("  \n", "w.yml")
    assert len(violations) == 1
    assert "empty" in violations[0]
