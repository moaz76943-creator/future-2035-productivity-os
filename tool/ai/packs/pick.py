"""Which words the model-driven pipeline asks for next: not the ones we already wrote by hand, the
most common ones first, in the sections where the language is thinnest, and only concepts that pass
the owner's moral/Islamic filter (English concept, its note and its Arabic meaning)."""
import csv
import glob
import json
import os

import hand
import rules


def hand_keys(src, code):
    """Pack keys written by hand for [code] (packs/hand/<code>.json and the language columns of the
    CSV files); the model must not redo them even when a pack lacks them (a rejected cell)."""
    keys = set()
    p = os.path.join(src, 'packs', 'hand', f'{code}.json')
    if os.path.exists(p):
        with open(p, encoding='utf-8') as f:
            keys |= set(json.load(f))
    for path in sorted(glob.glob(os.path.join(src, 'packs', 'hand', '*.csv'))):
        with open(path, encoding='utf-8', newline='') as f:
            for r in csv.DictReader(f):
                if (r.get(code) or '').strip() and r.get('branch') and r.get('en'):
                    keys.add(f"{r['branch']}.{hand.concept_id(r['en'])}")
    return keys


def allowed(c):
    """The owner's filter: nothing unlawful or unwanted, in English, note or Arabic meaning."""
    return not (rules.BANNED.search(str(c.get('en', ''))) or rules.BANNED.search(str(c.get('note', '')))
                or rules.BANNED_AR.search(c.get('ar', '')))


def commonness(c):
    """Everyday words are short and single: one-word concepts first, then shorter ones."""
    en = str(c.get('en', ''))
    return (len(en.split()), len(en))


def section_map(src):
    """concept key 'branch.cid' -> section id (assets/taxonomy/alias.json), {} when absent."""
    p = os.path.join(src, 'assets', 'taxonomy', 'alias.json')
    if not os.path.exists(p):
        return lambda branch, cid: branch
    with open(p, encoding='utf-8') as f:
        a = json.load(f)
    return lambda branch, cid: a['split'].get(branch, {}).get(cid, a['defaults'].get(branch, branch))


def branch_order(concepts, items, src):
    """Branches with the thinnest sections of this language first (the rest keeps its order)."""
    sec = section_map(src)
    have = {}
    for k in items:
        b, _, cid = k.rpartition('.')
        have[sec(b, cid)] = have.get(sec(b, cid), 0) + 1

    def weakest(b):
        return min((have.get(sec(b, cid), 0) for cid in concepts[b]), default=1 << 30)
    return sorted(concepts, key=lambda b: (weakest(b), b))


def todo_for_branch(concepts, key, items, skip, need):
    """Up to [need] missing concepts of one branch: allowed, not hand-written, most common first."""
    out = {}
    for cid, c in sorted(concepts[key].items(), key=lambda kv: commonness(kv[1])):
        k = f'{key}.{cid}'
        if k in items or k in skip or not allowed(c):
            continue
        out[cid] = c
        if len(out) >= need:
            break
    return out
