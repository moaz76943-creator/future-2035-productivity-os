#!/usr/bin/env python3
"""Print the English concept list for an index range, e.g.  python3 tool/handwork/show.py 620 1215
Output: "idx:english|idx:english|..."  (indices 0..1810, see allrows.json)."""
import json, os, sys
rows = json.load(open(os.path.join(os.path.dirname(__file__), 'allrows.json'), encoding='utf8'))
a = int(sys.argv[1]) if len(sys.argv) > 1 else 0
b = int(sys.argv[2]) if len(sys.argv) > 2 else len(rows)
print('|'.join(f'{i}:{rows[i][1]}' for i in range(a, min(b, len(rows)))))
