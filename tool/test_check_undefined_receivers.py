#!/usr/bin/env python3
"""Mutation test: the guard must reject the 2026-12-20 `old?.` bug class."""
import subprocess, sys, tempfile
from pathlib import Path

CHECK = Path(__file__).with_name("check_undefined_receivers.py")
GOOD = """
class Repo {
  Future<int> add({required int contentVersion}) async {
    final existing = await find();
    if (existing != null) return existing.id;
    const sql = "SELECT f.id FROM flashcards f WHERE ${m("f.front")}";
    return contentVersion > 0 ? contentVersion : 0;
  }
  Future<int> record() async {
    final old = await find();
    return old?.total ?? 0;
  }
  bool isWebp(List<int> bytes) =>
      ascii.decode(bytes.sublist(0, 4), allowInvalid: true) == "RIFF" &&
      utf8.decode(bytes).isNotEmpty &&
      base64.encode(bytes).isNotEmpty &&
      json.encode(bytes).isNotEmpty;
}
"""
BAD = GOOD.replace("contentVersion > 0 ? contentVersion : 0",
                   "contentVersion > 0 ? contentVersion : old?.contentVersion ?? 0")

def run(code):
    with tempfile.TemporaryDirectory() as d:
        lib = Path(d) / "lib"; lib.mkdir()
        (lib / "repo.dart").write_text(code)
        return subprocess.run([sys.executable, str(CHECK), d], capture_output=True, text=True)

good, bad = run(GOOD), run(BAD)
assert good.returncode == 0, good.stdout
assert bad.returncode == 1 and "'old'" in bad.stdout, bad.stdout
print("OK: guard passes clean code (incl. SQL in strings) and rejects undefined `old?.`")
