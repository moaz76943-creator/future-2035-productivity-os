"""Validates hand-written word rows (TSV: en<TAB>ar<TAB>lang1<TAB>lang2...) and writes packs/hand/<name>.csv.

TSV rows may end with one extra cell: the concept's own branch (from `wordindex.py plan`).
Usage: python3 freq_build.py <repo_root> <branch> <name> <lang,lang,...> <rows.tsv>...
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
import rules  # noqa: E402
import wordindex  # noqa: E402
import wordindex_reports as rep  # noqa: E402



def word_ok(word, lang, root='.'):
    """None when fine, else the reason. Uses the project's own checks and the script from languages.json."""
    w = word.strip()
    if not w:
        return 'empty'
    if len(w.split()) > 3:
        return 'not a short term'
    script = (rep.languages(root).get(lang) or {}).get('script')
    errs, _ = quality.word_problems(w, lang, script)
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


def build(rows_files, langs, branch, root='.'):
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
                if freq_candidates.TOPIC.match(en) or rules.concept_problem(hand.concept_id(en), {'en': en}):
                    rej[('-', 'English concept blocked')] += 1
                    continue
                if word_ok(cells['ar'], 'ar', root):
                    rej[('ar', word_ok(cells['ar'], 'ar', root))] += 1
                    continue            # the Arabic pivot is required for a shared concept
                row = {'branch': parts[2 + len(langs)].strip() if len(parts) > 2 + len(langs) and parts[2 + len(langs)].strip() else branch, 'en': en, 'ar': cells['ar']}
                for lg in langs:
                    why = word_ok(cells[lg], lg, root) if cells[lg] else 'empty'
                    if not why and topic_clash(db, lg, row['branch'], cells[lg], en, taken):
                        why = 'same word as another concept in the topic'
                    if why:
                        row[lg] = ''
                        rej[(lg, why)] += 1
                    else:
                        row[lg] = cells[lg]
                        added[lg] += 1
                seen.add(hand.concept_id(en))
                added['ar'] += 1
                out.append(row)
    return out, added, rej


def main(argv):
    root, branch, name, langs, files = argv[1], argv[2], argv[3], argv[4].split(','), argv[5:]
    out, added, rej = build(files, langs, branch, root)
    path = os.path.join(root, 'packs', 'hand', f'{name}.csv')
    with open(path, 'w', encoding='utf-8', newline='') as f:
        w = csv.DictWriter(f, ['branch', 'en', 'ar'] + langs)
        w.writeheader()
        w.writerows(out)
    print(f'{path}: {len(out)} concepts; added per language: {dict(added)}')
    for (lg, why), n in rej.most_common():
        print(f'  rejected {n:4d}  {lg:3s} {why}')


if __name__ == '__main__':
    main(sys.argv)
