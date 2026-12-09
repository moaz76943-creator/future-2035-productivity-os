#!/usr/bin/env python3
"""Builds packs/hand/core_9.csv from core9_data and dry-runs. usage: core9_build.py PACKS_DIR"""
import csv, json, os, shutil, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
R = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
sys.path.insert(0, R + '/tool/ai/packs')
import hand, importlib
m = importlib.import_module(sys.argv[2] if len(sys.argv) > 2 else 'core9_data')
OUT = sys.argv[3] if len(sys.argv) > 3 else 'core_9.csv'
P = sys.argv[1]
con = json.load(open(f'{P}/concepts.json', encoding='utf-8'))
al = json.load(open(R + '/tool/taxonomy/alias.json', encoding='utf-8'))
out = R + '/packs/hand/' + OUT
rows = []
for sec, blob in m.T.items():
    for line in blob.strip().split('\n'):
        en, w = line.split('=', 1); w = w.split('|'); assert len(w) == len(m.CODES), line
        for b, mm in con.items():
            for cid, v in mm.items():
                s = al['split'].get(b, {}).get(cid, al['defaults'].get(b))
                if s == sec and v['en'] == en and hand.concept_id(en) == cid:
                    rows.append([b, en] + w)
with open(out, 'w', encoding='utf-8', newline='') as f:
    wr = csv.writer(f); wr.writerow(['branch', 'en'] + m.CODES); wr.writerows(rows)
print('rows', len(rows))
for i, code in enumerate(m.CODES):
    src = tempfile.mkdtemp(); os.makedirs(src + '/packs/hand'); shutil.copy(out, src + '/packs/hand/' + OUT)
    pack = json.load(open(f'{P}/{code}.json', encoding='utf-8'))
    class A: pass
    a = A(); a.src = src; a.concepts = {}; a.load_pack = lambda c, p=pack: p; a.save_pack = lambda c, p: None; a.log = lambda x: None
    print(code, hand.run(a, {'code': code, 'script': m.SCRIPT[code]}), 'of', len(rows))
