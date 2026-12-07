"""The owner's own word lists as reviewed candidates (packs/candidates/<lang>.csv, made by make_candidates.py).

The lists are good raw material but uneven, so a word enters a pack only when it passes the same
checks as everything else: deterministic audit (already done when the file was made), no duplicate of a
word the pack has, and approval by a reviewer from another provider who sees the word and its Arabic
meaning. Rejected rows go to packs/quarantine/ so nobody reviews them twice. When the Arabic meaning
matches a shared concept that the pack lacks, the word becomes that concept (every app language can
then explain it); otherwise it is a list word with an Arabic bridge.
"""
import csv
import os

import audit
import levels
import quality
import spotcheck

BATCH = 80


def pending(agent, code):
    """Candidate rows not yet in the pack and not yet judged, in file order."""
    path = os.path.join(agent.src, 'packs', 'candidates', f'{code}.csv')
    if not os.path.exists(path):
        return []
    pack = agent.load_pack(code)
    have = set(pack['items'].values())
    judged = set(pack['items']) | set(audit.load(os.path.join(agent.root, 'packs', 'quarantine', f'{code}.json'), {}))
    with open(path, encoding='utf-8', newline='') as f:
        return [r for r in csv.DictReader(f)
                if f"{r['main']}.{r['sub']}.{r['id']}" not in judged and r['target'] not in have]


def run(agent, lang, max_batches=3):
    """Reviews and adds one language's candidates. Returns how many words were added."""
    code, added = lang['code'], 0
    rows = pending(agent, code)
    for _ in range(max_batches):
        if not rows or not agent.time_left():
            break
        batch, rows = rows[:BATCH], rows[BATCH:]
        payload = {r['id']: {'word': r['target'], 'ar': r['ar']} for r in batch}
        bad = agent.critic(spotcheck.review_prompt(lang['english']), payload, '')
        if bad is None:
            agent.log(f'- {code} lists: no independent critic, retried later')
            break
        pack = agent.load_pack(code)
        items, ar, new_lvls, gone = pack['items'], pack.setdefault('ar', {}), {}, {}
        words = set(items.values())
        for r in batch:
            list_key = f"{r['main']}.{r['sub']}.{r['id']}"
            if r['id'] in bad:
                gone[list_key] = {'word': r['target'], 'reason': 'candidate rejected by reviewer'}
                continue
            key = agent.by_ar.get(f"{r['main']}.{r['sub']}", {}).get(r['ar'])
            if not key or key in items:
                key = list_key
            if r['target'] in words or key in items or quality.same_word_in_branch(items, key, r['target']):
                continue
            items[key], ar[key], words = r['target'], r['ar'], words | {r['target']}
            new_lvls[key] = r.get('lvl')
            added += 1
        levels.tag_pack(pack, code, new_lvls)
        audit.write_quarantine(agent.root, code, gone)
        agent.save_pack(code, pack)
        agent.log(f'- {code} lists: +{len([k for k in new_lvls])} reviewed words of {len(batch)} ({len(gone)} rejected)')
    return added
