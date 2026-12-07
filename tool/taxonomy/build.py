#!/usr/bin/env python3
"""Builds tool/taxonomy/sections.json (tree + counts) and alias.json (old branch -> leaf; split = per-concept exceptions).

Usage: python3 tool/taxonomy/build.py [PACKS_DIR]   (PACKS_DIR holds concepts.json from the
`content-packs` branch; default ./packs).  Exit 1 on any uncovered branch/concept or typo."""
import fnmatch, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from spec_tree import TREE
from spec_rules import R

HERE = os.path.dirname(os.path.abspath(__file__))


def leaf_index():
    idx = {}
    for g, _, _, secs in TREE:
        for s, _, _, leaves in secs:
            for lf, _, _ in leaves:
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
                errs.append(f'{branch}: token {t!r} matches nothing')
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
        if branch not in R:
            errs.append(f'{branch}: no rule')
    for branch, rule in R.items():
        if branch not in concepts:
            errs.append(f'rule for unknown branch {branch}')
            continue
        for cid, leaf in assign(branch, list(concepts[branch]), rule, leaves, errs).items():
            g = leaves[leaf][0]
            keys[f'{branch}.{cid}'] = f'{g}.{leaf}.{cid}'
            count.setdefault(leaf, set()).add(cid)
    for leaf in leaves:
        if leaf not in count:
            errs.append(f'leaf {leaf} is empty')
    if errs:
        print('\n'.join(errs[:80]))
        sys.exit(1)
    groups = []
    for g, gt, ge, secs in TREE:
        sl = []
        for s, st, se, lvs in secs:
            sl.append({'id': s, 'en': st, 'emoji': se,
                       'leaves': [{'id': l, 'en': t, 'emoji': e, 'n': len(count[l])} for l, t, e in lvs]})
        groups.append({'id': g, 'en': gt, 'emoji': ge, 'sections': sl})
    json.dump({'version': 1, 'groups': groups}, open(f'{HERE}/sections.json', 'w', encoding='utf-8'),
              ensure_ascii=False, indent=1)
    defaults, split = {}, {}
    for branch, rule in R.items():
        defaults[branch] = rule if isinstance(rule, str) else rule[-1][0]
        if not isinstance(rule, str):
            split[branch] = {k.rsplit('.', 1)[1]: v.split('.')[1] for k, v in keys.items()
                             if k.rsplit('.', 1)[0] == branch and v.split('.')[1] != defaults[branch]}
    # defaults: old branch -> leaf for every concept not listed in split (also concepts added later)
    json.dump({'version': 1, 'defaults': defaults, 'split': split},
              open(f'{HERE}/alias.json', 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'), sort_keys=True)
    sizes = sorted(len(v) for v in count.values())
    print(f'groups {len(groups)} sections {sum(len(g["sections"]) for g in groups)} leaves {len(leaves)}; '
          f'concepts {len(keys)} -> {len(set(keys.values()))}; leaf size min {sizes[0]} median {sizes[len(sizes)//2]} max {sizes[-1]}')
    for l, v in sorted(count.items(), key=lambda kv: len(kv[1])):
        if len(v) < 12 or len(v) > 48:
            print(f'  {l}: {len(v)}')


if __name__ == '__main__':
    main()
