"""Turns each pack source file into index rows: (lang, word, norm, fold, en, pivot, branch, src)."""
import csv
import glob
import json
import os
import re
import unicodedata

PATTERNS = ('packs/hand/*.csv', 'packs/built/*.json', 'packs/seed/*.csv', 'packs/candidates/*.csv')
ARTICLES = re.compile(r"^(der|die|das|ein|eine|el|la|los|las|un|una|le|les|l'|il|lo|gli|i|o|a|os|as|the|to|de|het|een|en|et)[ ']\s*", re.I)
SKIP_COLS = {'branch', 'en', 'ar', 'note', 'lang', 'id', 'lvl', 'pos', 'main', 'sub', 'target', 'pron'}
# hand CSVs use 'id' as the Indonesian language column (only the lang/id/lvl format uses it as a row id)
HAND_SKIP = SKIP_COLS - {'id'}
_MAP = str.maketrans({'ß': 'ss', 'æ': 'ae', 'œ': 'oe', 'ø': 'o', 'đ': 'd', 'ł': 'l', 'ı': 'i', 'þ': 'th'})
_BASES = ('LATIN', 'GREEK', 'CYRILLIC')


def norm(word):
    w = unicodedata.normalize('NFKC', str(word)).strip().lower()
    w = re.sub(r'[ً-ٟـ]', '', w)          # Arabic diacritics and tatweel
    w = ARTICLES.sub('', w)
    return re.sub(r'\s+', ' ', w.strip(" .,;:!?'\"()"))


def fold(word):
    """norm() without accents on Latin/Greek/Cyrillic letters (lámpara = lampara). Other scripts keep their marks."""
    out, prev = [], ''
    for ch in unicodedata.normalize('NFD', norm(word).translate(_MAP)):
        if unicodedata.category(ch) == 'Mn' and prev.startswith(_BASES):
            continue
        out.append(ch)
        prev = unicodedata.name(ch, '')
    return unicodedata.normalize('NFC', ''.join(out))


_CODES = {}


def valid_codes(root):
    """Language codes of lib/l10n/languages.json (cached). Empty set = unknown, then every column counts."""
    if root not in _CODES:
        try:
            with open(os.path.join(root, 'lib', 'l10n', 'languages.json'), encoding='utf-8') as f:
                _CODES[root] = {l['code'] for l in json.load(f)}
        except (OSError, ValueError):
            _CODES[root] = set()
    return _CODES[root]


def _row(lang, word, en, pivot, branch, src):
    return (lang, word.strip(), norm(word), fold(word), (en or '').strip().lower(), norm(pivot) if pivot else '', branch, src)


def _hand(path, src, codes=frozenset()):
    with open(path, encoding='utf-8', newline='') as f:
        for r in csv.DictReader(f):
            en, branch, ar = (r.get('en') or '').strip(), r.get('branch') or '', (r.get('ar') or '').strip()
            if not en:
                continue
            if ar:
                yield _row('ar', ar, en, ar, branch, src)
            yield _row('en', en, en, ar, branch, src)
            for k, v in r.items():
                if k and k not in HAND_SKIP and (not codes or k in codes) and v and v.strip():
                    yield _row(k, v, en, ar, branch, src)


def _built(path, src):
    try:
        with open(path, encoding='utf-8') as f:
            d = json.load(f)
    except ValueError:
        return
    lang, items = d.get('lang') or os.path.basename(path)[:-5], d.get('items')
    for it in items if isinstance(items, list) else []:
        branch = f"{it.get('main', '')}.{it.get('sub', '')}"
        if it.get('target'):
            yield _row(lang, it['target'], '', it.get('ar'), branch, src)
        if it.get('ar'):
            yield _row('ar', it['ar'], '', it['ar'], branch, src)


def _list_csv(path, src):
    with open(path, encoding='utf-8', newline='') as f:
        for r in csv.DictReader(f):
            lang = r.get('lang') or os.path.basename(path)[:-4]
            if r.get('target'):
                yield _row(lang, r['target'], '', r.get('ar'), f"{r.get('main', '')}.{r.get('sub', '')}", src)


def rows_of(root, src):
    path = os.path.join(root, src)
    if src.startswith('packs/hand/'):
        rows = _hand(path, src, valid_codes(root))
    else:
        rows = (_built if src.endswith('.json') else _list_csv)(path, src)
    return [r for r in rows if r[1]]
