"""Reports over the word index: coverage, stats, sample, audit, dupes. Languages come from lib/l10n/languages.json."""
import collections
import json
import os
import random

import quality


def languages(root):
    path = os.path.join(root, 'lib', 'l10n', 'languages.json')
    try:
        with open(path, encoding='utf-8') as f:
            return {l['code']: l for l in json.load(f)}
    except (OSError, ValueError):
        return {}


def coverage(root, db, target=None):
    """Rows: (code, unique words, concepts with an English link, remaining to target). Includes languages with zero words."""
    langs = languages(root)
    uniq = dict(db.execute('SELECT lang, COUNT(DISTINCT fold) FROM words GROUP BY lang'))
    conc = dict(db.execute("SELECT lang, COUNT(DISTINCT en) FROM words WHERE en!='' GROUP BY lang"))
    codes = sorted(set(langs) | set(uniq), key=lambda c: -uniq.get(c, 0))
    import levels
    cap = lambda c: target if target else levels.lang_cap(c)['max_items']  # default: each language's own cap
    return [(c, uniq.get(c, 0), conc.get(c, 0), max(0, cap(c) - uniq.get(c, 0))) for c in codes]


def audit(root, db, lang, limit=15):
    """Runs quality.word_problems on every distinct word of one language. Returns (checked, Counter reason, examples)."""
    script = (languages(root).get(lang) or {}).get('script')
    reasons, examples, n = collections.Counter(), collections.defaultdict(list), 0
    for (w,) in db.execute('SELECT DISTINCT word FROM words WHERE lang=?', (lang,)):
        n += 1
        errs, _ = quality.word_problems(w, lang, script, trusted=True)
        for e in errs:
            reasons[e] += 1
            if len(examples[e]) < limit:
                examples[e].append(w)
    return n, reasons, examples


def dupes(db, lang=None):
    q = ("SELECT lang, branch, norm, GROUP_CONCAT(DISTINCT en) FROM words WHERE en!='' AND branch!='' "
         + ('AND lang=? ' if lang else '') + 'GROUP BY lang, branch, norm HAVING COUNT(DISTINCT en) > 1 LIMIT 200')
    return db.execute(q, (lang,) if lang else ()).fetchall()


def sample(db, lang, n=50, seed=1):
    """Random hand-written words with their English and Arabic meaning, for a spot review."""
    q = ("SELECT w.en, a.word, w.word FROM words w JOIN words a ON a.lang='ar' AND a.en=w.en AND a.branch=w.branch "
         "WHERE w.lang=? AND w.en!='' GROUP BY w.en, w.word")
    rows = db.execute(q, (lang,)).fetchall()
    random.Random(seed).shuffle(rows)
    return rows[:n]


def held_summary(root):
    """Counts of words/concepts the filters held (packs/held/*.csv): {(file, reason): n}."""
    import csv
    import glob
    out = collections.Counter()
    for path in sorted(glob.glob(os.path.join(root, 'packs', 'held', '*.csv'))):
        with open(path, encoding='utf-8', newline='') as f:
            for r in csv.DictReader(f):
                out[(os.path.basename(path), r.get('reason', '?'))] += 1
    return out


def run(cmd, root, db, a):
    if cmd == 'coverage':
        total = 0
        print(f"{'lang':8s} {'words':>7s} {'concepts':>8s} {'to cap':>9s}")
        for c, u, k, left in coverage(root, db, int(a[0]) if a else None):
            total += u
            print(f'{c:8s} {u:7d} {k:8d} {left:9d}')
        print(f'total unique words over all languages: {total}')
    elif cmd == 'stats':
        for c, u, k, _ in coverage(root, db):
            print(f'{c:8s} unique={u:6d} concepts={k:6d}')
    elif cmd == 'sample':
        for en, ar, w in sample(db, a[0], int(a[1]) if len(a) > 1 else 50, int(a[2]) if len(a) > 2 else 1):
            print(f'{en} | {ar} | {w}')
    elif cmd == 'audit':
        n, reasons, ex = audit(root, db, a[0], int(a[1]) if len(a) > 1 else 15)
        print(f'{a[0]}: checked {n} words, {sum(reasons.values())} problems')
        for r, c in reasons.most_common():
            print(f'  {c:5d}  {r}: ' + ', '.join(ex[r][:8]))
    elif cmd == 'real':
        import wordindex_real
        print('\n'.join(wordindex_real.status_lines(root, a or None)))
    elif cmd == 'rules':
        import levels
        e = levels._entry(a[0])
        cl = levels.cfg().get('ability_classes', {}).get(levels.lang_class(a[0]), {})
        print(f"{a[0]} {e.get('name', '?')} ({e.get('native_name', '')}) script={e.get('script')} class={levels.lang_class(a[0])} "
              f"cap={levels.lang_cap(a[0])['max_items']} native_reviewed={e.get('native_reviewed')}\nclass meaning: {cl.get('meaning', '')}")
        print('\n'.join('- ' + str(r) for r in e.get('rules', [])))
    elif cmd == 'held':
        c = held_summary(root)
        print('\n'.join(f'{n:5d}  {f}  {why}' for (f, why), n in c.most_common()))
        print(f'{sum(c.values())} held in total (nothing is deleted; the owner decides)')
    elif cmd == 'dupes':
        rows = dupes(db, a[0] if a else None)
        print('\n'.join(f'{lg} {br} {w} <- {ens}' for lg, br, w, ens in rows))
        print(f'{len(rows)} word(s) used for several concepts in one topic')
    else:
        print('unknown command: ' + cmd)
        return 2
    return 0
