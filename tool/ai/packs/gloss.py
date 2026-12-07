"""Meaning bridges ("gloss") for list words that have no shared concept key.

A pack word like German `v_de_01501 = "der Radweg"` has no concept key, so before this module its
only bridge to other app languages was one Arabic meaning (and often none). Now each such word can
carry `gloss: {"en": "bike lane", "hi": "साइकिल लेन", "ar": "مسار الدراجات"}` so the app can explain
it in English, Hindi or Arabic. Hindi is the hub language (packs/expansion_config.json).

Everything here is deterministic validation; models only propose, the critic reviews.
"""
import json
import re

import rules

# gloss field -> (script used for validation, max words)
FIELDS = {'en': ('Latn', 3), 'hi': ('Deva', 3), 'ar': ('Arab', 3)}
BATCH = 100
_LATIN_IN_NON_LATIN = re.compile(r'[A-Za-z]')


def concept_keys(concepts, en_items):
    """Keys that already have a shared meaning in every language (no gloss needed)."""
    keys = set(en_items or {})
    for branch, words in (concepts or {}).items():
        keys.update(f'{branch}.{cid}' for cid in words)
    return keys


def targets(pack, shared):
    """Keys of list words in `pack` that still need a gloss, in stable order."""
    done = pack.get('gloss') if isinstance(pack.get('gloss'), dict) else {}
    return [k for k, w in sorted(pack.get('items', {}).items())
            if k not in shared and k not in done and isinstance(w, str) and w.strip()]


def clean_field(field, value, own_lang):
    """The cleaned gloss text, or None if it is not acceptable for this field."""
    if not isinstance(value, str):
        return None
    text = re.sub(r'\s+', ' ', value.strip())
    script, max_words = FIELDS[field]
    if not text or len(text.split()) > max_words or re.search(r'[()\[\]{}/\\;:,.!?"“”0-9٠-٩०-९]', text):
        return None
    if rules.term_problem(text, script):
        return None
    if field != 'en' and _LATIN_IN_NON_LATIN.search(text):
        return None  # no romanization or mixed-in English
    if field == 'en':
        text = text.lower()
        if rules.BANNED.search(text):
            return None
    return text


def clean_entry(entry, own_lang):
    """{en,hi,ar} from a model answer; the pack's own language is skipped (its word is the gloss).
    Needs a valid English bridge, otherwise the entry is dropped."""
    if not isinstance(entry, dict):
        return None
    out = {}
    for field in FIELDS:
        if field == own_lang.split('-')[0]:
            continue
        text = clean_field(field, entry.get(field), own_lang)
        if text:
            out[field] = text
    return out if out.get('en') else None


def system_prompt(name, script):
    return (f'You link vocabulary of a language-learning app across languages. Each id has a {name} '
            f'word ({script} script). Give its meaning as a short common word or phrase (at most 3 '
            'words, no explanation, no punctuation, no digits) in three bridge languages: '
            '"en" English in lower case; "hi" Hindi in Devanagari script (natural everyday Hindustani, '
            'never English letters, never transliteration); "ar" Arabic in Arabic script. '
            'Give the meaning of the word itself, not a literal translation of its parts. '
            'Never write pronunciation or romanization. ' + rules_text() +
            ' If you are unsure of a word, omit its id. Answer JSON {"id": {"en": "...", "hi": "...", "ar": "..."}}.')


def rules_text():
    return ('Family-friendly app that follows Islamic guidelines: if a word is about alcohol, pork, '
            'gambling, music, romance, violence, weapons or religious symbols, omit its id.')


def review_prompt(name):
    return (f'You are a strict reviewer fluent in {name}, English, Hindi and Arabic. For each id the '
            f'{name} word has three glosses. Flag ids where any gloss has a different meaning than the '
            'word, is a literal or word-for-word calque, is not in the right script (Hindi must be '
            'Devanagari, Arabic must be Arabic script), contains romanization, or is rude or '
            'inappropriate in any common meaning.')


def run(agent, lang, shared, max_batches=12):
    """Adds glosses to one language's pack. Returns how many words were glossed."""
    code, name, script = lang['code'], lang['english'], lang.get('script', 'Latn')
    path, pack = agent.pack_path(code), agent.load_pack(code)
    pending, added = targets(pack, shared), 0
    gloss = pack.setdefault('gloss', {})
    for key in [k for k in gloss if k not in pack['items']]:
        gloss.pop(key)  # the word was removed: its gloss goes with it
    for _ in range(max_batches):
        if not pending or not agent.time_left():
            break
        batch, pending = pending[:BATCH], pending[BATCH:]
        words = {k: pack['items'][k] for k in batch}
        out, label = agent.ask(system_prompt(name, script), json.dumps(words, ensure_ascii=False))
        draft = {}
        for k, v in (out or {}).items():
            entry = clean_entry(v, code) if k in words else None
            if entry:
                draft[k] = entry
        bad = agent.critic(review_prompt(name), {k: {'word': words[k], **v} for k, v in draft.items()}, label)
        if bad is None:
            agent.log(f'- {code} gloss: no independent critic, retried later')
            break
        kept = {k: v for k, v in draft.items() if k not in bad}
        gloss.update(kept)
        ar = pack.setdefault('ar', {})
        for k, v in kept.items():
            if v.get('ar') and k not in ar:
                ar[k] = v['ar']  # older app builds still read the Arabic bridge here
        added += len(kept)
        if kept:
            agent.save_pack(code, pack)
        agent.log(f'- {code} gloss: +{len(kept)} of {len(batch)} (critic dropped {len(draft) - len(kept)})')
    return added

