#!/usr/bin/env python3
"""Review sheets for native speakers: a seeded random sample of the hand-written words of each language.
usage: python3 tool/handwork/review_export.py PACKS_DIR [OUT_DIR=docs/review] [--n 150]
Columns: key,en,ar,word,ok,correction,note  (reviewer fills ok = y/n and, if n, the correction)."""
import csv, glob, json, os, random, sys
R = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
sys.path.insert(0, R + '/tool/ai/packs')
import hand
a = sys.argv[1:]
packs = a[0]
out = a[1] if len(a) > 1 and not a[1].startswith('--') else R + '/docs/review'
n = int(a[a.index('--n') + 1]) if '--n' in a else 150
con = json.load(open(packs + '/concepts.json', encoding='utf-8'))
ar = {f'{b}.{cid}': c.get('ar', '') for b, m in con.items() for cid, c in m.items()}
cells = {}
for f in sorted(glob.glob(R + '/packs/hand/*.csv')):
    for r in csv.DictReader(open(f, encoding='utf-8')):
        for code, w in r.items():
            if code in ('branch', 'en', 'section') or not w or not w.strip():
                continue
            cells.setdefault(code, {})[f"{r['branch']}.{hand.concept_id(r['en'])}"] = (r['en'], w.strip())
os.makedirs(out, exist_ok=True)
for code, d in sorted(cells.items()):
    rnd = random.Random(code)
    keys = sorted(d)
    rnd.shuffle(keys)
    with open(f'{out}/{code}.csv', 'w', encoding='utf-8-sig', newline='') as f:
        w = csv.writer(f); w.writerow(['key', 'en', 'ar', 'word', 'ok', 'correction', 'note'])
        for k in sorted(keys[:n]):
            w.writerow([k, d[k][0], ar.get(k, ''), d[k][1], '', '', ''])
print(len(cells), 'languages ->', out)
