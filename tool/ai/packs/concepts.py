"""English concepts (shard 0): the user's own lists first, then new words per topic branch.

Every concept passes rules.py and a critic from another provider; anything in doubt is left out.
"""
import re
import time

import levels
import rules

TARGET = levels.max_per_branch()


def import_seed(agent):
    """English seed rows become concepts (shard 0); each keeps its Arabic meaning."""
    added = 0
    for (key, ar), (word, _) in sorted(agent.seeds.get('en', {}).items()):
        cat, _, sub = key.partition('.')
        if sub not in agent.catalog.get(cat, {}).get('subs', {}):
            continue
        have = agent.concepts.setdefault(key, {})
        if any(c.get('ar') == ar or c['en'].lower() == word.lower() for c in have.values()):
            continue
        cid = re.sub(r'[^a-z0-9]+', '_', word.lower()).strip('_')[:30] or 'w'
        if not cid[0].isalpha() or len(cid) < 2:
            cid = 'w_' + cid
        while cid in have:
            cid += '_'
        item = {'en': word, 'note': '', 'emoji': '', 'ar': ar}
        if rules.concept_problem(cid, item):
            agent.log(f'- seed {key} {word}: refused by rules')
            continue
        have[cid] = item
        added += 1
    if added:
        agent.save_concepts()
        agent.log(f'- imported {added} words from the user\'s lists')


def fill(agent, max_branches=40):
    done = 0
    for cat, c, sub, title, key in levels.ordered_branches(agent.catalog):
        have = agent.concepts.setdefault(key, {})
        if len(have) >= TARGET or done >= max_branches or time.time() > agent.concept_until:
            continue
        done += 1
        band = levels.band_hint(len(have), TARGET)
        prompt = (f'Topic: {c["en"]} > {title} (level: {band})\nAlready listed (do not repeat): '
                  f'{", ".join(v["en"] for v in have.values()) or "none"}\n'
                      f'Give {min(40, TARGET - len(have))} more common words for this topic.')
        if cat == 'verbs':
            prompt = (f'Section: verb conjugation, {title}. Already listed (do not repeat): '
                      f'{", ".join(v["en"] for v in have.values()) or "none"}\n'
                      f'Give {min(36, TARGET - len(have))} more items: a very common everyday verb in this tense with '
                      'its pronoun (I, you, he, she, we, they), a few persons per verb, then the next verb.')
            hint = (' Each item is one conjugated form as a short English phrase with its pronoun '
                    '("I write", "she wrote", "we will go", "you open!"); id = verb_pronoun (e.g. write_i, go_we); '
                    'note = "<tense> of to <verb>" so a translator can conjugate it in any language; emoji "".')
        else:
            hint = ''
        system = ('You build vocabulary lists for a language-learning app. ' + hint + rules.POLICY +
                  ' Each item: plain English word (no article), a short note that fixes the sense, '
                  'and one emoji only for objects, food, plants, weather or places ("" for anything '
                  'showing a person, body part or animal). Answer JSON '
                  '{"items":[{"id":"snake_case","en":"...","note":"...","emoji":""}]}')
        out, label = agent.ask(system, prompt)
        new = {}
        for it in (out or {}).get('items', [])[:TARGET]:
            cid = str(it.get('id', '')).strip()
            item = {'en': str(it.get('en', '')).strip(), 'note': str(it.get('note', '')).strip()[:60],
                    'emoji': str(it.get('emoji', '')).strip()}
            if cid in have or any(v['en'].lower() == item['en'].lower() for v in have.values()):
                continue
            if not rules.concept_problem(cid, item):
                new[cid] = item
        bad = agent.critic(f'English vocabulary for "{c["en"]} > {title}". {rules.POLICY} Flag ids that '
                          'break a rule, are not common words for this topic, or whose emoji does not '
                          'match or shows a person, body part or animal.', new, label)
        if bad is None:
            agent.log(f'- concepts {key}: no independent critic, kept for later')
            continue
        for cid in new:
            if cid not in bad:
                have[cid] = new[cid]
        agent.save_concepts()
        agent.log(f'- concepts {key}: +{len(new) - len(bad & set(new))} (critic dropped {len(bad & set(new))})')
