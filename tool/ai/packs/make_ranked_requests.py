#!/usr/bin/env python3
"""Numbered Gemini request files for ONE language, most common English concepts first (needs: pip install wordfreq).
Usage: python3 make_ranked_requests.py LANG OUT_DIR PREFIX FILES ROWS PROMPT_FILE
Takes the concepts LANG still lacks (wordindex plan), drops religion topics, rules.py rejects and sensitive words,
ranks by English frequency (phrases by the mean of their words), writes FILES files of ROWS rows each."""
import csv, io, os, re, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rules
from wordfreq import zipf_frequency
lang, out, pre, files, rows, prompt = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), int(sys.argv[5]), sys.argv[6]
os.makedirs(out, exist_ok=True); p = os.path.join(out, f'p_{lang}.tsv')
subprocess.run([sys.executable, 'tool/ai/packs/wordindex.py', 'plan', '.', lang, '99999', p], stdout=subprocess.DEVNULL, check=True)
REL = re.compile(r'relig|islam|prayer|quran', re.I)
SENS = re.compile(r'\b(sex\w*|porn\w*|nude|naked|rape\w*|masturbat\w*|erotic|genital\w*|vagin\w*|penis|breast\w*|nipple|condom|abortion|gay|lesbian|homosexual\w*|'
                  r'church|christ\w*|jesus|god|gods|bible|jew\w*|israel\w*|hindu\w*|buddh\w*|pagan|satan\w*|demon\w*|devil|hell|heaven|angel|priest|pope|sin|sacred|holy|'
                  r'drug\w*|cocaine|heroin|marijuana|cannabis|alcohol\w*|beer|wine|whisk\w*|vodka|liquor|drunk|gambl\w*|casino|bet|betting|pork|bacon|ham|'
                  r'kill\w*|murder\w*|suicide|terror\w*|bomb\w*|weapon\w*|gun|guns|nazi\w*|fuck\w*|shit\w*|bitch\w*|damn)\b', re.I)
cands = []
for line in open(p, encoding='utf-8'):
    x = line.rstrip('\n').split('\t')
    if len(x) < 3: continue
    en, ar, topic = x[:3]
    if REL.search(topic) or SENS.search(en) or rules.concept_problem('id_x', {'en': en}): continue
    toks = re.findall(r"[a-z']+", en.lower())
    if not toks: continue
    z = sum(zipf_frequency(t, 'en') for t in toks) / len(toks)
    if len(toks) == 1 and z < 2.8: continue           # rare words and names
    cands.append((-(z + (0.5 if len(toks) > 1 else 0)), en, ar, topic))
cands.sort()
sel = cands[:files * rows]
tpl = open(prompt, encoding='utf-8').read()
for i in range(files):
    chunk = sel[i * rows:(i + 1) * rows]
    if not chunk: break
    body = ['english,arabic,topic,' + lang]
    for _, en, ar, tp in chunk:
        b = io.StringIO(); csv.writer(b, lineterminator='').writerow([en, ar, tp, '']); body.append(b.getvalue())
    open(os.path.join(out, f'{pre}_{i+1:02d}_of_{files:02d}.txt'), 'w', encoding='utf-8').write(
        tpl.format(part=i + 1, total=files, pre=pre) + '## The CSV to complete\n\n' + '\n'.join(body) + '\n')
print(len(cands), 'eligible,', len(sel), 'selected, last z=%.2f' % (-sel[-1][0]) if sel else 'none')
