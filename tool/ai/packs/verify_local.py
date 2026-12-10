"""Free local checks of a written word: hunspell spelling + word-frequency attestation. No network after the first
dictionary download, no tokens. Used only to CHECK words Claude wrote; nothing is copied from the dictionaries
(they are downloaded to build/, which is git-ignored, and never shipped).

spell(root, lang, word) / freq(lang, word) -> True (known) / False (unknown) / None (no checker for this language).
"""
import os
import subprocess

REPO_URL = 'https://github.com/wooorm/dictionaries'
# app language code -> folder in that repository (only languages it has)
DICT_DIR = {'bg': 'bg', 'ca': 'ca', 'cs': 'cs', 'da': 'da', 'de': 'de', 'el': 'el', 'en': 'en', 'en_GB': 'en-GB', 'es': 'es',
            'es_419': 'es-MX', 'et': 'et', 'eu': 'eu', 'fa': 'fa', 'fr': 'fr', 'fr_CA': 'fr', 'gl': 'gl', 'hr': 'hr', 'hu': 'hu',
            'hy': 'hy', 'is': 'is', 'it': 'it', 'ka': 'ka', 'ko': 'ko', 'lt': 'lt', 'lv': 'lv', 'mk': 'mk', 'mn': 'mn', 'nb': 'nb',
            'ne': 'ne', 'nl': 'nl', 'pl': 'pl', 'pt': 'pt', 'pt_PT': 'pt-PT', 'ro': 'ro', 'ru': 'ru', 'sk': 'sk', 'sl': 'sl',
            'sr': 'sr', 'sv': 'sv', 'tr': 'tr', 'uk': 'uk', 'vi': 'vi'}
# wordfreq languages usable without extra tokenisers (no zh/ja/ko, no th)
FREQ_LANGS = {'ar', 'bg', 'bn', 'ca', 'cs', 'da', 'de', 'el', 'en', 'es', 'fa', 'fi', 'fil', 'fr', 'hi', 'hu', 'id', 'is', 'it', 'lt',
              'lv', 'mk', 'ms', 'nb', 'nl', 'pl', 'pt', 'ro', 'ru', 'sk', 'sl', 'sv', 'ta', 'tr', 'uk', 'ur', 'vi'}
_DICTS = {}


def _repo(root):
    return os.path.join(root, 'build', 'dicts_repo')


def ensure_dict(root, lang):
    """Path prefix of the lang's hunspell files, downloading just that folder once (sparse git). None if unavailable."""
    name = DICT_DIR.get(lang)
    if not name:
        return None
    prefix = os.path.join(_repo(root), 'dictionaries', name, 'index')
    if os.path.exists(prefix + '.dic'):
        return prefix
    try:
        if not os.path.isdir(_repo(root)):
            os.makedirs(os.path.dirname(_repo(root)), exist_ok=True)
            subprocess.run(['git', 'clone', '-q', '--depth', '1', '--filter=blob:none', '--sparse', REPO_URL, _repo(root)],
                           check=True, capture_output=True, timeout=300)
        subprocess.run(['git', '-C', _repo(root), 'sparse-checkout', 'add', f'dictionaries/{name}'], check=True, capture_output=True, timeout=300)
    except (OSError, subprocess.SubprocessError):
        return None
    return prefix if os.path.exists(prefix + '.dic') else None


def _dict(root, lang):
    if lang not in _DICTS:
        prefix = ensure_dict(root, lang)
        try:
            from spylls.hunspell import Dictionary
            _DICTS[lang] = Dictionary.from_files(prefix) if prefix else None
        except Exception:   # a damaged or missing dictionary only means "no checker", never an error
            _DICTS[lang] = None
    return _DICTS[lang]


def _tokens(word):
    return [t for t in word.replace('-', ' ').replace("'", ' ').replace('’', ' ').split() if t]


def spell(root, lang, word):
    d = _dict(root, lang)
    toks = _tokens(word)
    if d is None or not toks:
        return None
    return all(d.lookup(t) or d.lookup(t.lower()) or d.lookup(t.capitalize()) for t in toks)


def freq(lang, word):
    if lang not in FREQ_LANGS:
        return None
    import wordfreq
    toks = _tokens(word)
    return bool(toks) and all(wordfreq.zipf_frequency(t, lang) > 0 for t in toks)


def local_check(root, lang, word):
    """'ok' when a checker knows the word, 'doubt' when every available checker does not, 'none' when no checker exists."""
    res = [r for r in (spell(root, lang, word), freq(lang, word)) if r is not None]
    if not res:
        return 'none'
    return 'ok' if any(res) else 'doubt'
