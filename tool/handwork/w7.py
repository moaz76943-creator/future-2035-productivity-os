"""Wave-7 helper (Tier B catch-up): the 523 English seeds of waves 1-4 that had no Tier B cell yet (w7_seeds.json, file order).
A batch is a slice [a:b]; LANG blocks hold one line per seed, 'NNN translation' (NNN = 1-based index inside the slice, checked);
an index-only line (or '-' via mk.py) is a blank cell."""
import json, os
_h = os.path.dirname(os.path.abspath(__file__))
_s = json.load(open(os.path.join(_h, 'w7_seeds.json'), encoding='utf-8'))
_t = json.load(open(os.path.join(_h, '..', 'taxonomy', 'phrase_sections.json'), encoding='utf-8'))
_sec = {p['en']: s['id'] for g in _t['groups'] for s in g['sections'] for p in s['phrases']}
ALL = [(_sec[e], e, '') for e in _s if e in _sec]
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
