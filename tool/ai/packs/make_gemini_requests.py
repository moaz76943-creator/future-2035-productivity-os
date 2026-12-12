#!/usr/bin/env python3
"""Builds numbered Gemini request files (120 rows each) for the languages still missing concepts.
Usage: python3 tool/ai/packs/make_gemini_requests.py "pa,te,mr" OUT_DIR [PREFIX=gemini_r3] [exclude_file_with_english_per_line]
Needs: python3 tool/ai/packs/wordindex.py build .  (run it first, and again after every import).
Columns of each file: english,arabic,topic,<langs>  (empty cell = write it, SKIP = leave).  Religion topics are left out.
The prompt is packs/gemini_prompt_template.txt (edit the language list inside it to match LANGS)."""
import csv, io, os, re, subprocess, sys, collections
langs = sys.argv[1].split(','); out = sys.argv[2]; pre = sys.argv[3] if len(sys.argv) > 3 else 'gemini_r3'
excl = set(l.strip().lower() for l in open(sys.argv[4], encoding='utf-8')) if len(sys.argv) > 4 else set()
os.makedirs(out, exist_ok=True)
miss = collections.defaultdict(set); info = {}
for l in langs:
    p = os.path.join(out, f'p_{l}.tsv')
    subprocess.run([sys.executable, 'tool/ai/packs/wordindex.py', 'plan', '.', l, '9999', p], stdout=subprocess.DEVNULL, check=True)
    for line in open(p, encoding='utf-8'):
        x = line.rstrip('\n').split('\t')
        if len(x) >= 3: miss[x[0]].add(l); info[x[0]] = x[:3]
rel = re.compile(r'relig|islam|prayer|quran', re.I)
keys = sorted((k for k in miss if k not in excl and not rel.search(info[k][2])), key=lambda k: (-len(miss[k]), info[k][2], k))
tpl = open('packs/gemini_prompt_template.txt', encoding='utf-8').read()
M = (len(keys) + 119) // 120
for i in range(M):
    rows = ['english,arabic,topic,' + ','.join(langs)]
    for k in keys[i*120:(i+1)*120]:
        b = io.StringIO(); csv.writer(b, lineterminator='').writerow(info[k] + [('' if l in miss[k] else 'SKIP') for l in langs]); rows.append(b.getvalue())
    open(os.path.join(out, f'{pre}_{i+1:02d}_of_{M:02d}.txt'), 'w', encoding='utf-8').write(tpl.format(part=i+1, total=M) + '## The CSV to complete\n\n' + '\n'.join(rows) + '\n')
print(len(keys), 'concepts,', M, 'files in', out)
