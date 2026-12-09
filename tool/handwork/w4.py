"""Wave-4 helper: LANG blocks hold one line per seed of w4_seeds.SEEDS, written 'NNN translation' (NNN = 1-based index, checked).
A line with only the index leaves the cell blank (unsure). Returns T = {section: 'en=col|col...'} for phrases_build.py."""
from w4_seeds import SEEDS
EN = [(sec, l.split('|', 1)[1]) for sec, rows in SEEDS.items() for l in rows.split('\n')]
def listing():
    return '\n'.join('%03d %s' % (i + 1, e) for i, (_, e) in enumerate(EN))
def build(LANG):
    cols = {}
    for c, blk in LANG.items():
        out = []
        lines = [x for x in blk.strip().split('\n')]
        assert len(lines) == len(EN), (c, len(lines), len(EN))
        for i, l in enumerate(lines):
            idx, _, txt = l.strip().partition(' ')
            assert idx == '%03d' % (i + 1), (c, i + 1, l)
            out.append(txt.strip())
        cols[c] = out
    T = {}
    for i, (sec, en) in enumerate(EN):
        T.setdefault(sec, []).append(en + '=' + '|'.join(cols[c][i] for c in LANG))
    return {k: '\n'.join(v) for k, v in T.items()}
