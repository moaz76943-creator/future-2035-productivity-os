"""Turns the owner's uploaded word lists into per-language candidate files (packs/candidates/<lang>.csv).

Deterministic only (no model): a row is kept when its word passes the same audit the packs use, its
Arabic meaning passes the content policy, the word is not already in the pack or in quarantine and not
a duplicate of another candidate. A reviewer from another provider still approves each word before it
enters a pack (lists.py). Pronunciation columns are never copied.

    python3 tool/ai/packs/make_candidates.py --packs <content-packs checkout> --out packs/candidates FILE.csv ...
"""
import csv
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import quality  # noqa: E402
import rules  # noqa: E402

COLS = ['lang', 'id', 'lvl', 'pos', 'main', 'sub', 'ar', 'target']
CODE = {'zh-CN': 'zh', 'zh-TW': 'zh_Hant', 'pt-BR': 'pt'}
# letters that only exist in Urdu: a Persian word that has them leaked from the Urdu list
URDU_ONLY = set('ٹڈڑںےہھ')
FILLER = re.compile(r'جداً|للغاية|تماماً|الآن')   # padding the generator of the big lists added to phrases
NEW_TAIL = {'nou', 'nowy', 'nový', 'nová', 'nové', 'ny', 'nytt', 'нов', 'нова', 'новый', 'новая', 'новое', 'νέο', 'νέα', 'yeni', 'نیا', 'نئی', 'جدید'}
NO_SCRIPT = {'am'}   # Ethiopic is not supported by the checks: never imported unreviewed
# Arabic tense/number labels the owner's lists append to verb sentences -> the conjugation section
TENSES = (('verbs.past', re.compile(r'ماضٍ|ماضي')), ('verbs.future', re.compile(r'مستقبل')),
          ('verbs.present', re.compile(r'حاضر|مضارع')), ('verbs.commands', re.compile(r'أمر')))
LABELS = re.compile(r'\s*(ماضٍ|ماضي|حاضر|مضارع|مستقبل|أمر|مفرد|جمع|مستمر|مثنى)(?=\s|$)')


def route(row):
    """(main, sub, ar) for a row: bare verbs join general verbs, tense-labelled verb sentences go to the
    separate verb-conjugation section."""
    main, sub, ar = row['main'], row['sub'], row['ar'].strip()
    if sub == 'verb_conjugation':
        return 'study', 'verbs_daily', ar
    if sub == 'core_verbs':
        for key, rx in TENSES:
            if rx.search(ar):
                return (*key.split('.'), LABELS.sub('', ar).strip() or ar)
    return main, sub, ar


def leak(code, word):
    if code == 'fa' and URDU_ONLY & set(word):
        return True
    tokens = word.split()
    return len(tokens) >= 3 and tokens[-1].lower() in NEW_TAIL   # filler word of the big lists


def known(packs, code):
    words = set()
    for name in (f'packs/{code}.json', f'packs/quarantine/{code}.json'):
        try:
            with open(os.path.join(packs, name), encoding='utf-8') as f:
                d = json.load(f)
        except (OSError, ValueError):
            continue
        d = d.get('items', d) if name.endswith(f'/{code}.json') and 'items' in d else d
        words.update(v if isinstance(v, str) else v.get('word', '') for v in d.values())
    return words


def build(files, packs, scripts):
    seen, rows, stat = {}, {}, {}
    for path in files:
        with open(path, encoding='utf-8-sig', newline='') as f:
            for r in csv.DictReader(f):
                code = CODE.get(r.get('lang', ''), r.get('lang', ''))
                script = scripts.get(code, None if code in NO_SCRIPT else 'Latn')
                word, ar = (r.get('target') or '').strip(), (r.get('ar') or '').strip()
                if not code or code == 'en' or not word or not ar or script is None:
                    continue
                st = stat.setdefault(code, {'rows': 0, 'kept': 0})
                st['rows'] += 1
                word = quality.normalize(word, code, script)
                if quality.word_problems(word, code, script)[0] or leak(code, word) or rules.BANNED_AR.search(ar):
                    continue
                if code not in seen:
                    seen[code] = known(packs, code)
                r['main'], r['sub'], ar = route(r)
                if len(ar.split()) > 6 or len(word.split()) > 6 or (len(ar.split()) > 2 and FILLER.search(ar)):
                    continue   # padded phrases are not vocabulary
                key = (r['main'], r['sub'], ar)
                if word in seen[code] or key in seen.get(code + '#ar', set()):
                    continue
                seen[code].add(word)
                seen.setdefault(code + '#ar', set()).add(key)
                st['kept'] += 1
                rows.setdefault(code, []).append({**{c: (r.get(c) or '').strip() for c in COLS}, 'lang': code, 'ar': ar, 'target': word})
    return rows, stat


def main(argv):
    out, packs = argv[argv.index('--out') + 1], argv[argv.index('--packs') + 1]
    files = [a for a in argv if a.endswith('.csv')]
    with open(os.path.join(HERE, '..', '..', '..', 'lib', 'l10n', 'languages.json'), encoding='utf-8') as f:
        scripts = {x['code']: x.get('script', 'Latn') for x in json.load(f)}
    rows, stat = build(files, packs, scripts)
    os.makedirs(out, exist_ok=True)
    for code, rs in rows.items():
        with open(os.path.join(out, f'{code}.csv'), 'w', encoding='utf-8', newline='') as f:
            w = csv.DictWriter(f, COLS)
            w.writeheader()
            w.writerows(rs)
    for code, s in sorted(stat.items()):
        print(code, s)


if __name__ == '__main__':
    main(sys.argv[1:])
