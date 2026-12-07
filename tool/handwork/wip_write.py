#!/usr/bin/env python3
"""usage: python3 tool/handwork/wip_write.py <code> <part a|b|c> <start_idx> <expected_total> <chunk.txt> [--append]
chunk.txt lines are 'START: w|w|w...' (blank word = skip); START must equal the running index (catches shifted entries)
Appends/writes 'idx word' lines to tool/handwork/wip/<code>_<part>.txt."""
import sys, os
code, part, start, total, chunk = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), sys.argv[5]
out = os.path.join(os.path.dirname(__file__), 'wip', f'{code}_{part}.txt')
items = []
for l in open(chunk, encoding='utf8').read().split('\n'):
    if not l.strip(): continue
    s, rest = l.split(':', 1)
    assert int(s) == start + len(items), (s, start + len(items), 'shifted before', l[:60])
    items += [x.strip() for x in rest.split('|')]
with open(out, 'a' if '--append' in sys.argv else 'w', encoding='utf8') as f:
    for k, x in enumerate(items): f.write(f'{start + k} {x}\n')
print('wrote', len(items), 'next idx', start + len(items), '/ file lines', sum(1 for _ in open(out, encoding='utf8')))
