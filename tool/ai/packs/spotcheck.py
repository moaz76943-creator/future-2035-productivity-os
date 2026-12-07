"""Random spot-check of words that are already in a pack, so latent mistakes are found for free.

Every run each language gets a small random sample re-reviewed by a critic from another provider
(never the one that wrote the pack). Flagged words go to packs/quarantine/ and are redone later, and
`pack['qa'] = {'checked': N, 'flagged': M}` keeps a running error rate that shows in packs/STATS.md.
One short request per language: this is the cheapest way to keep quality honest while staying fast.
"""
import json
import random

import audit

SAMPLE = 40


def review_prompt(name):
    return (f'You are a strict native-level reviewer of {name}. Each id has a {name} word and, when known, '
            'its meaning in English or Arabic. Flag an id if the word is misspelled, is not a real natural '
            f'{name} word or phrase, is in the wrong language or script, does not match the given meaning, '
            'is a literal word-for-word calque, or is rude or inappropriate in any common meaning.')


def sample(pack, en_items, n=SAMPLE, rng=random):
    """{key: {word, en?, ar?}} for up to n random words (never the ones already quarantined)."""
    items = pack.get('items', {})
    gloss = pack.get('gloss') if isinstance(pack.get('gloss'), dict) else {}
    ar = pack.get('ar') if isinstance(pack.get('ar'), dict) else {}
    out = {}
    for k in rng.sample(sorted(items), min(n, len(items))):
        row = {'word': items[k]}
        meaning = en_items.get(k) or (gloss.get(k) or {}).get('en')
        if meaning:
            row['en'] = meaning
        if ar.get(k):
            row['ar'] = ar[k]
        out[k] = row
    return out


def error_rate(pack):
    qa = pack.get('qa') if isinstance(pack.get('qa'), dict) else {}
    checked = qa.get('checked', 0)
    return qa.get('flagged', 0) / checked if checked else None


def run(agent, lang, en_items, n=SAMPLE):
    """Reviews a random sample of one language. Returns how many words were flagged (None: no critic)."""
    code = lang['code']
    pack = agent.load_pack(code)
    if len(pack.get('items', {})) < n:
        return 0
    rows = sample(pack, en_items, n)
    bad = agent.critic(review_prompt(lang['english']), rows, '')
    if bad is None:
        return None
    bad &= set(rows)
    qa = pack.setdefault('qa', {})
    qa['checked'], qa['flagged'] = qa.get('checked', 0) + len(rows), qa.get('flagged', 0) + len(bad)
    gone = {}
    for k in bad:
        gone[k] = {'word': pack['items'].pop(k), 'reason': 'spot-check: reviewer flagged it'}
        for field in ('levels', 'gloss', 'ar'):
            if isinstance(pack.get(field), dict):
                pack[field].pop(k, None)
    audit.write_quarantine(agent.root, code, gone)
    agent.save_pack(code, pack)
    agent.log(f'- {code} spot-check: {len(bad)} of {len(rows)} flagged')
    return len(bad)
