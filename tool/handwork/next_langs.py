#!/usr/bin/env python3
"""Queue of the weakest languages: reads STATS.md from content-packs and tool/handwork/targets.json,
prints gap = target - words on shared concepts, biggest gap first (languages not in a tier = tier D).
usage: git show origin/content-packs:packs/STATS.md | python3 tool/handwork/next_langs.py [N]"""
import json, os, re, sys
T = json.load(open(os.path.join(os.path.dirname(__file__), 'targets.json'), encoding='utf8'))
tier = {c: t for t in 'ABC' for c in T['tier_' + t]}
have = {}
for l in sys.stdin:
    m = re.match(r'\|\s*([\w-]+)\s*\|\s*(\d+)\s*\|\s*(\d+)\s*\|', l)
    if m: have[m.group(1)] = int(m.group(3))
allc = set(tier) | set(have)
rows = []
for c in allc:
    t = tier.get(c, 'D'); goal = T['tiers'][t]; h = have.get(c, 0)
    rows.append((goal - h, c, t, h, goal))
rows.sort(reverse=True)
n = int(sys.argv[1]) if len(sys.argv) > 1 else 30
print('gap lang tier have goal')
for g, c, t, h, goal in rows[:n]: print(g, c, t, h, goal)
