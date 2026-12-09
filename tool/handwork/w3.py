"""Helper for wave-3 data files: LANG blocks hold one translation per line, in the order of phrases25_data.T (104 rows)."""
import phrases25_data as _S
def build(LANG):
    n = sum(len(b.split('\n')) for b in _S.T.values())
    for c, blk in LANG.items():
        assert len(blk.strip().split('\n')) == n, (c, len(blk.strip().split('\n')), n)
    cols = {c: blk.strip().split('\n') for c, blk in LANG.items()}
    T, i = {}, 0
    for sec, b in _S.T.items():
        rows = []
        for l in b.split('\n'):
            rows.append(l.split('=', 1)[0] + '=' + '|'.join(cols[c][i].strip() for c in LANG))
            i += 1
        T[sec] = '\n'.join(rows)
    return T
