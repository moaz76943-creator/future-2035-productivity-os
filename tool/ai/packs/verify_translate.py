"""Translator back-check: translate a written word back to English and compare it with the concept. CHECK ONLY: the
translator's output is never copied as a word, and a word that does not come back to its concept is held, not changed.

Uses the official Google Cloud Translation API (v2). The owner saves the API key on the environment (the network proxy adds the
X-Goog-Api-Key header); without a key every call returns None and the caller falls back to the local checks.
"""
import json
import os
import re
import urllib.request

URL = 'https://translation.googleapis.com/language/translate/v2'
GOOGLE_CODE = {'zh': 'zh-CN', 'zh_Hant': 'zh-TW', 'nb': 'no', 'fil': 'tl', 'he': 'iw', 'fr_CA': 'fr', 'es_419': 'es',
               'pt_PT': 'pt', 'en_GB': 'en'}
_ART = {'a', 'an', 'the', 'to', 'of'}


def _toks(text):
    return [t for t in re.findall(r"[^\W\d_]+", str(text).lower()) if t not in _ART]


def agrees(back, en):
    """The translation back matches the concept: same words, or one is the other plus/minus a word (the table = table)."""
    a, b = _toks(back), _toks(en)
    if not a or not b:
        return False
    return a == b or set(b) <= set(a) or set(a) <= set(b)


def _post(texts, source):
    body = json.dumps({'q': texts, 'source': GOOGLE_CODE.get(source, source), 'target': 'en', 'format': 'text'}).encode()
    headers = {'Content-Type': 'application/json'}
    if os.environ.get('GOOGLE_TRANSLATE_KEY'):   # local use; on the cloud session the proxy adds the header itself
        headers['X-Goog-Api-Key'] = os.environ['GOOGLE_TRANSLATE_KEY']
    with urllib.request.urlopen(urllib.request.Request(URL, body, headers), timeout=60) as r:
        return [t['translatedText'] for t in json.load(r)['data']['translations']]


def back_check(lang, pairs, post=_post):
    """pairs: [(word, english concept)] -> {word: True | False | None}; None = the translator could not be used."""
    out = {}
    words = list(dict.fromkeys(w for w, _ in pairs))
    for i in range(0, len(words), 100):
        chunk = words[i:i + 100]
        try:
            got = post(chunk, lang)
        except Exception:    # no key, no network, quota: never an error, the word just stays unverified
            return {w: None for w, _ in pairs}
        out.update(dict(zip(chunk, got)))
    return {w: agrees(out[w], en) if w in out else None for w, en in pairs}
