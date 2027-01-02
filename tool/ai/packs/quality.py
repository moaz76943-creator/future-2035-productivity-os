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


def same_word_in_branch(items, key, word):
    """True if another word of the same topic already has this exact text (compared without case)."""
    branch = key.rsplit('.', 1)[0] + '.'
    low = word.lower()
    return any(k.startswith(branch) and isinstance(w, str) and w.lower() == low for k, w in items.items())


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


# ---- deterministic audit of finished packs ------------------------------------------------
import unicodedata  # noqa: E402

import rules  # noqa: E402

_INVISIBLE = re.compile('[​‍‎‏‪-‮⁠﻿­]')
_CONTROL = re.compile(r'[\x00-\x08\x0b-\x1f\x7f]')
# Shahmukhi writes ی ک like Persian and Urdu do; leaving pa_Arab out
# kept Arabic ي ك ى in Punjabi words whenever the code arrived whole.
_PERSIAN_LANGS = {'fa', 'ur', 'pa_Arab', 'pa-Arab-PK'}
_ARAB_MAP = {'ي': 'ی', 'ك': 'ک', 'ى': 'ی'}   # ي ك ى -> ی ک ی
_ZWNJ_SCRIPTS = {'Arab'}
_EDGE_PUNCT = re.compile(r'^[\s.,;:!?"“”()\[\]/\\-]+|[\s.,;:!?"“”()\[\]/\\-]+$')
_LATIN = re.compile('[A-Za-z]')


def normalize(text, code, script='Latn'):
    """The same word, cleaned: NFC, no invisible marks (ZWNJ stays in Arabic script), single
    spaces, and the Persian/Urdu letters instead of the Arabic look-alikes."""
    t = unicodedata.normalize('NFC', str(text))
    t = _INVISIBLE.sub('', t)
    if script not in _ZWNJ_SCRIPTS:
        t = t.replace('‌', '')
    if code in _PERSIAN_LANGS or code.split('-')[0] in _PERSIAN_LANGS:
        t = ''.join(_ARAB_MAP.get(ch, ch) for ch in t)
    return re.sub(r'\s+', ' ', t).strip()


REDUPLICATING = {'vi', 'id', 'ms', 'fil', 'tl', 'sw', 'th', 'km', 'my', 'lo', 'jv', 'su', 'ceb', 'hi', 'ur', 'bn',
                 'pa', 'gu', 'mr', 'ne', 'ta', 'te', 'kn', 'ml', 'si', 'fa', 'tr', 'ja', 'ko', 'zh', 'zh_Hant'}


def word_problems(word, code, script, trusted=False, *, phrase=False):
    """(errors, warnings) for one word. Errors are certain defects (the word is quarantined and
    redone); warnings are only reported. `trusted` = the user's own list word (long phrases and
    Latin letters only warn); `script` None = a language the app has no script table for."""
    errors, warns = [], []
    w = str(word)
    if _CONTROL.search(w) or '<' in w or '{' in w:
        errors.append('control character or markup')
    if not w.strip():
        errors.append('empty')
    tokens = w.lower().split()
    # reduplication is a normal word-building device in many languages (vi chuồn chuồn, id laba-laba as
    # 'laba laba', hi धीरे धीरे, ...): exactly two identical tokens pass there; anything longer is degenerate
    redup_ok = code in REDUPLICATING and len(tokens) == 2 and tokens[0] == tokens[1]
    # In Vietnamese "năm năm" means five years and "từ từ" means slowly.
    # Both can occur inside a sentence. Still reject triples and other repeats.
    pairs = {a for a, b in zip(tokens, tokens[1:]) if a == b and len(a) > 1}
    if code == 'vi':
        pairs.difference_update({'năm', 'từ'})
    if phrase and code == 'fr' and len(tokens) > 2:
        pairs.difference_update({'nous', 'vous'})
    # Albanian grammar itself doubles the token: subjunctive të plus the clitic të
    # ("Do të të dërgoj mesazh" = I will text you), sometimes with a third të later.
    if phrase and code == 'sq':
        pairs.discard('të')
    # A phrase is a sentence, so its short function words repeat freely (fr la x3,
    # es de x3, ar في x3); a content word three times, or any token three times in
    # a row, is still degenerate in every mode.
    tripled = any(a == b == c for a, b, c in zip(tokens, tokens[1:], tokens[2:]))
    frequent = any(tokens.count(t) >= 3 for t in set(tokens) if not phrase or len(t) > 2)
    if (pairs and not redup_ok) or tripled or frequent:
        errors.append('repeated word (degenerate text)')
    limit = rules.PHRASE_LIMIT if phrase else 48
    if len(w) > limit:
        (warns if trusted else errors).append(f'longer than {limit} characters')
    if script:
        problem = rules.term_problem(w[:limit], script, phrase=phrase)
        if problem and problem != 'bad text':
            errors.append(problem)
        if script != 'Latn' and _LATIN.search(w):
            (warns if trusted else errors).append('latin letters in a non-Latin script')
    if _EDGE_PUNCT.search(w) and len(w) > 1:
        warns.append('punctuation at the edge')
    return errors, warns


def audit_pack(pack, code, script, concept_keys):
    """Audit one pack. Returns {'errors': [(key, reason)], 'warnings': [(key, reason)]}.
    The user's own list words (keys that are not shared concepts) get warnings for long phrases
    and Latin letters; the agents' concept words are held to the strict rules."""
    out = {'errors': [], 'warnings': []}
    seen = {}
    for key, word in pack.get('items', {}).items():
        errs, warns = word_problems(word, code, script, trusted=key not in concept_keys,
                                    phrase=key.startswith('phrases.'))
        out['errors'] += [(key, e) for e in errs]
        out['warnings'] += [(key, w) for w in warns]
        branch = '.'.join(key.split('.')[:2])
        dup = seen.setdefault((branch, str(word).strip().lower()), key)
        if dup != key:
            out['warnings'].append((key, f'duplicate of {dup}'))
    if 'pron' in pack:
        out['errors'].append(('pron', 'written pronunciation is not allowed'))
    return out


def quarantine(pack, errors):
    """Moves defective words out of the pack (items, levels, gloss, ar). Returns {key: {word, reason}}."""
    gone = {}
    for key, reason in errors:
        if key in pack.get('items', {}):
            gone[key] = {'word': pack['items'].pop(key), 'reason': reason}
            for field in ('levels', 'gloss', 'ar'):
                if isinstance(pack.get(field), dict):
                    pack[field].pop(key, None)
    pack.pop('pron', None)
    return gone


MAX_QUARANTINE_SHARE = 0.5   # more than this many "defects" means the rule is suspect, not the pack


def clean_pack(pack, code, script, concept_keys):
    """Normalizes words and quarantines certain defects. Returns (changed, gone, note).
    Nothing is removed when more than half of a pack would go (a bug in a rule must not wipe a pack)."""
    changed = False
    items = pack.get('items', {})
    for k, w in list(items.items()):
        n = normalize(w, code, script or 'Latn')
        if n and n != w:
            items[k], changed = n, True
    res = audit_pack(pack, code, script, concept_keys)
    bad = {k for k, _ in res['errors'] if k in items}
    if items and len(bad) > MAX_QUARANTINE_SHARE * len(items):
        return changed, {}, f'{len(bad)} of {len(items)} words look defective: not removed, check the rules'
    gone = quarantine(pack, res['errors'])
    return changed or bool(gone), gone, ''
