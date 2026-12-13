"""Words written by hand by the maintainers (packs/hand/<lang>.json: {key: word}) merged into a pack.

Claude's own knowledge of a language is a legitimate source (see packs/PROVENANCE.md). The words stay in
git on claude-dev, so they are reviewable and never lost; the agent adds only keys the pack lacks, after
the same deterministic checks as every new word (script, degenerate text, duplicates in the topic),
and the random spot-check reviews them later like any other word.
"""
import csv
import glob
import json
import os
import re

import levels
import purge
import quality
import rules


def concept_id(en):
    cid = re.sub(r'[^a-z0-9]+', '_', en.lower()).strip('_')[:30] or 'w'
    return cid if cid[0].isalpha() and len(cid) > 1 else 'w_' + cid


def rows(agent):
    """Hand-written concept rows (packs/hand/*.csv: branch,en,ar,<language columns>...)."""
    out = []
    for path in sorted(glob.glob(os.path.join(agent.src, 'packs', 'hand', '*.csv'))):
        with open(path, encoding='utf-8', newline='') as f:
            out += [r for r in csv.DictReader(f) if r.get('branch') and r.get('en')]
    return out


def import_concepts(agent):
    """New shared concepts (English + Arabic) from the hand-written rows; duplicates by English text
    or Arabic meaning inside a topic are skipped. Returns how many were added."""
    added = 0
    for r in rows(agent):
        have = agent.concepts.setdefault(r['branch'], {})
        cid, en, ar = concept_id(r['en']), r['en'].strip(), (r.get('ar') or '').strip()
        if cid in have or any(c['en'].lower() == en.lower() or (ar and c.get('ar') == ar) for c in have.values()):
            continue
        item = {'en': en, 'note': (r.get('note') or '').strip()[:60], 'emoji': '', 'ar': ar}
        if rules.concept_problem(cid, item, phrase=r['branch'].startswith('phrases.')) or (ar and rules.BANNED_AR.search(ar)):
            continue
        have[cid] = item
        added += 1
    if added:
        agent.save_concepts()
        agent.log(f'- hand-written concepts: +{added}')
    return added


def run(agent, lang):
    """Merges packs/hand/<code>.json into the pack. Returns how many words were added."""
    code, script = lang['code'], lang.get('script', 'Latn')
    path = os.path.join(agent.src, 'packs', 'hand', f'{code}.json')
    hand = {}
    if os.path.exists(path):
        with open(path, encoding='utf-8') as f:
            hand = json.load(f)
    for r in rows(agent):   # a language column in the concept rows is that language's word
        if (r.get(code) or '').strip():
            hand.setdefault(f"{r['branch']}.{concept_id(r['en'])}", r[code].strip())
    if code == 'ar':   # the shared concepts carry an Arabic word each: the Arabic pack gets them as-is
        for branch, cs in agent.concepts.items():
            for cid, c in cs.items():
                if (c.get('ar') or '').strip() and not rules.BANNED_AR.search(c['ar']):
                    hand.setdefault(f'{branch}.{cid}', c['ar'].strip())
    pack = agent.load_pack(code)
    items, added = pack['items'], {}
    judged = set(items) | purge.hand_removals(agent.src).get(code, set())   # reviewed-and-removed cells are not re-added
    for key, word in sorted(hand.items()):
        if key in judged or not isinstance(word, str):
            continue
        word = quality.normalize(word, code, script)
        phrase = key.startswith('phrases.')
        if (not word or rules.term_problem(word, script, phrase=phrase)
                or quality.word_problems(word, code, script, phrase=phrase)[0]
                or quality.same_word_in_branch(items, key, word)):
            continue
        items[key] = added[key] = word
    if added:
        levels.tag_pack(pack, code)
        agent.save_pack(code, pack)
        agent.log(f'- {code} hand-written: +{len(added)} words')
    return len(added)
