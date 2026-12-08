#!/usr/bin/env python3
"""zh (simplified) -> zh_Hant (Taiwan phrases) for keys zh_Hant lacks. Needs: pip install opencc-python-reimplemented
usage: python3 tool/handwork/zh_hant_convert.py PACKS_DIR   -> packs/hand/zh_hant_from_zh.csv (additive; hand.run filters)"""
import csv, json, os, sys
R = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
sys.path.insert(0, R + '/tool/ai/packs')
import hand
from opencc import OpenCC
cc = OpenCC('s2twp')
P = sys.argv[1]
con = json.load(open(P + '/concepts.json', encoding='utf-8'))
zh = json.load(open(P + '/zh.json', encoding='utf-8'))['items']
ht = json.load(open(P + '/zh_Hant.json', encoding='utf-8'))['items']
n = 0
with open(R + '/packs/hand/zh_hant_from_zh.csv', 'w', encoding='utf-8', newline='') as f:
    w = csv.writer(f); w.writerow(['branch', 'en', 'zh_Hant'])
    for b, m in con.items():
        for cid, v in m.items():
            k = f'{b}.{cid}'
            if k in zh and k not in ht and str(zh[k]).strip() and hand.concept_id(v['en']) == cid:
                t = cc.convert(str(zh[k]))
                if any(c in t for c in '(（'): continue
                w.writerow([b, v['en'], t]); n += 1
print('rows', n)
