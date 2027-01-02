#!/usr/bin/env python3
"""Prove run_python_tests.py goes red for the ways a test suite lies.

The sandbox is a fake tree carrying stub files at exactly the manifest's
floors, in the same styles the real tree uses (unittest classes, plain
test_* functions, files with no __main__, a sibling import that only works
with the file's own directory on the path, asserts inside helpers and
loops).  Stubs keep this to seconds and keep it independent of content
reds other people own; what is under test here is the runner's honesty,
not the corpus.

Every mutation must turn the runner red and name the file or test.  The
positive controls matter as much: a runner that is red on a healthy tree
gets switched off within a week.
"""
import importlib.util
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
# The runner under test: the copy in the repository if this script sits
# beside it, otherwise the path given on the command line.
RUNNER = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "run_python_tests.py")
spec = importlib.util.spec_from_file_location("runner", RUNNER)
runner = importlib.util.module_from_spec(spec)
spec.loader.exec_module(runner)
MANIFEST = runner.MANIFEST

FUNCTION_FILES = {"tool/ai/packs/test_purge.py", "tool/taxonomy/test_phrases.py"}
VICTIM = "tool/audit/test_audit.py"          # unittest, no __main__ in the real tree
FN_VICTIM = "tool/taxonomy/test_phrases.py"  # plain functions, asserts in loops


def stub(rel, floor):
    if rel in FUNCTION_FILES:
        body = []
        for i in range(floor):
            body.append(f"def test_stub_{i}():\n"
                        f"    for x in (1, 2, 3):\n        assert x > 0, x\n")
        return "\n".join(body)
    methods = "\n".join(
        f"    def test_stub_{i}(self):\n        self.check({i})\n"
        for i in range(floor))
    # No __main__ anywhere, and the assertion lives in a helper: the two
    # shapes that made the real orphans look green.
    return ("import unittest\n\n\nclass Stub(unittest.TestCase):\n"
            "    def check(self, i):\n        self.assertGreaterEqual(i, 0)\n"
            "        with self.assertRaises(ValueError):\n"
            "            raise ValueError('x')\n\n" + methods)


def build(root):
    for rel, (floor, _) in MANIFEST.items():
        path = os.path.join(root, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        open(path, "w").write(stub(rel, floor))
    # One file imports a sibling the way five real files do, without
    # touching sys.path itself.
    audit = os.path.join(root, "tool/audit")
    open(os.path.join(audit, "run.py"), "w").write("VALUE = 7\n")
    p = os.path.join(root, VICTIM)
    src = open(p).read()
    open(p, "w").write("from run import VALUE\n" + src.replace(
        "self.assertGreaterEqual(i, 0)", "self.assertEqual(VALUE, 7)"))


def run(root, *extra):
    proc = subprocess.run([sys.executable, RUNNER, "--root", root, *extra],
                          capture_output=True, text=True, timeout=600)
    return proc.returncode, proc.stdout + proc.stderr


def edit(root, rel, old, new, count=1):
    p = os.path.join(root, rel)
    src = open(p).read()
    assert old in src, (rel, old)
    open(p, "w").write(src.replace(old, new, count))


CASES = []


def case(name, expect_red, needle):
    def deco(fn):
        CASES.append((name, expect_red, needle, fn))
        return fn
    return deco


@case("healthy tree is green", False, "GREEN")
def _(root):
    pass


@case("growing a file past its floor stays green", False, "GREEN")
def _(root):
    p = os.path.join(root, VICTIM)
    open(p, "a").write("\n    def test_one_more(self):\n        self.assertTrue(1)\n")


@case("planted broken unittest test", True, "FAIL: Stub.test_stub_0")
def _(root):
    edit(root, VICTIM, "self.assertEqual(VALUE, 7)", "self.assertEqual(VALUE, 8)")


@case("planted broken plain-assert function", True, "FAIL: test_stub_0")
def _(root):
    edit(root, FN_VICTIM, "assert x > 0, x", "assert x > 99, x")


@case("manifest file missing from the tree", True, f"MISSING: {VICTIM}")
def _(root):
    os.remove(os.path.join(root, VICTIM))


@case("new test file nobody classified", True, "UNCLASSIFIED: tool/test_brand_new.py")
def _(root):
    open(os.path.join(root, "tool/test_brand_new.py"), "w").write(
        "def test_x():\n    assert 1\n")


@case("empty denominator: file collects zero tests", True, "EMPTY: the file collected zero")
def _(root):
    open(os.path.join(root, VICTIM), "w").write("# the tests were deleted\n")


@case("file shrank below its floor", True, "SHRANK: collected 7 tests, floor is 8")
def _(root):
    edit(root, VICTIM, "def test_stub_7(self):", "def retired_stub_7(self):")


@case("test that asserts nothing", True, "EMPTY TEST: Stub.test_stub_0")
def _(root):
    edit(root, VICTIM, "    def test_stub_0(self):\n        self.check(0)\n",
         "    def test_stub_0(self):\n        pass\n")


@case("vacuous loop over an empty corpus", True, "EMPTY TEST: test_stub_0")
def _(root):
    edit(root, FN_VICTIM, "for x in (1, 2, 3):", "for x in ():")


@case("vacuous guard on a file that is gone", True, "EMPTY TEST: test_stub_0")
def _(root):
    p = os.path.join(root, FN_VICTIM)
    src = open(p).read()
    open(p, "w").write(src.replace(
        "def test_stub_0():\n    for x in (1, 2, 3):\n        assert x > 0, x\n",
        "import os\ndef test_stub_0():\n"
        "    if os.path.exists('/nonexistent/generated.json'):\n"
        "        assert False\n", 1))


@case("skip without a documented reason", True, "SKIPPED WITHOUT A DOCUMENTED REASON")
def _(root):
    edit(root, VICTIM, "    def test_stub_0(self):\n        self.check(0)\n",
         "    @unittest.skip('later')\n    def test_stub_0(self):\n        self.check(0)\n")


@case("expectedFailure parked as a skip", True, "SKIPPED WITHOUT A DOCUMENTED REASON")
def _(root):
    edit(root, VICTIM, "    def test_stub_0(self):\n        self.check(0)\n",
         "    @unittest.expectedFailure\n    def test_stub_0(self):\n"
         "        self.assertEqual(1, 2)\n")


@case("import error at collection", True, "collection failed")
def _(root):
    edit(root, VICTIM, "from run import VALUE", "from run import NOPE")


@case("syntax error at collection", True, "collection failed")
def _(root):
    open(os.path.join(root, VICTIM), "a").write("\ndef broken(:\n")


@case("subTest failures are not swallowed", True, "subTest")
def _(root):
    edit(root, VICTIM, "    def test_stub_0(self):\n        self.check(0)\n",
         "    def test_stub_0(self):\n"
         "        for n in ('a', 'b'):\n"
         "            with self.subTest(name=n):\n"
         "                self.assertEqual(n, 'a')\n")


@case("hanging file times out by name", True, "TIMEOUT")
def _(root):
    edit(root, VICTIM, "    def test_stub_0(self):\n        self.check(0)\n",
         "    def test_stub_0(self):\n        import time; time.sleep(120)\n")


def main():
    failed = 0
    for name, expect_red, needle, mutate in CASES:
        root = tempfile.mkdtemp(prefix="orphan_mut_")
        try:
            build(root)
            mutate(root)
            extra = ("--timeout", "3", "--only", VICTIM) if "hanging" in name else ()
            rc, out = run(root, *extra)
            ok = (rc == 1) == expect_red and needle in out
            # A mutation that also broke the manifest check would be red for
            # the wrong reason; the needle is what pins it to this defect.
            print(f"{'ok  ' if ok else 'FAIL'} {name}: rc={rc} needle={needle!r} "
                  f"{'found' if needle in out else 'MISSING'}")
            if not ok:
                failed += 1
                print("\n".join(out.splitlines()[-30:]))
        finally:
            shutil.rmtree(root, ignore_errors=True)
    print(f"\n{len(CASES) - failed}/{len(CASES)} mutations behaved as required "
          f"(runner: {RUNNER})")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
