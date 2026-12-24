#!/usr/bin/env python3
"""Builds tool/taxonomy/sections.json (tree + counts) and alias.json (old branch -> leaf; split = per-concept exceptions).

Usage: python3 tool/taxonomy/build.py [PACKS_DIR]   (PACKS_DIR holds concepts.json from the
`content-packs` branch; default ./packs).  Exit 1 on any uncovered branch/concept or typo."""
import fnmatch, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from spec_tree import TREE, RETIRED
from spec_rules import R, EXTRA_DEFAULTS

HERE = os.path.dirname(os.path.abspath(__file__))


def leaf_index():
    """old leaf id -> (group, section); R still names leaves, sections merge them."""
    idx, seen = {}, set()
    for g, _, _, secs in TREE:
        for s, _, _, leaves in secs:
            if s in seen:
                sys.exit(f'duplicate section id {s}')
            seen.add(s)
            for lf in leaves:
                if lf in idx:
                    sys.exit(f'duplicate leaf id {lf}')
                idx[lf] = (g, s)
    return idx


def assign(branch, cids, rule, leaves, errs):
    out = {}
    if isinstance(rule, str):
        if rule not in leaves:
            errs.append(f'{branch}: unknown leaf {rule}')
        return {c: rule for c in cids}
    for leaf, toks in rule:
        if leaf not in leaves:
            errs.append(f'{branch}: unknown leaf {leaf}')
        if toks is None:
            for c in cids:
                out.setdefault(c, leaf)
            continue
        for t in toks.split():
            hit = [c for c in cids if fnmatch.fnmatchcase(c, t)]
            if not hit:
                continue  # a concept the purge/filters removed from the packs: its rule token is just stale
            for c in hit:
                out.setdefault(c, leaf)
    for c in cids:
        if c not in out:
            errs.append(f'{branch}: {c} unassigned')
    return out


def main():
    packs = sys.argv[1] if len(sys.argv) > 1 else 'packs'
    concepts = json.load(open(os.path.join(packs, 'concepts.json'), encoding='utf-8'))
    leaves = leaf_index()
    errs, keys, count = [], {}, {}
    for branch in concepts:
        if branch.startswith('phrases.'):
            continue  # phrase sections live in phrase_sections.json (phrase_build.py), not in the word tree
        if branch not in R:
            errs.append(f'{branch}: no rule')
    for branch, rule in R.items():
        if branch not in concepts:
            errs.append(f'rule for unknown branch {branch}')
            continue
        for cid, leaf in assign(branch, list(concepts[branch]), rule, leaves, errs).items():
            g, sec = leaves[leaf]
            keys[f'{branch}.{cid}'] = f'{g}.{sec}.{cid}'
            count.setdefault(sec, set()).add(cid)
    secs_all = {s for _, s in leaves.values()}
    for sec in secs_all:
        if sec not in count:
            errs.append(f'section {sec} is empty')
    if errs:
        print('\n'.join(errs[:80]))
        sys.exit(1)
    groups = []
    for g, gt, ge, secs in TREE:
        sl = [{'id': s, 'en': st, 'emoji': se, 'n': len(count[s])} for s, st, se, _ in secs]
        groups.append({'id': g, 'en': gt, 'emoji': ge, 'sections': sl})
    json.dump({'version': 2, 'groups': groups}, open(f'{HERE}/sections.json', 'w', encoding='utf-8'),
              ensure_ascii=False, indent=1)
    defaults, split = {}, {}
    for branch, rule in R.items():
        defaults[branch] = leaves[rule if isinstance(rule, str) else rule[-1][0]][1]
        if not isinstance(rule, str):
            split[branch] = {k.rsplit('.', 1)[1]: v.split('.')[1] for k, v in keys.items()
                             if k.rsplit('.', 1)[0] == branch and v.split('.')[1] != defaults[branch]}
    # defaults: old branch -> leaf for every concept not listed in split (also concepts added later)
    secs_known = {sec for _, sec in leaves.values()}
    for b, sec in EXTRA_DEFAULTS.items():
        if sec not in secs_known:
            sys.exit(f'EXTRA_DEFAULTS {b}: unknown section {sec}')
        defaults.setdefault(b, sec)
    json.dump({'version': 2, 'defaults': defaults, 'split': split,
               'oldSections': json.load(open(f'{HERE}/legacy_sections.json')),
               'leaves': {**{l: sec for l, (_, sec) in sorted(leaves.items()) if l != sec}, **RETIRED},
               'retired': RETIRED},
              open(f'{HERE}/alias.json', 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'), sort_keys=True)
    sizes = sorted(len(v) for v in count.values())
    print(f'groups {len(groups)} sections {sum(len(g["sections"]) for g in groups)}; '
          f'concepts {len(keys)} -> {len(set(keys.values()))}; section size min {sizes[0]} median {sizes[len(sizes)//2]} max {sizes[-1]}')
    for l, v in sorted(count.items(), key=lambda kv: len(kv[1])):
        if len(v) < 12 or len(v) > 48:
            print(f'  {l}: {len(v)}')


if __name__ == '__main__':
    main()
