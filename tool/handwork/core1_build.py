#!/usr/bin/env python3
"""Core everyday words for sections that were empty in the big languages (greet, feelings, adjectives,
opposites, routine, routine_rest).  Builds packs/hand/core_1.csv (branch,en,<codes>) and dry-runs each
language through tool/ai/packs/hand.run against its real pack.
usage: python3 tool/handwork/core1_build.py PACKS_DIR [MODULE] [OUT.csv]   (content-packs checkout; MODULE has EN + DATA, default core1_data;
the module may define EN itself, else the one below is used)"""
import csv, json, os, shutil, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
R = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
sys.path.insert(0, R + '/tool/ai/packs')
import hand

EN = {
 'greet': 'hello|hi|bye|goodbye|good morning|good afternoon|good evening|good night|how are you|nice to meet you|please|thank you|thanks|you are welcome|sorry|excuse me|see you later|take care|have a nice day|welcome|dear|sir|apologize|invite',
 'feelings': 'angry|anxious|bored|calm|confident|confused|curious|embarrassed|excited|grateful|guilty|happy|homesick|jealous|lonely|nervous|proud|sad|scared|shy|surprised|tired|worried|stressed',
 'adjectives': 'beautiful|boring|busy|cheap|clever|dangerous|difficult|early|easy|expensive|famous|healthy|honest|important|interesting|late|lazy|polite|ready|safe|simple|useful',
 'opposites': 'always|never|begin|end|big|small|clean|dirty|closed|open|cold|hot|dark|day|night|far|near|front|back|high|low|inside|outside|up|down|true|false|win|lose|strong',
 'routine': 'alarm|bedtime|chore|commute|errand|evening|groceries|meeting|morning|plan|prepare|read|routine|schedule|snack|study|tidy|wake|walk|wash|write|deadline',
 'routine_rest': 'bag|brush|clock|clothes|coffee|comb|drink|exercise|jacket|keys|laundry|nap|office|phone|shoes|shower|sleep|socks|towel|wallet|water|traffic|bus',
}


def main():
    import importlib
    global EN
    packs = sys.argv[1] if len(sys.argv) > 1 else 'packs'
    mod = importlib.import_module(sys.argv[2] if len(sys.argv) > 2 else 'core1_data')
    DATA = mod.DATA   # {code: (script, {section: 'w|w|...'})}
    EN = getattr(mod, 'EN', EN)
    SECS = list(EN)
    concepts = json.load(open(f'{packs}/concepts.json', encoding='utf-8'))
    alias = json.load(open(R + '/tool/taxonomy/alias.json', encoding='utf-8'))
    # (branch, en) rows of each section whose English is in our list
    rows, order = [], {}
    for sec in SECS:
        ens = EN[sec].split('|')
        for b, m in concepts.items():
            for cid, v in m.items():
                s = alias['split'].get(b, {}).get(cid, alias['defaults'].get(b))
                if s == sec and v['en'] in ens and hand.concept_id(v['en']) == cid:
                    rows.append((sec, b, v['en']))
    for code, (sc, d) in DATA.items():
        for sec in SECS:
            assert len(d[sec].split('|')) == len(EN[sec].split('|')), (code, sec, len(d[sec].split('|')), len(EN[sec].split('|')))
    codes = list(DATA)
    out = os.path.join(R, 'packs', 'hand', sys.argv[3] if len(sys.argv) > 3 else 'core_1.csv')
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, 'w', encoding='utf-8', newline='') as f:
        w = csv.writer(f)
        w.writerow(['branch', 'en'] + codes)
        for sec, b, en in rows:
            i = EN[sec].split('|').index(en)
            w.writerow([b, en] + [DATA[c][1][sec].split('|')[i] for c in codes])
    print('rows', len(rows), 'for', len(codes), 'languages ->', out)
    for code in codes:
        sc = DATA[code][0]
        src = tempfile.mkdtemp(); os.makedirs(src + '/packs/hand'); shutil.copy(out, src + '/packs/hand/' + os.path.basename(out))
        pack = json.load(open(f'{packs}/{code}.json', encoding='utf-8'))
        before = len(pack['items'])
        class A: pass
        a = A(); a.src = src; a.concepts = {}
        a.load_pack = lambda c, p=pack: p
        a.save_pack = lambda c, p: None
        a.log = lambda m: None
        n = hand.run(a, {'code': code, 'script': sc})
        print(code, 'accepted', n, 'of', len(rows))
        for r in csv.DictReader(open(out, encoding='utf-8')):
            if r[code] and f"{r['branch']}.{hand.concept_id(r['en'])}" not in pack['items']:
                print('  REJ', code, r['branch'], r['en'], r[code])


if __name__ == '__main__':
    main()
