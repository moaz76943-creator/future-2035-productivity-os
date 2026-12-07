#!/usr/bin/env python3
"""usage: python3 tool/handwork/by_en.py <code> <words.txt>
words.txt lines: `english=word` (first concept whose English is `english`; a repeated plain key = next concept with that English) or `english@N=word` (N-th, 1-based).
Writes tool/handwork/wip/<code>_{a,b,c}.txt (a=0-619, b=620-1214, c=1215-1810; lines `idx word`, blank = skipped).
Prints how many cells were filled and any unknown / ambiguous keys (ambiguous = English appears in several branches)."""
import json, os, sys, collections
W = os.path.dirname(os.path.abspath(__file__))
code, src = sys.argv[1], sys.argv[2]
rows = json.load(open(W + '/allrows.json', encoding='utf8'))
by = collections.defaultdict(list)
for i, (_, en, _) in enumerate(rows): by[en].append(i)
cells, unknown, dup = {}, [], []
seen = collections.Counter()
for l in open(src, encoding='utf8'):
    l = l.strip()
    if not l or l.startswith('#') or '=' not in l: continue
    k, w = l.split('=', 1); k, w = k.strip(), w.strip()
    if '@' in k: k, n = k.rsplit('@', 1); n = int(n)
    else: seen[k] += 1; n = seen[k]   # the 2nd plain line of the same key means its 2nd concept
    if k not in by or n > len(by[k]): unknown.append(k); continue
    i = by[k][n - 1]
    if i in cells: dup.append(k)
    cells[i] = w
os.makedirs(W + '/wip', exist_ok=True)
for p, (a, b) in zip('abc', [(0, 620), (620, 1215), (1215, 1811)]):
    with open(f'{W}/wip/{code}_{p}.txt', 'w', encoding='utf8') as f:
        for i in range(a, b): f.write(f'{i} {cells.get(i, "")}\n')
print('filled', len(cells), 'of', len(rows), '| unknown', unknown[:30], '| repeated', dup[:20])
