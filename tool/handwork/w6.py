"""Wave-5 helper: seeds of w6_seeds.json sorted by level (A1..B2, file order inside). A batch is a slice [a:b]; LANG blocks hold
one line per seed of the slice, 'NNN translation' (NNN = 1-based index inside the slice, checked); index-only line = blank cell."""
import json, os
_L = {'A1': 0, 'A2': 1, 'B1': 2, 'B2': 3}
_d = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'w6_seeds.json'), encoding='utf-8'))
_t = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'taxonomy', 'phrase_sections.json'), encoding='utf-8'))
_ok = {p['en'] for g in _t['groups'] for s in g['sections'] for p in s['phrases'] if not [k for k in p.get('keys', []) if not k.startswith('phrases.')]}
ALL = sorted([(s, x.split('|', 1)[1], x.split('|', 1)[0]) for s, v in _d.items() for x in v if x.split('|', 1)[1] in _ok], key=lambda t: _L[t[2]])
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
