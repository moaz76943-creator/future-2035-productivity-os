#!/usr/bin/env python3
"""Phrase batch builder. usage: phrases_build.py PACKS_DIR DATA_MODULE OUT_CSV
DATA_MODULE has CODES, SCRIPT and T = {phrase section id: lines 'english=arabic|lang1|...|langN'} (the arabic column may be
omitted when an earlier phrasesNN_data.py already has it).
Every english text must be a phrase of tool/taxonomy/phrase_sections.json (section, level A1-C2 live there).
Writes packs/hand/OUT_CSV (branch phrases.<section>, en, ar, <codes>) and dry-runs each language through hand.run's own
checks, printing every rejected cell with its reason. Blank cell = skipped (not sure). Same en text in every language."""
import copy, csv, importlib, json, os, re, shutil, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__))
R = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
sys.path.insert(0, R + '/tool/ai/packs')
import hand, quality, rules, purge

P, MOD, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
m = importlib.import_module(MOD)
tree = json.load(open(R + '/tool/taxonomy/phrase_sections.json', encoding='utf-8'))
where = {p['en']: (s['id'], p['level']) for g in tree['groups'] for s in g['sections'] for p in s['phrases'] if not [k for k in p.get('keys', []) if not k.startswith('phrases.')]}
# Arabic meanings already written in earlier batches (lines of a later batch may omit the ar column)
import glob
AR = {}
for f in sorted(glob.glob(HERE + '/phrases[0-9][0-9]_data.py')):
    mod = importlib.import_module(os.path.basename(f)[:-3])
    if mod is m:
        continue
    for blob in mod.T.values():
        for line in blob.strip().split('\n'):
            en0, rest0 = line.split('=', 1)
            if len(rest0.split('|')) == len(mod.CODES) + 1:
                AR.setdefault(en0, rest0.split('|')[0].strip())
rows, bad, seen = [], [], set()
for sec, blob in m.T.items():
    for line in blob.strip().split('\n'):
        en, rest = line.split('=', 1)
        w = [x.strip() for x in rest.split('|')]
        if len(w) == len(m.CODES) and en in AR:
            w = [AR[en]] + w
        if len(w) != len(m.CODES) + 1:
            bad.append(f'columns {len(w)} != {len(m.CODES) + 1}: {line}'); continue
        if en not in where or where[en][0] != sec:
            bad.append(f'not a seed of section {sec}: {en}'); continue
        if en in seen:
            bad.append(f'twice: {en}'); continue
        seen.add(en)
        rows.append([f'phrases.{sec}', en] + w)
if bad:
    print('\n'.join(bad)); sys.exit(1)
out = R + '/packs/hand/' + OUT
os.makedirs(os.path.dirname(out), exist_ok=True)
with open(out, 'w', encoding='utf-8', newline='') as f:
    wr = csv.writer(f); wr.writerow(['branch', 'en', 'ar'] + m.CODES); wr.writerows(rows)
print('phrases', len(rows))

con = json.load(open(f'{P}/concepts.json', encoding='utf-8'))
class A: pass
def agent(src, c):
    a = A(); a.src = src; a.concepts = c; a.log = lambda x: None; a.save_concepts = lambda: None
    return a
src = tempfile.mkdtemp(); os.makedirs(src + '/packs/hand'); shutil.copy(out, src + '/packs/hand/' + OUT)
con2 = copy.deepcopy(con)
print('new concepts', hand.import_concepts(agent(src, con2)), 'of', len(rows))
total = 0
for code in ['ar'] + m.CODES:
    script = 'Arab' if code == 'ar' else m.SCRIPT[code]
    pack = json.load(open(f'{P}/{code}.json', encoding='utf-8'))
    a = agent(src, con2); a.load_pack = lambda c, p=pack: p; a.save_pack = lambda c, p: None
    before = set(pack['items'])
    n = hand.run(a, {'code': code, 'script': script})
    total += n
    print(code, n, 'of', len(rows))
    got = {k for k in pack['items'] if k not in before}
    for r in rows:
        k = f"{r[0]}.{hand.concept_id(r[1])}"
        cell = r[2] if code == 'ar' else r[3 + m.CODES.index(code)]
        if cell and k not in got:
            why = rules.term_problem(quality.normalize(cell, code, script), script) or quality.word_problems(cell, code, script)[0] or 'duplicate/filter'
            print('  REJ', code, r[1], '->', cell, why)
        words = len(cell.split())
        if cell and script in ('Latn', 'Cyrl', 'Grek') and words > 7:
            print('  LONG', code, cell)
print('TOTAL accepted cells', total)
