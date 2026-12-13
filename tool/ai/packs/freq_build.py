"""Validates hand-written word rows (TSV: en<TAB>ar<TAB>lang1<TAB>lang2...) and writes packs/hand/<name>.csv.

TSV rows may end with one extra cell: the concept's own branch (from `wordindex.py plan`).
Usage: python3 freq_build.py <repo_root> <branch> <name> <lang,lang,...> <rows.tsv>...
   or: python3 freq_build.py fill <repo_root> <name> <lang,lang,...> <plan.tsv> <fill.tsv>...   (fill.tsv = english<TAB>word per language: far fewer tokens)
Rules (CLAUDE.md / PROVENANCE.md): one short word or term, in the language's own script, no digits,
no duplicates in the topic, nothing blocked by rules.py. A word the writer was unsure of is simply absent
(empty cell): it is never guessed and never replaced by another language. Prints a report.
"""
import collections
import csv
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import freq_candidates  # noqa: E402
import hand  # noqa: E402
import quality  # noqa: E402
import verify  # noqa: E402
import rules  # noqa: E402
import wordindex  # noqa: E402
import wordindex_reports as rep  # noqa: E402



MAX_WORDS = 3          # --phrases raises it: natural multi-word translations of phrase concepts (owner 2026-12-11)
ALLOW_SPACES = False
FRESH = False          # --fresh: a word the language already has anywhere is not added again (no duplicate rows)

REPO = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))


def word_ok(word, lang, root=REPO, *, phrase=False):
    """None when fine, else the reason. Uses the project's own checks and the script from languages.json."""
    w = word.strip()
    if not w:
        return 'empty'
    if len(w.split()) > (14 if phrase else MAX_WORDS):
        return 'not a short term'
    script = (rep.languages(root).get(lang) or {}).get('script')
    errs, _ = quality.word_problems(w, lang, script, phrase=phrase)
    if errs:
        return errs[0]
    if lang == 'ar' and rules.BANNED_AR.search(w):
        return 'blocked (Arabic rules)'
    if rules.BANNED.search(w) or rules.screen(w):
        return 'blocked by content rules'
    return None


def topic_clash(db, lang, branch, word, en, taken):
    """True when this word already stands for another concept in the same topic (index or earlier row of this batch)."""
    key = (lang, branch, wordindex.norm(word))
    if taken.get(key, en) != en:
        return True
    taken[key] = en
    if db is None:
        return False
    return bool(db.execute("SELECT 1 FROM words WHERE lang=? AND branch=? AND norm=? AND en!='' AND en!=? LIMIT 1",
                           (lang, branch, key[2], en)).fetchone())


def hold(held, kind, lang, branch, en, word, reason):
    if held is not None and word:
        held.append({'kind': kind, 'lang': lang, 'branch': branch, 'en': en, 'word': word, 'reason': reason})


def build(rows_files, langs, branch, root=REPO, held=None, verify_words=False, translate=None):
    """Returns (csv_rows, added Counter, rejected Counter of (lang, reason))."""
    db = wordindex.connect(root) if os.path.isdir(os.path.join(root, 'packs')) else None
    seen, out, taken = set(), [], {}
    added, rej = collections.Counter(), collections.Counter()
    cols = ['ar'] + langs
    for path in rows_files:
        with open(path, encoding='utf-8') as f:
            for line in f:
                parts = line.rstrip('\n').split('\t')
                if len(parts) < 2 + len(langs):
                    rej[('-', 'malformed row')] += 1
                    continue
                en, cells = parts[0].strip().lower(), dict(zip(cols, [p.strip() for p in parts[1:]]))
                if hand.concept_id(en) in seen:
                    rej[('-', 'duplicate in topic')] += 1
                    continue
                topic = parts[2 + len(langs)].strip() if len(parts) > 2 + len(langs) else ''
                topic = topic or branch
                phrase = topic.startswith('phrases.')
                if freq_candidates.TOPIC.match(en) or rules.concept_problem(hand.concept_id(en), {'en': en}, phrase=phrase):
                    rej[('-', 'English concept blocked')] += 1
                    hold(held, 'concept', '-', topic, en, en,
                         'screen: ' + (rules.screen(en) or 'content rules'))
                    continue
                why = word_ok(cells['ar'], 'ar', root, phrase=phrase)
                if why:
                    rej[('ar', why)] += 1
                    hold(held, 'word', 'ar', topic, en, cells['ar'], why)
                    continue            # the Arabic pivot is required for a shared concept
                row = {'branch': topic, 'en': en, 'ar': cells['ar']}
                if FRESH and db is not None and db.execute('SELECT 1 FROM words WHERE lang=? AND norm=? LIMIT 1', ('ar', wordindex.norm(cells['ar']))).fetchone():
                    row['ar'] = ''      # --fresh: the Arabic word already exists (it only served as the pivot), no duplicate row
                for lg in langs:
                    if cells[lg] and db is not None and db.execute('select 1 from words where lang=? and en=? limit 1', (lg, en)).fetchone():
                        cells[lg] = ''      # this language already has the concept: add only, never replace
                        rej[(lg, 'concept already in the language')] += 1
                    why = word_ok(cells[lg], lg, root, phrase=phrase) if cells[lg] else 'empty'
                    if not why and ' ' in cells[lg] and not (phrase or ALLOW_SPACES):
                        why = 'not a single word'      # owner rule: one word per cell
                    if not why and FRESH and db is not None and db.execute(
                            'SELECT 1 FROM words WHERE lang=? AND norm=? LIMIT 1', (lg, wordindex.norm(cells[lg]))).fetchone():
                        why = 'word already in the language'
                    if not why and topic_clash(db, lg, row['branch'], cells[lg], en, taken):
                        why = 'same word as another concept in the topic'
                    if why:
                        row[lg] = ''
                        rej[(lg, why)] += 1
                        hold(held, 'word', lg, row['branch'], en, cells[lg], why)
                    else:
                        row[lg] = cells[lg]
                        added[lg] += 1
                seen.add(hand.concept_id(en))
                added['ar'] += bool(row['ar'])
                out.append(row)
    if verify_words:   # independent checks: unsure words are held for review, never guessed
        kw = {'translate': translate} if translate else {}
        for r, lg, w, why in verify.verify_rows(out, langs, root, **kw):
            r[lg] = ''
            added[lg] -= 1
            rej[(lg, why)] += 1
            hold(held, 'word', lg, r['branch'], r['en'], w, why)
    return out, added, rej


def join_fill(plan_path, fill_files, langs, out_path):
    """`fill` mode: the writer gives only `english<TAB>word1<TAB>word2` per line; the Arabic meaning and the topic come
    from the plan file (wordindex.py plan: english, arabic, branch). Writes the usual rows TSV; returns unknown english count."""
    plan = {}
    with open(plan_path, encoding='utf-8') as f:
        for line in f:
            p = line.rstrip('\n').split('\t')
            if len(p) >= 3:
                plan[p[0].strip().lower()] = p
    unknown = 0
    with open(out_path, 'w', encoding='utf-8') as out:
        for path in fill_files:
            with open(path, encoding='utf-8') as f:
                for line in f:
                    p = line.rstrip('\n').split('\t')
                    if len(p) < 1 + len(langs) or p[0].strip().lower() not in plan:
                        unknown += 1
                        continue
                    en = p[0].strip().lower()
                    out.write('\t'.join([en, plan[en][1]] + [c.strip() for c in p[1:1 + len(langs)]] + [plan[en][2]]) + '\n')
    return unknown


def main(argv):
    verify_on = '--verify' in argv     # independent checks (spelling, frequency, translator back-check); see verify.py
    global MAX_WORDS, ALLOW_SPACES, FRESH
    if '--phrases' in argv:
        MAX_WORDS, ALLOW_SPACES = 9, True
    FRESH = '--fresh' in argv
    argv = [a for a in argv if a not in ('--verify', '--phrases', '--fresh')]
    if argv[1] == 'fill':   # fill <root> <name> <langs> <plan.tsv> <fill.tsv>...
        import tempfile
        tmp = os.path.join(tempfile.mkdtemp(), 'rows.tsv')
        bad = join_fill(argv[5], argv[6:], argv[4].split(','), tmp)
        if bad:
            print(f'{bad} fill line(s) skipped: unknown english or too few columns')
        argv = [argv[0], argv[2], 'x', argv[3], argv[4], tmp]
    root, branch, name, langs, files = argv[1], argv[2], argv[3], argv[4].split(','), argv[5:]
    held = []
    out, added, rej = build(files, langs, branch, root, held, verify_words=verify_on)
    path = os.path.join(root, 'packs', 'hand', f'{name}.csv')
    held_path = os.path.join(root, 'packs', 'held', f'{name}.csv')
    os.makedirs(os.path.dirname(held_path), exist_ok=True)
    with open(held_path, 'w', encoding='utf-8', newline='') as f:   # rejects are HELD for the owner, never silently dropped
        w = csv.DictWriter(f, ['kind', 'lang', 'branch', 'en', 'word', 'reason'])
        w.writeheader()
        w.writerows(held)
    with open(path, 'w', encoding='utf-8', newline='') as f:
        w = csv.DictWriter(f, ['branch', 'en', 'ar'] + langs)
        w.writeheader()
        w.writerows(out)
    print(f'{path}: {len(out)} concepts; added per language: {dict(added)}; held for review: {len(held)} -> {held_path}')
    for (lg, why), n in rej.most_common():
        print(f'  rejected {n:4d}  {lg:3s} {why}')


if __name__ == '__main__':
    main(sys.argv)
