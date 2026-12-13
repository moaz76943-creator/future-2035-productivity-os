#!/usr/bin/env python3
"""Turns returned Gemini CSVs into fill_lines input.
Usage: python3 tool/ai/packs/import_gemini.py NAME "GLOB_OF_COMPLETED_CSVS" OUT_DIR [blank.txt]
blank.txt lines: lang|english   (cells I judged doubtful; they are skipped and must be added to packs/held by hand)
Writes OUT_DIR/in.txt + OUT_DIR/plan.tsv, then run (ONCE per NAME, rebuild the index first):
  python3 tool/ai/packs/fill_lines.py LANGS OUT_DIR/plan.tsv OUT_DIR/in.txt OUT_DIR
  python3 tool/ai/packs/freq_build.py fill . NAME LANGS OUT_DIR/plan_new.tsv OUT_DIR/fill_new.tsv --phrases --fresh
Checks: row length, 48 chars for words or 120 for phrase topics, no '?', no brackets, script of each language."""
import csv, glob, os, re, sys, unicodedata, collections
import rules
name, pat, out = sys.argv[1:4]
bl = set(tuple(l.strip().split('|', 1)) for l in open(sys.argv[4], encoding='utf-8')) if len(sys.argv) > 4 else set()
os.makedirs(out, exist_ok=True)
RNG = {'pa': (0x0A00, 0x0A7F), 'te': (0x0C00, 0x0C7F), 'mr': (0x900, 0x97F), 'ne': (0x900, 0x97F), 'ta': (0xB80, 0xBFF), 'kn': (0xC80, 0xCFF),
       'gu': (0xA80, 0xAFF), 'ml': (0xD00, 0xD7F), 'hy': (0x530, 0x58F), 'ka': (0x10A0, 0x10FF), 'kk': (0x400, 0x4FF), 'mn': (0x400, 0x4FF), 'be': (0x400, 0x4FF), 'mk': (0x400, 0x4FF)}
by = collections.defaultdict(dict); plan = {}; bad = []
for p in sorted(glob.glob(pat)):
    rows = list(csv.reader(open(p, encoding='utf-8-sig'))); L = rows[0][3:]
    for r in rows[1:]:
        if len(r) != len(rows[0]) or not r[0].strip(): bad.append((p, r[:1], 'row length')); continue
        en = r[0].strip().lower(); plan[en] = (en, r[1].strip(), r[2].strip())
        for l, v in zip(L, r[3:]):
            v = v.strip()
            if not v or v == 'SKIP' or (l, en) in bl: continue
            why = None
            limit = rules.PHRASE_LIMIT if r[2].strip().startswith('phrases.') else 48
            if len(v) > limit or '?' in v or '؟' in v or re.search(r'[()\[\]/]', v): why = 'format'
            elif l in RNG and any(c.isalpha() and not RNG[l][0] <= ord(c) <= RNG[l][1] for c in v): why = 'script'
            if why: bad.append((l, en, v, why)); continue
            by[en][l] = v.replace(';', ',').replace('=', '-')
with open(os.path.join(out, 'in.txt'), 'w', encoding='utf-8') as f:
    for en, d in by.items(): f.write(en + '|' + ';'.join(f'{l}={v}' for l, v in d.items()) + '\n')
with open(os.path.join(out, 'plan.tsv'), 'w', encoding='utf-8') as f:
    for t in plan.values(): f.write('\t'.join(t) + '\n')
print(len(plan), 'concepts,', sum(len(d) for d in by.values()), 'cells,', len(bad), 'flagged'); [print(b) for b in bad[:30]]
