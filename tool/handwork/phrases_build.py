#!/usr/bin/env python3
"""Phrase batch builder. usage: phrases_build.py PACKS_DIR DATA_MODULE OUT_CSV
DATA_MODULE has CODES, SCRIPT and T = {phrase section id: lines 'english=arabic|lang1|...|langN'} (the arabic column may be
omitted when an earlier phrasesNN_data.py already has it).
Every english text must be a phrase of tool/taxonomy/phrase_sections.json (section, level A1-C2 live there).
Writes packs/hand/OUT_CSV (branch phrases.<section>, en, ar, <codes>) and dry-runs each language through hand.run's own
checks, printing every rejected cell with its reason. Blank cell = skipped (not sure). Same en text in every language."""
import copy, importlib, json, os, sys, tempfile
from pathlib import Path
HERE = os.path.dirname(os.path.abspath(__file__))
R = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
sys.path.insert(0, R + '/tool/ai/packs')
import hand, quality, rules, purge
from phrase_catalog import catalog, render, rows_for

P, MOD, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
m = importlib.import_module(MOD)
rows = rows_for(m, catalog())
folder = Path(R) / 'packs/hand'
if Path(OUT).name != OUT or not OUT.endswith('.csv'):
    raise ValueError('Expected a CSV file name')
folder.mkdir(parents=True, exist_ok=True)
out = folder / OUT
if out.is_symlink():
    raise ValueError('Refusing a linked output file')
raw = out.read_bytes() if out.exists() else b''
rendered = render(m.CODES, rows, raw)
print('phrases', len(rows))

con = json.loads((Path(P) / 'concepts.json').read_text(encoding='utf-8'))
class A: pass
def agent(src, c):
    a = A(); a.src = src; a.concepts = c; a.log = lambda x: None; a.save_concepts = lambda: None
    return a
work = tempfile.TemporaryDirectory()
src = work.name
preview = Path(src) / 'packs/hand' / OUT
preview.parent.mkdir(parents=True)
preview.write_bytes(rendered)
con2 = copy.deepcopy(con)
print('new concepts', hand.import_concepts(agent(src, con2)), 'of', len(rows))
total = 0
for code in ['ar'] + m.CODES:
    script = 'Arab' if code == 'ar' else m.SCRIPT[code]
    pack = json.loads((Path(P) / f'{code}.json').read_text(encoding='utf-8'))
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
            word = quality.normalize(cell, code, script)
            why = (rules.term_problem(word, script, phrase=True)
                   or quality.word_problems(word, code, script, phrase=True)[0] or 'duplicate/filter')
            print('  REJ', code, r[1], '->', cell, why)
        words = len(cell.split())
        if cell and script in ('Latn', 'Cyrl', 'Grek') and words > 7:
            print('  LONG', code, cell)
print('TOTAL accepted cells', total)

# Publish only after every language has completed the dry run.
work.cleanup()
if raw != rendered:
    with tempfile.NamedTemporaryFile(dir=folder, delete=False) as tmp:
        staged = Path(tmp.name)
        tmp.write(rendered)
    try:
        staged.chmod(out.stat().st_mode if out.exists() else 0o644)
        staged.replace(out)
    finally:
        staged.unlink(missing_ok=True)
