#!/usr/bin/env python3
"""Build packs/hand/concepts_N.csv from pipe text files and dry-run it (concepts import + hi merge).
usage: build_concepts.py <out.csv> <in1.txt> [in2.txt ...]   lines: branch|en|ar|hi  (# = comment)
Needs content-packs concepts.json / hi.json copies in $PACKS (default: scratchpad)."""
import csv, glob, json, os, shutil, sys, tempfile
out, ins = sys.argv[1], sys.argv[2:]
rows = []
for p in ins:
    for l in open(p, encoding='utf8'):
        l = l.strip()
        if not l or l.startswith('#'):
            continue
        parts = [x.strip() for x in l.split('|')]
        assert len(parts) == 4, l
        rows.append(parts)
with open(out, 'w', encoding='utf8', newline='') as f:
    w = csv.writer(f); w.writerow(['branch', 'en', 'ar', 'hi']); w.writerows(rows)
print('rows', len(rows))
R = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
sys.path.insert(0, R + '/tool/ai/packs')
import hand
S = os.environ.get('PACKS', '/tmp/claude-0/s/315516776908/scratchpad/')
concepts = json.load(open(S + 'concepts.json')); hi = json.load(open(S + 'hi.json'))
src = tempfile.mkdtemp(); os.makedirs(src + '/packs/hand')
for p in glob.glob(R + '/packs/hand/concepts_*.csv'):
    if os.path.abspath(p) != os.path.abspath(out):
        shutil.copy(p, src + '/packs/hand/')
shutil.copy(out, src + '/packs/hand/concepts_new.csv')
class A: pass
a = A(); a.src = src; a.concepts = concepts
a.load_pack = lambda c: hi; a.save_pack = lambda c, p: None; a.log = lambda m: None
a.save_concepts = lambda: None
before = {b: set(v) for b, v in concepts.items()}
added = hand.import_concepts(a)
mine = {(r[0], hand.concept_id(r[1])) for r in rows}
new_ok = sum(1 for b, c in mine if c in concepts.get(b, {}) and c not in before.get(b, ()))
print('new concepts accepted', new_ok, 'of', len(rows))
for b, c in sorted(mine):
    if c not in concepts.get(b, {}): print('CONCEPT-REJ', b, c)
n_before = len(hi['items'])
hand.run(a, {'code': 'hi', 'script': 'Deva'})
print('hi words added', len(hi['items']) - n_before)
for b, en, ar, h in rows:
    if f"{b}.{hand.concept_id(en)}" not in hi['items']: print('HI-REJ', b, en, h)
