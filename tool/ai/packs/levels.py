"""Language ability classes, caps and proficiency scales (CEFR/JLPT/HSK/TOPIK), all read from the ONE rules file
packs/language_rules.json (ability_classes, languages[code].ability, scales, branch_tiers, pivot_langs)."""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
CFG_PATH = os.path.normpath(os.path.join(HERE, '..', '..', '..', 'packs', 'language_rules.json'))
_CACHE = None
_DEFAULT_CLASS = {'tier': 4, 'max_items': 4000, 'per_branch': 30, 'max_level': 3}


def cfg():
    global _CACHE
    if _CACHE is None:
        try:
            with open(CFG_PATH, encoding='utf-8') as f:
                _CACHE = json.load(f)
        except (OSError, ValueError):
            _CACHE = {}
    return _CACHE


def _entry(code):
    langs = cfg().get('languages', {})
    return langs.get(code) or langs.get(code.replace('-', '_')) or langs.get(code.split('-')[0].split('_')[0]) or {}


def lang_script(code):
    return _entry(code).get('script')


def lang_class(code):
    """Ability class letter of a language (A very natural ... D hard, V variant); unknown codes get the default class."""
    return _entry(code).get('ability') or cfg().get('default_rule_for_other_languages', {}).get('ability', 'D')


def _class_cfg(code):
    return cfg().get('ability_classes', {}).get(lang_class(code)) or _DEFAULT_CLASS


def lang_tier(code):
    return int(_class_cfg(code).get('tier', 4))


def lang_cap(code):
    """{'tier','per_branch','max_items','max_level'}: a CEILING per language. Packs already above it are left alone."""
    d = _class_cfg(code)
    pb = int(os.environ.get('DF_WORDS_PER_BRANCH') or d.get('per_branch', 25))
    known = _entry(code)   # a language the rules file does not know gets the most careful cap
    return {'tier': int(d.get('tier', 4)), 'per_branch': max(20, pb), 'max_items': int(known.get('max_items') or 2500),
            'max_level': int(d.get('max_level', 2))}


def lang_rules(code, limit=1500):
    """The project's language-specific rules (packs/language_rules.json) as one prompt line."""
    text = ' '.join(str(r) for r in _entry(code).get('rules', []))
    return text[:limit]


def priority_langs():
    """Languages processed first in every round (Hindi is the hub language)."""
    return list(cfg().get('priority_langs', []))


def pivot_langs():
    """Languages used as meaning bridges for list words (gloss.<code>)."""
    return list(cfg().get('pivot_langs', ['ar']))


def max_per_branch():
    classes = cfg().get('ability_classes', {})
    vals = [int(v.get('per_branch', 40)) for v in classes.values()] or [40]
    return max(20, int(os.environ.get('DF_WORDS_PER_BRANCH') or max(vals)))


def scale_for(code):
    scales = cfg().get('scales', {})
    s = scales.get(code) or scales.get(code.split('-')[0]) or scales.get('default') or {'name': 'CEFR', 'labels': ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']}
    return s['name'], s['labels']


def branch_rank(key):
    bt = cfg().get('branch_tiers', {})
    for t in ('1', '2', '3'):
        arr = bt.get(t, [])
        if key in arr:
            return (int(t), arr.index(key))
    return (3, 999)


def ordered_branches(catalog):
    rows = [(cat, c, sub, title, f'{cat}.{sub}') for cat, c in catalog.items() for sub, title in c['subs'].items()]
    return sorted(rows, key=lambda r: branch_rank(r[4]))


def ordered_keys(concepts):
    return sorted(concepts.keys(), key=branch_rank)


def band_hint(have_count, target):
    if have_count < 15:
        return 'A1 core beginner everyday words'
    if have_count < 30:
        return 'A2-B1 practical everyday vocabulary'
    return 'B2-C1 nuanced and advanced vocabulary'


def _label(code, branch_key, idx_in_branch, raw_lvl=None):
    _, labels = scale_for(code)
    max_lvl = min(len(labels), lang_cap(code)['max_level'])
    if raw_lvl is not None and str(raw_lvl).strip().isdigit():
        lv = max(1, min(max_lvl, int(str(raw_lvl).strip())))
        return labels[lv - 1]
    base = branch_rank(branch_key)[0]
    step = 0 if idx_in_branch < 12 else (1 if idx_in_branch < 24 else (2 if idx_in_branch < 36 else 3))
    lv = max(1, min(max_lvl, base + step))
    return labels[lv - 1]


def tag_pack(pack, code, raw_lvls=None):
    scale_name, labels = scale_for(code)
    valid = set(labels)
    tier = lang_tier(code)
    lvls = pack.get('levels') if isinstance(pack.get('levels'), dict) else {}
    changed = pack.get('scale') != scale_name or pack.get('tier') != tier or 'levels' not in pack
    pack['scale'], pack['tier'] = scale_name, tier
    counts = {}
    new_lvls = {}
    for k in pack.get('items', {}):
        b = '.'.join(k.split('.')[:2])
        pos = counts.get(b, 0)
        counts[b] = pos + 1
        cur = lvls.get(k)
        if cur in valid:
            new_lvls[k] = cur
        else:
            new_lvls[k] = _label(code, b, pos, (raw_lvls or {}).get(k))
            changed = True
    pack['levels'] = new_lvls
    pack.pop('pron', None)
    return changed


def concept_index(ar_items):
    """Branch -> {Arabic meaning: concept key} from ar.json's items (concept keys)."""
    out = {}
    for key, meaning in (ar_items or {}).items():
        if isinstance(meaning, str) and meaning.strip():
            out.setdefault('.'.join(key.split('.')[:2]), {}).setdefault(meaning.strip(), key)
    return out


def norm_pack(pack, code, by_ar=None):
    """Any pack -> the map format. Old list items take the concept key of ar.json when
    their branch and Arabic meaning match (so every app language explains them); the
    rest keep their own id. Arabic meanings stay in `ar` (the app's fallback)."""
    if not isinstance(pack, dict):
        pack = {'lang': code, 'names': {}, 'items': {}}
    raw, raw_lvls = pack.get('items'), {}
    if isinstance(raw, list):
        items, ar = {}, {}
        for i, e in enumerate(raw):
            if isinstance(e, dict) and str(e.get('target') or '').strip():
                branch = f"{str(e.get('main') or 'general').strip()}.{str(e.get('sub') or 'core').strip()}"
                meaning = str(e.get('ar') or '').strip()
                k = (by_ar or {}).get(branch, {}).get(meaning) if meaning else None
                if not k or k in items:
                    k = f"{branch}.{str(e.get('id') or f'i_{i}').strip()}"
                if k in items:
                    continue
                if meaning:
                    ar[k] = meaning
                items[k] = str(e.get('target')).strip()
                if e.get('lvl') is not None:
                    raw_lvls[k] = e.get('lvl')
        pack = {'lang': code, 'names': pack.get('names') if isinstance(pack.get('names'), dict) else {}, 'items': items}
        if ar:
            pack['ar'] = ar
    else:
        pack.setdefault('lang', code)
        pack['names'] = pack['names'] if isinstance(pack.get('names'), dict) else {}
        pack['items'] = pack['items'] if isinstance(pack.get('items'), dict) else {}
    tag_pack(pack, code, raw_lvls)
    return pack
