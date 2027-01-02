#!/usr/bin/env python3
"""Guard: undefined receiver identifiers in hand-written Dart, without Dart/Flutter.

Catches the class that broke learning_repository.dart on 2026-12-20
(`old?.contentVersion` where no `old` existed anywhere): a lowercase name
used as a receiver (`name.` / `name?.`) that never appears in any other
position in its compilation unit (file + parts), is not an import prefix,
and is not a top-level name of an imported local file. A real variable,
field, parameter or getter always shows up at its declaration, which is
never a receiver position, so this stays quiet on correct code.

Limits, stated plainly: this is not the Dart analyzer. It cannot see
undefined names used only bare (`return old;`), type errors, or names that
coincidentally match another declaration in the unit. Package globals used
as receivers may need an entry in GLOBALS. Run `flutter analyze` in CI for
the real thing; this only keeps the known class from returning silently.
"""
import re, sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent if len(sys.argv) < 2 else Path(sys.argv[1])
KW = set("if else for while do switch case return break continue new const final var late this super true false null in is as assert try catch finally throw rethrow await async yield void int double num bool dynamic required static get set".split())
# Inherited members (State/ConsumerState/Notifier/Drift) and package globals:
# these never have a declaration in the unit, so the heuristic must know them.
GLOBALS = {"stdout", "stdin", "stderr", "widget", "ref", "context", "state",
           "mounted", "rootBundle", "utf8", "latin1", "ascii", "base64", "json",
           "gzip", "zlib", "sqlite3", "allTables"}  # utf8/latin1/ascii/base64/json: dart:convert; gzip/zlib: dart:io

def strip(s):
    """Blank comments and string literals, keeping ${...} interpolation code."""
    out = list(s); i = 0; n = len(s)
    def blank(a, b):
        for j in range(a, min(b, n)):
            if out[j] != "\n": out[j] = " "
    def code(i, stop_brace=False):
        depth = 0
        while i < n:
            c = s[i]
            if s.startswith("//", i):
                j = s.find("\n", i); j = n if j < 0 else j; blank(i, j); i = j; continue
            if s.startswith("/*", i):
                j = s.find("*/", i + 2); j = n if j < 0 else j + 2; blank(i, j); i = j; continue
            if c in "\"'":
                i = string(i); continue
            if stop_brace:
                if c == "{": depth += 1
                elif c == "}":
                    if depth == 0: return i
                    depth -= 1
            i += 1
        return i
    def string(i):
        q = s[i]; triple = s.startswith(q * 3, i); start = i
        i += 3 if triple else 1; blank(start, i)
        while i < n:
            if s[i] == "\\" and not triple: blank(i, i + 2); i += 2; continue
            if s.startswith("${", i):
                blank(i, i + 2); j = code(i + 2, True); blank(j, j + 1); i = j + 1; continue
            if triple and s.startswith(q * 3, i): blank(i, i + 3); return i + 3
            if not triple and s[i] == q: blank(i, i + 1); return i + 1
            if not triple and s[i] == "\n": return i
            blank(i, i + 1); i += 1
        return i
    code(0)
    return "".join(out)

def main():
    lib = REPO / "lib"
    files = [p for p in lib.rglob("*.dart")
             if not p.name.endswith((".g.dart", ".freezed.dart")) and "/gen/" not in str(p)]
    by_path = {str(p): p for p in files}
    raw = {p: p.read_text(errors="ignore") for p in files}
    src = {p: strip(t) for p, t in raw.items()}
    units = {p: [p] for p in files}
    for p in files:
        for m in re.finditer(r"^part '([^']+)';", raw[p], re.M):
            q = by_path.get(str((p.parent / m.group(1))))
            if q: units[p].append(q); units[q] = units[p]
    top_cache = {}
    def top_level(q):
        if q not in top_cache:
            names = set()
            if q.exists():
                for line in strip(q.read_text(errors="ignore")).splitlines():
                    if line and not line[0].isspace():
                        m = re.match(r"[\w<>?,\[\] ]+?\s([a-z_]\w*)\s*(?:=|;|\(|=>|{)", line)
                        if m: names.add(m.group(1))
            top_cache[q] = names
        return top_cache[q]
    def imported(p):
        names = set()
        for m in re.finditer(r"(?:import|export) '([^']+)'(?:\s+as\s+(\w+))?", raw[p]):
            if m.group(2): names.add(m.group(2))
            t = m.group(1); q = None
            if t.startswith("package:deep_focus/"): q = lib / t.split("/", 1)[1]
            elif not t.startswith(("dart:", "package:")): q = p.parent / t
            if q: names |= top_level(q)
        return names
    def blocks(s):
        """Brace blocks as (start, end, parent); block 0 is the whole file."""
        bl = [[-1, len(s) + 1, None]]; stack = [0]; ignored = []
        for i, c in enumerate(s):
            if c == "{":
                # Named-parameter lists and set/map literals are not scopes:
                # their brace follows an operator, comma or open paren, while a
                # body brace follows `)`, `async`, a name or `>`.
                prev = s[:i].rstrip()[-1:] 
                if prev in "(,=:[?+-*/!&|":
                    ignored.append(i); continue
                bl.append([i, None, stack[-1]]); stack.append(len(bl) - 1)
            elif c == "}":
                if ignored and (len(stack) == 1 or ignored[-1] > bl[stack[-1]][0]):
                    ignored.pop()
                elif len(stack) > 1:
                    bl[stack.pop()][1] = i
        for b in bl:
            if b[1] is None: b[1] = len(s) + 1
        return bl
    def innermost(bl, pos):
        best = 0
        for i, (a, b, _) in enumerate(bl):
            if a < pos < b and a > bl[best][0]: best = i
        return best
    def depth(bl, i):
        d = 0
        while bl[i][2] is not None: i = bl[i][2]; d += 1
        return d
    flags = []
    for p in files:
        unit = units[p]
        known = KW | GLOBALS
        for f in unit: known |= imported(f)
        # File/class level names from the whole unit (fields, getters, methods,
        # and parameters, which sit before the body brace), so part files and
        # extensions still see the class they extend.
        for f in unit:
            bl = blocks(src[f])
            for t in re.finditer(r"(?<![\w.$])([a-z_]\w*)(?![\w$])", src[f]):
                after = src[f][t.end():t.end()+4].lstrip()
                if not after.startswith((".", "?.")) and depth(bl, innermost(bl, t.start())) <= 1:
                    known.add(t.group(1))
        s = src[p]; bl = blocks(s)
        local = {}  # block -> names seen there in a non-receiver position
        for t in re.finditer(r"(?<![\w.$])([a-z_]\w*)(?![\w$])", s):
            after = s[t.end():t.end()+4].lstrip()
            if not after.startswith((".", "?.")):
                local.setdefault(innermost(bl, t.start()), set()).add(t.group(1))
        seen = set()
        for m in re.finditer(r"(?<![\w.$])([a-z_]\w*)\s*(?:\?\.|\.(?!\.))", s):
            n = m.group(1)
            if n in known or n in seen: continue
            i = innermost(bl, m.start()); found = False
            while i is not None:
                if n in local.get(i, ()): found = True; break
                i = bl[i][2]
            if found: continue
            seen.add(n)
            flags.append(f"{p.relative_to(REPO)}:{s[:m.start()].count(chr(10))+1}: undefined receiver '{n}'")
    if flags:
        print("\n".join(flags)); print(f"FAIL: {len(flags)} undefined receiver(s) in {len(files)} files"); return 1
    print(f"OK: no undefined receivers in {len(files)} hand-written Dart files"); return 0

if __name__ == "__main__":
    sys.exit(main())
