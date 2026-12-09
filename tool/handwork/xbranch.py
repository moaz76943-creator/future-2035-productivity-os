#!/usr/bin/env python3
"""Cross-branch reuse: a concept that is already translated in one branch is translated the same way in another
branch when it has the same English word, the same note and the same Arabic meaning (so the same sense).
usage: python3 tool/handwork/xbranch.py PACKS_DIR  -> packs/hand/xbranch.csv (additive; hand.run filters every cell)"""
import collections, csv, glob, json, os, sys
R = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
sys.path.insert(0, R + '/tool/ai/packs')
import hand, pick
P = sys.argv[1]
con = json.load(open(P + '/concepts.json', encoding='utf-8'))
groups = collections.defaultdict(list)
for b, m in con.items():
    for cid, c in m.items():
        if hand.concept_id(c['en']) == cid and pick.allowed(c):
            groups[(c['en'].lower(), c.get('note', ''), c.get('ar', ''))].append((b, c['en']))
groups = [g for g in groups.values() if len(g) > 1]
rows = collections.defaultdict(dict)   # (branch, en) -> {code: word}
for f in sorted(glob.glob(P + '/*.json')):
    code = os.path.basename(f)[:-5]
    if code in ('concepts', 'media_manifest', 'en'):
        continue
    try:
        it = json.load(open(f, encoding='utf-8')).get('items', {})
    except Exception:
        continue
    for g in groups:
        src = [str(it.get(f'{b}.{hand.concept_id(en)}', '')).strip() for b, en in g]
        word = next((w for w in src if w), '')
        if not word:
            continue
        for (b, en), w in zip(g, src):
            if not w:
                rows[(b, en)][code] = word
codes = sorted({c for d in rows.values() for c in d})
with open(R + '/packs/hand/xbranch.csv', 'w', encoding='utf-8', newline='') as f:
    w = csv.writer(f); w.writerow(['branch', 'en'] + codes)
    for (b, en), d in rows.items():
        w.writerow([b, en] + [d.get(c, '') for c in codes])
print('rows', len(rows), 'languages', len(codes), 'words', sum(len(d) for d in rows.values()))
