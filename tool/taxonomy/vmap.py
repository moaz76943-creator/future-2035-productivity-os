#!/usr/bin/env python3
"""Puts the list-pack words (keys 'v_<lang>_NNNNN', no branch) into sections, per language.
usage: python3 tool/taxonomy/vmap.py PACKS_DIR [--out assets/taxonomy/vmap] [--langs ru,el] [--show N]
Method (no external data): the language's OWN words that already sit in a section give a lexicon
token -> section; a list word gets the section its tokens vote for, and the words next to it in the
list (the lists run in topic blocks) vote too.  Words with no clear vote stay out (the app's "other").
Output: <out>/<lang>.json {key: 'group.section'}; the app reads it when it regroups the pack."""
import collections, glob, json, math, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
TOK = re.compile(r'[^\W\d_]+', re.U)


def load_tax():
    alias = json.load(open(f'{HERE}/alias.json', encoding='utf-8'))
    secs = json.load(open(f'{HERE}/sections.json', encoding='utf-8'))
    grp = {s['id']: g['id'] for g in secs['groups'] for s in g['sections']}
    return alias, grp


def section_of(key, alias, grp):
    parts = key.split('.')
    if len(parts) >= 3 and grp.get(parts[1]) == parts[0]:
        return parts[1]
    b, _, cid = key.rpartition('.')
    if not b:
        return None
    d = alias['defaults'].get(b)
    return None if d is None else alias['split'].get(b, {}).get(cid, d)


def toks(w):
    return [t.lower() for t in TOK.findall(w) if len(t) >= 3]


def classify(items, alias, grp, show=0):
    lex = collections.defaultdict(collections.Counter)
    vkeys = []
    for k, w in items.items():
        if not isinstance(w, str):
            continue
        if re.fullmatch(r'v_[A-Za-z_]+_\d+', k):
            vkeys.append(k)
            continue
        s = section_of(k, alias, grp)
        t = toks(w)
        if s and 0 < len(t) <= 3:
            for x in t:
                lex[x][s] += 1
    if not vkeys:
        return {}
    vkeys.sort(key=lambda k: int(k.rsplit('_', 1)[1]))
    nums = [int(k.rsplit('_', 1)[1]) for k in vkeys]
    df = collections.Counter(x for k in vkeys for x in set(toks(items[k])))
    stop = {x for x, n in df.items() if n > max(12, len(vkeys) // 90)}   # filler of the lists ('new', 'home')
    own = []
    for k in vkeys:
        sc = collections.Counter()
        for x in toks(items[k]):
            c = None if x in stop else lex.get(x)
            if not c:
                continue
            tot = sum(c.values())
            spread = len(c)
            for s, n in c.items():
                sc[s] += (n / tot) / math.sqrt(spread) * min(1.0, math.log(1 + tot))
        own.append(sc)
    out = {}
    for i, k in enumerate(vkeys):
        sc = collections.Counter(own[i])
        for j in range(max(0, i - 4), min(len(vkeys), i + 5)):
            if j != i and abs(nums[j] - nums[i]) <= 4:
                for s, v in own[j].items():
                    sc[s] += 0.35 * v
        if not sc:
            continue
        (s1, v1), *rest = sc.most_common(2)
        v2 = rest[0][1] if rest else 0
        if v1 >= 0.45 and v1 >= 1.25 * v2:
            out[k] = f'{grp[s1]}.{s1}'
    if show:
        import random
        random.Random(1).shuffle(vkeys)
        for k in vkeys[:show]:
            print(f'  {items[k]!r:60} -> {out.get(k)}')
    return out


def main():
    a = sys.argv[1:]
    packs = a[0]
    outd = a[a.index('--out') + 1] if '--out' in a else None
    only = a[a.index('--langs') + 1].split(',') if '--langs' in a else None
    show = int(a[a.index('--show') + 1]) if '--show' in a else 0
    alias, grp = load_tax()
    tot = hit = 0
    for f in sorted(glob.glob(f'{packs}/*.json')):
        code = os.path.basename(f)[:-5]
        if code in ('concepts', 'levels') or (only and code not in only):
            continue
        try:
            j = json.load(open(f, encoding='utf-8'))
        except ValueError:
            continue
        items = j.get('items') if isinstance(j, dict) else None
        if not isinstance(items, dict):
            continue
        nv = sum(1 for k in items if re.fullmatch(r'v_[A-Za-z_]+_\d+', k))
        if not nv:
            continue
        res = classify(items, alias, grp, show)
        tot += nv
        hit += len(res)
        print(f'{code}: list words {nv}, placed {len(res)} ({100 * len(res) // nv}%)')
        if outd and res:
            os.makedirs(outd, exist_ok=True)
            json.dump(res, open(f'{outd}/{code}.json', 'w', encoding='utf-8'), ensure_ascii=False,
                      separators=(',', ':'), sort_keys=True)
    print(f'total {tot}, placed {hit}')


if __name__ == '__main__':
    main()
