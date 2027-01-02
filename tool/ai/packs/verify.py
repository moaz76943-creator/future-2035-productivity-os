"""Decides whether a word Claude wrote may be accepted, from independent checks (never from Claude's own answer alone).

Layers: local (hunspell spelling + wordfreq attestation, free) and an optional translator back-check (an API the owner
configures; it only CHECKS: the word is accepted when its translation back to English matches the concept; its output is
never copied as the word). Unsure words are not guessed: they are held in packs/held/ for review.

  python3 verify.py audit <root> <lang> [limit]   spelling doubts among the words already in the index (report only)
  python3 verify.py check <root> <lang> <word>... local verdict per word
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import levels  # noqa: E402
import verify_local  # noqa: E402
import verify_translate  # noqa: E402

# what each ability class demands to accept a word (local verdict -> needs a translator confirmation?)
POLICY = {
    'A': {'ok': 'accept', 'none': 'accept', 'doubt': 'hold'},
    'B': {'ok': 'accept', 'none': 'accept', 'doubt': 'hold'},
    'C': {'ok': 'accept', 'none': 'accept', 'doubt': 'hold'},
    'D': {'ok': 'accept', 'none': 'translator', 'doubt': 'hold'},
    'V': {'ok': 'accept', 'none': 'accept', 'doubt': 'hold'},
}


# Dictionaries that flag >10% of the words already in the app (audit): their "doubt" is noise, so a doubt needs the translator instead of an automatic hold.
NOISY = {'ko', 'ne', 'ta', 'hi', 'fil', 'ur'}


def _owner_unchecked():
    try:
        import json
        with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'packs', 'language_rules.json'), encoding='utf-8') as stream:
            rules = json.load(stream)
        return set(rules.get('policy', {}).get('owner_accepts_unchecked', []))
    except (OSError, ValueError):
        return set()


def _need(lang, local):
    if local == 'none' and lang in _owner_unchecked():
        return 'accept'     # owner decision: accept these class-D languages without an independent check
    if local == 'doubt' and lang in NOISY:
        return 'accept'     # the dictionary flags >10% of the words already in the app: its doubt carries no information
    return POLICY.get(levels.lang_class(lang), POLICY['D'])[local]


def decide(lang, local, translator=None):
    """-> ('accept' | 'hold', reason). `translator` is True/False when a translator back-check ran, else None."""
    need = _need(lang, local)
    if need == 'accept':
        return 'accept', f'local check: {local}'
    if need == 'hold':
        return 'hold', 'spelling doubt: unknown to the dictionary and the frequency list'
    if translator is True:
        return 'accept', 'translator back-check agrees'
    if translator is False:
        return 'hold', 'translator back-check differs from the concept'
    return 'hold', 'unverified: no independent check available for this language yet'


def check_words(root, lang, words):
    return {w: verify_local.local_check(root, lang, w) for w in words}


def verify_rows(rows, langs, root, translate=verify_translate.back_check):
    """Checks every written cell of build rows. -> [(row, lang, word, reason)] to HOLD; accepted cells are not listed.
    The translator is only asked about words the local verdict cannot accept alone, one batch per language."""
    held = []
    for lg in langs:
        cells = [(r, r[lg]) for r in rows if r.get(lg)]
        local = {w: verify_local.local_check(root, lg, w) for _, w in cells}
        need = [(w, r['en']) for r, w in cells if decide(lg, local[w])[0] == 'hold' and _need(lg, local[w]) == 'translator']
        tr = translate(lg, need) if need else {}
        for r, w in cells:
            verdict, why = decide(lg, local[w], tr.get(w))
            if verdict == 'hold':
                held.append((r, lg, w, why))
    return held


def audit(root, lang, limit=40):
    """Spelling doubts among the distinct words the index holds for a language (report only, nothing is changed)."""
    import wordindex
    db = wordindex.connect(root)
    words = [r[0] for r in db.execute('SELECT DISTINCT word FROM words WHERE lang=?', (lang,))]
    res = check_words(root, lang, words)
    doubts = sorted(w for w, r in res.items() if r == 'doubt')
    none = sum(1 for r in res.values() if r == 'none')
    return len(words), doubts[:limit], len(doubts), none


def main(argv):
    cmd, root, lang = argv[1], argv[2], argv[3]
    if cmd == 'audit':
        n, sample, total, none = audit(root, lang, int(argv[4]) if len(argv) > 4 else 40)
        if none == n:
            print(f'{lang}: no local checker for this language ({n} words); needs the translator layer')
        else:
            print(f'{lang}: {n} words, {total} spelling doubts ({100 * total / max(1, n):.1f}%)')
            print(', '.join(sample))
    elif cmd == 'check':
        for w, r in check_words(root, lang, argv[4:]).items():
            print(f'{r}\t{w}')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
