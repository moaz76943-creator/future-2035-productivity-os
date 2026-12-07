"""Words written by hand by the maintainers (packs/hand/<lang>.json: {key: word}) merged into a pack.

Claude's own knowledge of a language is a legitimate source (see packs/PROVENANCE.md). The words stay in
git on claude-dev, so they are reviewable and never lost; the agent adds only keys the pack lacks, after
the same deterministic checks as every new word (script, degenerate text, duplicates in the topic),
and the random spot-check reviews them later like any other word.
"""
import json
import os

import levels
import quality
import rules


def run(agent, lang):
    """Merges packs/hand/<code>.json into the pack. Returns how many words were added."""
    code, script = lang['code'], lang.get('script', 'Latn')
    path = os.path.join(agent.src, 'packs', 'hand', f'{code}.json')
    if not os.path.exists(path):
        return 0
    with open(path, encoding='utf-8') as f:
        hand = json.load(f)
    pack = agent.load_pack(code)
    items, added = pack['items'], {}
    judged = set(items)
    for key, word in sorted(hand.items()):
        if key in judged or not isinstance(word, str):
            continue
        word = quality.normalize(word, code, script)
        if (not word or rules.term_problem(word, script) or quality.word_problems(word, code, script)[0]
                or quality.same_word_in_branch(items, key, word)):
            continue
        items[key] = added[key] = word
    if added:
        levels.tag_pack(pack, code)
        agent.save_pack(code, pack)
        agent.log(f'- {code} hand-written: +{len(added)} words')
    return len(added)
