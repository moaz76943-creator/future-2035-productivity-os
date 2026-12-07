"""Turns glosses that many languages share into new shared concepts.

A list word that three or more languages gloss with the same English text (for example "bike lane")
is a concept every language should have. It is added to packs/concepts.json (under the branch the
list words came from), so the translation phase fills it in all languages and the app links it
by key instead of by a bridge text. Every new concept passes the same rules and critic as the rest.
"""
import collections
import glob
import json
import os
import re

import rules

MIN_LANGS = 3


def _slug(text):
    cid = re.sub(r'[^a-z0-9]+', '_', text.lower()).strip('_')[:30]
    return cid if cid and cid[0].isalpha() and len(cid) >= 2 else 'w_' + cid


def candidates(root, known_en, valid_branch):
    """[(branch, en, note)] sorted by how many languages share the gloss (most first)."""
    langs = collections.defaultdict(set)
    branches = collections.defaultdict(collections.Counter)
    notes = collections.defaultdict(lambda: collections.defaultdict(collections.Counter))
    for f in glob.glob(os.path.join(root, 'packs', '*.json')):
        code = os.path.basename(f)[:-5]
        try:
            with open(f, encoding='utf-8') as fh:
                pack = json.load(fh)
        except (OSError, ValueError):
            continue
        for key, g in (pack.get('gloss') or {}).items() if isinstance(pack, dict) else []:
            en = str((g or {}).get('en', '')).strip().lower()
            branch = '.'.join(key.split('.')[:2])
            if not en or en in known_en or not valid_branch(branch):
                continue
            langs[en].add(code)
            branches[en][branch] += 1
            for field in ('ar', 'hi'):
                if g.get(field):
                    notes[en][field][g[field]] += 1
    out = []
    for en, codes in langs.items():
        if len(codes) < MIN_LANGS:
            continue
        note = '; '.join(f'{f}: {c.most_common(1)[0][0]}' for f, c in sorted(notes[en].items()))
        out.append((len(codes), branches[en].most_common(1)[0][0], en, note[:60]))
    return [(b, en, note) for _, b, en, note in sorted(out, reverse=True)]


def run(agent, limit=60):
    """Adds up to `limit` reviewed concepts. Returns how many were added."""
    known = {w['en'].lower() for ws in agent.concepts.values() for w in ws.values()}
    new = {}
    for branch, en, note in candidates(agent.root, known, agent.in_tree):
        have = agent.concepts.setdefault(branch, {})
        cid = _slug(en)
        item = {'en': en, 'note': note, 'emoji': ''}
        if cid in have or rules.concept_problem(cid, item):
            continue
        new[f'{branch}.{cid}'] = item
        if len(new) >= limit:
            break
    if not new:
        return 0
    bad = agent.critic('English vocabulary for a family-friendly language app that follows Islamic '
                       'guidelines. Flag ids that are not common words, break a rule (alcohol, pork, '
                       'gambling, music, romance, violence, weapons, religious symbols, magic), or are '
                       'too ambiguous without their note.', new, None)
    if bad is None:
        agent.log('- promote: no independent critic, retried later')
        return 0
    added = 0
    for full, item in new.items():
        if full in bad:
            continue
        branch, _, cid = full.rpartition('.')
        agent.concepts.setdefault(branch, {})[cid] = item
        added += 1
    agent.save_concepts()
    agent.log(f'- promote: +{added} shared concepts from glosses (critic dropped {len(new) - added})')
    return added
