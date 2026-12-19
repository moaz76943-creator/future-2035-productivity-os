#!/usr/bin/env python3
"""Run every Python test in this repository, and refuse to look green cheaply.

Why this exists (2026-12-19, TREE_TESTS_AUDIT.md): the tree carried twenty
``test_*.py`` files and exactly one of them had a trigger anywhere
(``test_rules_caps.py`` in CI, added only after its red had already handed
Shahmukhi the Gurmukhi script).  Nine of the other nineteen have no
``__main__`` at all, so running them the obvious way executes zero tests and
exits 0.  Two are plain ``test_*`` functions written for pytest, which this
project does not install, so unittest reports "NO TESTS RAN" for them and
also exits happy.  An orphan test and a test that passes empty are the same
thing as a rule with no tool behind it, and the audit found real content
reds hiding in exactly that gap.

So this runner is deliberately stdlib-only and closed:

* The manifest below is compared with the tree itself.  A ``test_*.py`` that
  nobody classified is red by name, and so is a manifest file that vanished.
  Adding a test file means adding one line here, on purpose.
* Every file runs in its own process, collected the way that file is
  actually written: ``unittest.TestCase`` classes (including the ones
  ``test_gloss.py`` re-exports from ``gloss_cases.py``) and module-level
  ``test_*`` functions, both, if a file ever carries both.
* Each file owes at least its measured number of tests, and each test owes
  at least one assertion that actually executed.  Plain ``assert``
  statements count too, because the runner instruments them in the test
  module rather than trusting a grep: a test guarded by ``if os.path.exists``
  over a file that is gone, or a loop over an empty corpus, executes nothing
  and is red here instead of green.
* A skip is red unless ``ALLOWED_SKIPS`` names that test and says why.  The
  table is empty today because the tree has no skips; it is not a place to
  park a red.
* A timeout, a crash, an import error and a child that prints no result are
  all red with the file named.  Known content reds stay red too -- they are
  labelled with their owner so nobody re-diagnoses them, never subtracted.

Usage:
    python3 tool/run_python_tests.py              # the whole manifest
    python3 tool/run_python_tests.py --list       # manifest vs tree, no runs
    python3 tool/run_python_tests.py --only tool/audit/test_audit.py
    python3 tool/run_python_tests.py --json out.json

Exit 0 only when the tree matches the manifest, every file collected at
least its floor, every test asserted something, and nothing failed, errored,
skipped without a documented reason, or timed out.
"""

import argparse
import ast
import contextlib
import io
import json
import os
try:
    import resource
except ImportError:  # not Unix; wall time will have to do
    resource = None
import subprocess
import sys
import time
import traceback
import types
import unittest

# path -> (floor of collected tests, per-file timeout in seconds)
#
# Floors are what each file collected on 2026-12-19, not a target: growing a
# file is fine and needs no edit here, shrinking one is red until a person
# says the tests really went somewhere.  Timeouts are generous on purpose,
# because two of these read a corpus (check_l10n walks every ARB, the phrase
# catalog regenerates every phrase file) and this machine is shared; a
# timeout here is meant to catch a hang, not to grade speed.
MANIFEST = {
    "tool/ai/packs/test_freq_build.py": (3, 300),
    "tool/ai/packs/test_freq_candidates.py": (3, 300),
    "tool/ai/packs/test_gloss.py": (34, 300),
    "tool/ai/packs/test_hand_remove.py": (1, 300),
    "tool/ai/packs/test_pick.py": (2, 300),
    "tool/ai/packs/test_purge.py": (6, 300),
    "tool/ai/packs/test_rules_caps.py": (9, 300),
    "tool/ai/packs/test_seed_input.py": (3, 300),
    "tool/ai/packs/test_translate_all_langs.py": (9, 300),
    "tool/ai/packs/test_verify.py": (5, 300),
    "tool/ai/packs/test_wordindex.py": (6, 300),
    "tool/audit/test_audit.py": (8, 300),
    "tool/audit/test_boundaries.py": (3, 300),
    "tool/audit/test_coverage.py": (4, 300),
    "tool/handwork/test_localization_sources.py": (5, 300),
    "tool/handwork/test_phrase_catalog.py": (7, 900),
    "tool/phrasefactory/test_factory.py": (10, 300),
    "tool/taxonomy/test_phrases.py": (5, 300),
    "tool/taxonomy/test_taxonomy.py": (8, 300),
    "tool/test_check_l10n.py": (15, 900),
}

# "path::test id" -> why skipping this one test is correct, and who decided.
# Empty on measurement: no file in the tree skips anything.  An entry here
# needs a reason a reader can check, not "flaky".
ALLOWED_SKIPS = {}

# Reds that were already known and owned when this runner was written.
# Labelling is not forgiving: these tests run, their failures print in full,
# and the exit code stays 1.  The point is only that the next reader does
# not spend an hour rediscovering a content decision somebody else holds.
# When one of them turns green the runner says so, so the label gets deleted
# instead of outliving its defect.
KNOWN_REDS = {
    "tool/taxonomy/test_taxonomy.py::TaxonomyTest.test_every_app_language_has_all_titles":
        "content, owned by the taxonomy/phrase worker: titles missing for the "
        "recently added languages (ceb, nn, pa_Arab, tg) under assets/taxonomy/names/",
    "tool/handwork/test_phrase_catalog.py::PhraseCatalogTests.test_all_sources_match_csv_and_regenerate":
        "content, owned by the taxonomy/phrase worker: phrase CSVs have drifted "
        "from their Python sources, and which side is right is a content "
        "decision -- a blind regeneration could erase corrections",
}

PRUNE = {".git", "build", "__pycache__", "node_modules", ".dart_tool", ".idea"}
MARKER = "@@PYTHON_TESTS_RESULT@@"


def discover(root):
    """Every test_*.py in the tree, as repo-relative paths."""
    found = []
    for here, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in PRUNE and not d.startswith(".venv")]
        for name in files:
            if name.startswith("test_") and name.endswith(".py"):
                found.append(os.path.relpath(os.path.join(here, name), root))
    return sorted(found)


# --------------------------------------------------------------------------
# child: collect and run one file, count what it actually asserted
# --------------------------------------------------------------------------

class Counter:
    def __init__(self):
        self.n = 0

    def hit(self):
        self.n += 1


def _instrument_asserts(tree):
    """Count plain ``assert`` statements as they execute.

    A counter call goes in front of every assert rather than around its
    test, so the assert keeps its exact semantics: the message is still
    evaluated only on failure, and ``-O`` cannot quietly delete the check
    (the runner refuses ``-O`` anyway).  Static counting would not do --
    the empty tests worth catching are the ones whose asserts are all
    inside a loop over nothing or behind a guard on a missing file.
    """
    def bump():
        return ast.Expr(value=ast.Call(
            func=ast.Name(id="__count_assert__", ctx=ast.Load()), args=[], keywords=[]))

    def walk(node):
        for field, value in ast.iter_fields(node):
            if isinstance(value, list) and value and all(
                    isinstance(v, ast.stmt) for v in value):
                new = []
                for stmt in value:
                    walk(stmt)
                    if isinstance(stmt, ast.Assert):
                        new.append(ast.copy_location(bump(), stmt))
                    new.append(stmt)
                setattr(node, field, new)
            elif isinstance(value, ast.AST):
                walk(value)

    walk(tree)
    return ast.fix_missing_locations(tree)


def _count_unittest_asserts(counter):
    """Wrap TestCase.assert* so a test that asserts nothing cannot hide.

    Calls unittest makes to itself do not count, so the number stays the
    test's own.  Helpers in the test file or beside it do count, which is
    the point: several of these files assert through ``self.bad(...)``.
    """
    for name in list(vars(unittest.TestCase)):
        if not name.startswith("assert"):
            continue
        original = vars(unittest.TestCase)[name]
        if not callable(original):
            continue

        def wrapped(self, *args, _original=original, **kwargs):
            caller = sys._getframe(1).f_code.co_filename
            if os.sep + "unittest" + os.sep not in caller:
                counter.hit()
            return _original(self, *args, **kwargs)

        wrapped.__name__ = name
        setattr(unittest.TestCase, name, wrapped)


def _load(path, root, counter):
    """Import one test file the way running it directly would.

    Five of these files import siblings without touching sys.path
    (``import run``, ``import w5``) and one also wants the repo root
    (``from tool.audit.coverage import ...``), so both go on the path.
    That is the whole reason a bare ``unittest discover`` from the root
    was never going to collect this tree.
    """
    here = os.path.dirname(os.path.abspath(path))
    for entry in (root, here):
        if entry not in sys.path:
            sys.path.insert(0, entry)
    name = "orphan_" + os.path.relpath(path, root).replace(os.sep, "_")[:-3]
    module = types.ModuleType(name)
    module.__file__ = os.path.abspath(path)
    module.__dict__["__count_assert__"] = counter.hit
    sys.modules[name] = module
    with open(path, encoding="utf-8") as fh:
        source = fh.read()
    tree = _instrument_asserts(ast.parse(source, filename=module.__file__))
    exec(compile(tree, module.__file__, "exec"), module.__dict__)
    return module


def _collect(module):
    """unittest cases plus this module's own test_* functions."""
    suite = unittest.TestLoader().loadTestsFromModule(module)
    cases, seen = [], set()

    def flatten(s):
        for item in s:
            if isinstance(item, unittest.TestSuite):
                flatten(item)
            elif item.id() not in seen:
                seen.add(item.id())
                cases.append(item)

    flatten(suite)
    functions = [v for k, v in sorted(vars(module).items())
                 if k.startswith("test_") and isinstance(v, types.FunctionType)
                 and v.__module__ == module.__name__]
    return cases, functions


def _test_id(case):
    return f"{type(case).__name__}.{case._testMethodName}"


class _Result(unittest.TestResult):
    def __init__(self, counter):
        super().__init__()
        self.counter = counter
        self.records = {}
        self._started = None

    def startTest(self, test):
        super().startTest(test)
        self._started = (self.counter.n, time.time())
        self.records[_test_id(test)] = {"status": "pass", "detail": ""}

    def stopTest(self, test):
        super().stopTest(test)
        before, t0 = self._started
        rec = self.records[_test_id(test)]
        rec["assertions"] = self.counter.n - before
        rec["seconds"] = round(time.time() - t0, 3)

    def _mark(self, test, status, detail):
        rec = self.records.setdefault(_test_id(test), {"status": status, "detail": ""})
        # subTest failures arrive one by one; keep them all, and never let a
        # later subTest downgrade an error into a plain failure.
        if rec["status"] != "error":
            rec["status"] = status
        rec["detail"] = (rec["detail"] + "\n" + detail).strip()[:6000]

    def addFailure(self, test, err):
        super().addFailure(test, err)
        self._mark(test, "fail", "".join(traceback.format_exception(*err)))

    def addError(self, test, err):
        super().addError(test, err)
        self._mark(test, "error", "".join(traceback.format_exception(*err)))

    def addSubTest(self, test, subtest, err):
        super().addSubTest(test, subtest, err)
        rec = self.records.setdefault(_test_id(test), {"status": "pass", "detail": ""})
        rec["subtests"] = rec.get("subtests", 0) + 1
        if err is not None:
            rec["subtests_failed"] = rec.get("subtests_failed", 0) + 1
            rec.setdefault("failed_subtests", []).append(
                subtest._subDescription())
            status = "fail" if issubclass(err[0], test.failureException) else "error"
            # The first few tracebacks are the evidence; all 126 of them
            # would bury it.  The count and the names above stay complete.
            if rec["subtests_failed"] <= 3:
                self._mark(test, status, f"subTest {subtest.id()}\n"
                           + "".join(traceback.format_exception(*err)))
            else:
                self._mark(test, status, "")

    def addSkip(self, test, reason):
        super().addSkip(test, reason)
        self._mark(test, "skip", str(reason))

    def addExpectedFailure(self, test, err):
        super().addExpectedFailure(test, err)
        self._mark(test, "skip", "expectedFailure: " + "".join(
            traceback.format_exception(*err))[-400:])

    def addUnexpectedSuccess(self, test):
        super().addUnexpectedSuccess(test)
        self._mark(test, "fail", "unexpected success: an expectedFailure passed")


def run_child(rel, root, collect_only=False):
    counter = Counter()
    out = {"path": rel, "tests": {}, "problems": []}
    path = os.path.join(root, rel)
    if sys.flags.optimize:
        out["problems"].append("python -O deletes plain asserts; refusing to grade")
        return out
    _count_unittest_asserts(counter)
    noise = io.StringIO()
    try:
        with contextlib.redirect_stdout(noise), contextlib.redirect_stderr(noise):
            module = _load(path, root, counter)
            cases, functions = _collect(module)
    except BaseException:
        out["problems"].append("collection failed:\n" + traceback.format_exc()[-6000:])
        return out
    out["collected"] = len(cases) + len(functions)
    out["styles"] = {"unittest": len(cases), "functions": len(functions)}
    if collect_only:
        out["tests"] = {i: {"status": "collected"} for i in
                        [_test_id(c) for c in cases] + [f.__name__ for f in functions]}
        return out

    result = _Result(counter)
    try:
        with contextlib.redirect_stdout(noise), contextlib.redirect_stderr(noise):
            unittest.TestSuite(cases).run(result)
    except BaseException:
        out["problems"].append("unittest run crashed:\n" + traceback.format_exc()[-6000:])
    out["tests"].update(result.records)

    for fn in functions:
        before, t0 = counter.n, time.time()
        rec = {"status": "pass", "detail": ""}
        try:
            with contextlib.redirect_stdout(noise), contextlib.redirect_stderr(noise):
                fn()
        except unittest.SkipTest as e:
            rec = {"status": "skip", "detail": str(e)}
        except AssertionError:
            rec = {"status": "fail", "detail": traceback.format_exc()[-6000:]}
        except BaseException:
            rec = {"status": "error", "detail": traceback.format_exc()[-6000:]}
        rec["assertions"] = counter.n - before
        rec["seconds"] = round(time.time() - t0, 3)
        out["tests"][fn.__name__] = rec

    # A collected test that never produced a record did not run, whatever
    # the suite claimed.
    for expected in [_test_id(c) for c in cases] + [f.__name__ for f in functions]:
        if expected not in out["tests"]:
            out["problems"].append(f"collected but never ran: {expected}")
    out["output_tail"] = noise.getvalue()[-2000:]
    if resource is not None:
        used = resource.getrusage(resource.RUSAGE_SELF)
        out["cpu_seconds"] = round(used.ru_utime + used.ru_stime, 1)
    return out


# --------------------------------------------------------------------------
# parent: manifest against tree, one process per file, honest summary
# --------------------------------------------------------------------------

def judge(rel, got):
    """Problems for one file.  Empty list is the only green."""
    floor, _ = MANIFEST[rel]
    problems = list(got.get("problems") or [])
    collected = got.get("collected")
    if collected is None:
        problems.append("nothing collected (see above)")
    elif collected == 0:
        problems.append("EMPTY: the file collected zero tests, so running it proves nothing")
    elif collected < floor:
        problems.append(f"SHRANK: collected {collected} tests, floor is {floor}")
    for test, rec in sorted((got.get("tests") or {}).items()):
        key = f"{rel}::{test}"
        status = rec.get("status")
        if status == "skip" and key not in ALLOWED_SKIPS:
            problems.append(f"SKIPPED WITHOUT A DOCUMENTED REASON: {test} "
                            f"({rec.get('detail') or 'no reason given'})")
        elif status in ("fail", "error"):
            label = "KNOWN RED" if key in KNOWN_REDS else status.upper()
            scale = (f" ({rec['subtests_failed']}/{rec.get('subtests')} subTests failed: "
                     + ", ".join(rec.get("failed_subtests") or [])[:400] + ")"
                     if rec.get("subtests_failed") else "")
            problems.append(f"{label}: {test}{scale}"
                            + (f" -- {KNOWN_REDS[key]}" if key in KNOWN_REDS else ""))
        elif status == "pass" and not rec.get("assertions"):
            problems.append(f"EMPTY TEST: {test} passed without executing a single "
                            "assertion, so it would pass on anything")
    return problems


def run_file(rel, root, timeout=None, collect_only=False):
    _, own = MANIFEST[rel]
    cmd = [sys.executable, os.path.abspath(__file__), "--child", rel, "--root", root]
    if collect_only:
        cmd.append("--collect")
    t0 = time.time()
    try:
        proc = subprocess.run(cmd, capture_output=True, text=True,
                              timeout=timeout or own, cwd=root)
    except subprocess.TimeoutExpired:
        return {"path": rel, "tests": {}, "seconds": round(time.time() - t0, 1),
                "problems": [f"TIMEOUT after {timeout or own}s: still running, "
                             "so this file is UNKNOWN, not green"]}
    seconds = round(time.time() - t0, 1)
    for line in reversed(proc.stdout.splitlines()):
        if line.startswith(MARKER):
            got = json.loads(line[len(MARKER):])
            got["seconds"] = seconds
            return got
    return {"path": rel, "tests": {}, "seconds": seconds,
            "problems": [f"child exited {proc.returncode} without a result\n"
                         + (proc.stdout + proc.stderr)[-4000:]]}


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--root", default=os.path.dirname(os.path.dirname(
        os.path.abspath(__file__))))
    ap.add_argument("--only", action="append", default=[],
                    help="run just this manifest path (repeatable); the "
                         "manifest-vs-tree check still runs in full")
    ap.add_argument("--list", action="store_true", help="manifest vs tree only")
    ap.add_argument("--collect", action="store_true",
                    help="collect without running (floors still apply)")
    ap.add_argument("--timeout", type=int, help="override every per-file timeout")
    ap.add_argument("--json", help="write the full per-test result here")
    ap.add_argument("--child", help=argparse.SUPPRESS)
    a = ap.parse_args()
    root = os.path.abspath(a.root)

    if a.child:
        print(MARKER + json.dumps(run_child(a.child, root, a.collect),
                                  ensure_ascii=False))
        return 0

    found = discover(root)
    problems = []
    for rel in sorted(set(found) - set(MANIFEST)):
        problems.append(f"UNCLASSIFIED: {rel} is a Python test nobody put in "
                        "the manifest, so nothing runs it")
    for rel in sorted(set(MANIFEST) - set(found)):
        problems.append(f"MISSING: {rel} is in the manifest and not in the tree")
    for rel in a.only:
        if rel not in MANIFEST:
            problems.append(f"--only {rel}: not a manifest path")

    print(f"manifest {len(MANIFEST)} files / {sum(f for f, _ in MANIFEST.values())} "
          f"tests at floor; tree {len(found)} test_*.py; root {root}")
    for p in problems:
        print("RED", p)
    if a.list:
        for rel in sorted(MANIFEST):
            print(f"  {rel}  floor={MANIFEST[rel][0]} timeout={MANIFEST[rel][1]}s"
                  f"  {'present' if rel in found else 'MISSING'}")
        return 1 if problems else 0

    targets = [r for r in sorted(MANIFEST) if r in found
               and (not a.only or r in a.only)]
    results, reds = [], list(problems)
    for rel in targets:
        got = run_file(rel, root, a.timeout, a.collect)
        got["problems"] = judge(rel, got) if not a.collect else (
            list(got.get("problems") or [])
            + ([f"SHRANK/EMPTY: collected {got.get('collected')}, "
                f"floor {MANIFEST[rel][0]}"]
               if (got.get("collected") or 0) < MANIFEST[rel][0] else []))
        results.append(got)
        tests = got.get("tests") or {}
        counts = {}
        for rec in tests.values():
            counts[rec.get("status")] = counts.get(rec.get("status"), 0) + 1
        assertions = sum(r.get("assertions") or 0 for r in tests.values())
        print(f"{'RED ' if got['problems'] else 'ok  '}{rel}: "
              f"collected {got.get('collected')} (floor {MANIFEST[rel][0]}, "
              f"{got.get('styles')}), {counts}, {assertions} assertions, "
              f"{got.get('seconds')}s wall / {got.get('cpu_seconds')}s CPU", flush=True)
        for test, rec in sorted(tests.items()):
            key = f"{rel}::{test}"
            if rec.get("status") == "pass" and key in KNOWN_REDS:
                print(f"     NOTE {test} is green now; delete its KNOWN_REDS label")
        for p in got["problems"]:
            print("    ", p.replace("\n", "\n      "))
            reds.append(f"{rel}: {p.splitlines()[0]}")
        for test, rec in sorted(tests.items()):
            if rec.get("status") in ("fail", "error") and rec.get("detail"):
                print(f"     --- {test}\n" + "\n".join(
                    "     " + l for l in rec["detail"].splitlines()[-25:]))

    total = sum(len(r.get("tests") or {}) for r in results)
    assertions = sum(t.get("assertions") or 0 for r in results
                     for t in (r.get("tests") or {}).values())
    print(f"\n{len(results)}/{len(MANIFEST)} files run, {total} tests, "
          f"{assertions} assertions executed, "
          f"{sum(r.get('seconds') or 0 for r in results):.1f}s of test time")
    if a.only:
        print("(--only: this is a partial run and says nothing about the rest)")
    if reds:
        print(f"RED: {len(reds)} problem(s)")
        for r in reds:
            print(" -", r)
    elif a.collect:
        print("COLLECTED: tree matches manifest and every floor met.  Nothing "
              "ran, so this says nothing about whether any test passes")
    else:
        print("GREEN: tree matches manifest, every floor met, every test asserted "
              "something, nothing skipped, failed or timed out")
    if a.json:
        with open(a.json, "w", encoding="utf-8") as fh:
            json.dump({"root": root, "manifest_problems": problems,
                       "results": results, "reds": reds}, fh,
                      ensure_ascii=False, indent=1)
    return 1 if reds else 0


if __name__ == "__main__":
    raise SystemExit(main())
