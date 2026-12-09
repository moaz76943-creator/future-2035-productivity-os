#!/usr/bin/env python3
"""Per-language work lists for hand batches (no AI needed).
usage: python3 tool/taxonomy/gaps.py PACKS_DIR [OUT_DIR] [--langs xx,yy] [--top 150]
Writes OUT_DIR/<lang>.csv (branch,en,section; thinnest section first, then most common word first, only
concepts that pass the owner's moral filter and are not hand-written yet) and prints one summary line per language."""
import csv, json, os, sys, glob
HERE = os.path.dirname(os.path.abspath(__file__))
R = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, R + '/tool/ai/packs')
import pick


def main():
    a = sys.argv[1:]
    packs = a[0]
    out = a[1] if len(a) > 1 and not a[1].startswith('--') else None
    top = int(a[a.index('--top') + 1]) if '--top' in a else 150
    only = a[a.index('--langs') + 1].split(',') if '--langs' in a else None
    con = json.load(open(f'{packs}/concepts.json', encoding='utf-8'))
    alias = json.load(open(f'{HERE}/alias.json', encoding='utf-8'))
    sec = lambda b, c: alias['split'].get(b, {}).get(c, alias['defaults'].get(b))
    ui = [x['code'] for x in json.load(open(R + '/lib/l10n/languages.json', encoding='utf-8'))]
    for code in only or ui:
        p = f'{packs}/{code}.json'
        if not os.path.exists(p):
            continue
        items = json.load(open(p, encoding='utf-8')).get('items', {})
        hand = pick.hand_keys(R, code)
        have, rows = {}, []
        for b, m in con.items():
            for cid, c in m.items():
                s = sec(b, cid)
                if str(items.get(f'{b}.{cid}', '')).strip():
                    have[s] = have.get(s, 0) + 1
        for b, m in con.items():
            for cid, c in m.items():
                if f'{b}.{cid}' in items or f'{b}.{cid}' in hand or not pick.allowed(c):
                    continue
                s = sec(b, cid)
                rows.append((have.get(s, 0), pick.commonness(c), b, c['en'], s))
        rows.sort()
        print(f'{code}: have {sum(have.values())}, open {len(rows)}, thinnest {rows[0][4] if rows else "-"}')
        if out:
            os.makedirs(out, exist_ok=True)
            with open(f'{out}/{code}.csv', 'w', encoding='utf-8', newline='') as f:
                w = csv.writer(f); w.writerow(['branch', 'en', 'section'])
                w.writerows((b, en, s) for _, _, b, en, s in rows[:top])


if __name__ == '__main__':
    main()
