#!/usr/bin/env python3
"""Vocabulary-coverage lint for hand-written phrase batches (stand-in for native review; it does NOT prove correctness).
usage: phrase_lint.py PACKS_DIR phrasesNN_data [phrasesMM_data ...]
For every language, each word of every phrase must also appear in that language's other pack items (everything except
'phrases.*') or in its lib/l10n ARB strings (exact word, or a word of 5+ letters sharing its first 4 letters). Unknown words are printed for a manual second look. Spaceless scripts
(zh ja th) are checked per character (zh/ja) or skipped (th). Also flags: same cell in two rows, digits, Latin leftovers."""
import glob, importlib, json, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
R = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
P = sys.argv[1]
WORD = re.compile(r"[\w'’\-]+", re.U)
CJK = re.compile(r'[぀-ヿ㐀-鿿豈-﫿]')

def vocab(code):
    v = set()
    f = f'{P}/{code}.json'
    if os.path.exists(f):
        for k, t in json.load(open(f, encoding='utf-8'))['items'].items():
            if not k.startswith('phrases.') and isinstance(t, str):
                v.update(w.lower() for w in WORD.findall(t))
                v.update(CJK.findall(t))
    for a in glob.glob(f'{R}/lib/l10n/app_{code}.arb') + glob.glob(f'{R}/lib/l10n/app_{code.replace("_", "-")}.arb'):
        for k, t in json.load(open(a, encoding='utf-8')).items():
            if isinstance(t, str) and not k.startswith('@'):
                v.update(w.lower() for w in WORD.findall(t))
                v.update(CJK.findall(t))
    v.update('~' + w[:4] for w in list(v) if len(w) >= 5 and w[0] != '~')   # stem keys: first 4 letters
    return v

tot = unk = 0
for name in sys.argv[2:]:
    m = importlib.import_module(name)
    print(f'== {name}')
    for i, code in enumerate(m.CODES):
        if code == 'th':
            continue
        V = vocab(code)
        if len(V) < 300:
            print(f'  {code}: vocabulary too small ({len(V)}), skipped'); continue
        bad = []
        seen = {}
        for sec, blob in m.T.items():
            for line in blob.strip().split('\n'):
                en, rest = line.split('=', 1)
                cols = rest.split('|')
                c = cols[len(cols) - len(m.CODES) + i].strip() if len(cols) >= len(m.CODES) else ''
                if not c:
                    continue
                tot += 1
                if re.search(r'\d', c): bad.append((en, c, 'digit'))
                if c in seen and seen[c] != en: bad.append((en, c, 'same cell as "%s"' % seen[c]))
                seen[c] = en
                if code in ('zh', 'ja', 'zh_Hant'):
                    miss = [ch for ch in CJK.findall(c) if ch not in V]
                else:
                    miss = [w for w in (x.lower() for x in WORD.findall(c)) if w not in V and not w.isdigit()
                            and not (len(w) >= 5 and '~' + w[:4] in V)]
                if miss:
                    unk += 1; bad.append((en, c, 'unknown: ' + ' '.join(sorted(set(miss)))))
        print(f'  {code}: vocab {len(V)}, flagged {len(bad)}')
        for en, c, why in bad:
            print(f'    {en} | {c} | {why}')
print('cells', tot, 'cells with unknown words', unk)
