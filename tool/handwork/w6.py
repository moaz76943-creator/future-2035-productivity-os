"""Wave-6 helper: seeds of w6_seeds.json sorted by level (A1..B2, file order inside). A batch is a slice [a:b]; LANG blocks hold
one line per seed of the slice, 'NNN translation' (NNN = 1-based index inside the slice, checked); index-only line = blank cell."""
import json
from pathlib import Path
if __package__:
    from .phrase_seed_io import ordered_seeds
else:
    from phrase_seed_io import ordered_seeds

_d = json.loads(Path(__file__).with_name('w6_seeds.json').read_text(encoding='utf-8'))
ALL = ordered_seeds('w6', _d)


def listing(a, b):
    return '\n'.join('%03d %s' % (i + 1, e) for i, (_, e, _l) in enumerate(ALL[a:b]))
def build(LANG, a, b):
    EN = ALL[a:b]; cols = {}
    for c, blk in LANG.items():
        lines = blk.strip().split('\n')
        assert len(lines) == len(EN), (c, len(lines), len(EN))
        out = []
        for i, l in enumerate(lines):
            idx, _, txt = l.strip().partition(' ')
            assert idx == '%03d' % (i + 1), (c, i + 1, l)
            out.append(txt.strip())
        cols[c] = out
    T = {}
    for i, (sec, en, _l) in enumerate(EN):
        T.setdefault(sec, []).append(en + '=' + '|'.join(cols[c][i] for c in LANG))
    return {k: '\n'.join(v) for k, v in T.items()}
