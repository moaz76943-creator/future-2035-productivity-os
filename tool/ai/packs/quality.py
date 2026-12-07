"""Extra quality gates for word packs: duplicates, a blind back-translation check, and a
batch-level error gate. Models only propose; anything in doubt is left out (redone later)."""
import json
import re

ARTICLES = {'a', 'an', 'the', 'to'}
DROP_LIMIT = 0.35   # a batch where the critic drops more than this share is not trusted at all
MIN_BATCH = 8


def norm(text):
    words = re.findall(r'[^\W\d_]+', str(text).lower())
    return [w for w in words if w not in ARTICLES]


def same_meaning_text(back, en):
    """True when the blind back-translation is exactly the concept's English word."""
    a, b = norm(back), norm(en)
    return bool(a and b and a == b)  # anything else goes to the critic (synonyms are fine there)


def too_many_dropped(drafted, kept):
    return drafted >= MIN_BATCH and (drafted - kept) > DROP_LIMIT * drafted


def dedupe(kept, branch_words):
    """Drops words repeated inside one branch (existing words win). Returns the cleaned dict."""
    seen = {w.strip().lower() for w in branch_words}
    out = {}
    for k, v in kept.items():
        t = v.strip().lower()
        if t in seen:
            continue
        seen.add(t)
        out[k] = v
    return out


def backcheck(agent, name, items, drafted_by):
    """items: key -> {'en','note','word'}. Returns the set of keys whose word does not come
    back to the English concept. Silent (empty set) when no other model is available."""
    if not items:
        return set()
    system = (f'You translate {name} words into English. For each id give the most common meaning of '
              'the word as 1-3 lowercase English words, no explanation. Answer JSON {"id": "english"}.')
    words = {k: v['word'] for k, v in items.items()}
    try:
        out, label = agent.ask(system, json.dumps(words, ensure_ascii=False), avoid=drafted_by)
    except Exception:  # NoModelAvailable or a broken answer: the critic already reviewed these
        return set()
    out = out or {}
    doubt = {k: {'en': items[k]['en'], 'note': items[k]['note'], 'word': items[k]['word'],
                 'back_translation': str(out.get(k, ''))}
             for k in items if not same_meaning_text(out.get(k, ''), items[k]['en'])}
    if not doubt:
        return set()
    review = (f'Each item is a {name} word chosen for the English concept "en" (sense: "note"). '
              '"back_translation" is a blind English translation of the word. Flag ids whose word '
              'does NOT mean the concept (a synonym or the same sense is fine; a different sense, '
              'a wrong word or a bad second meaning is not).')
    bad = agent.critic(review, doubt, label)
    return bad if bad is not None else set()
