"""Validates hand-written word rows (TSV: en<TAB>ar<TAB>lang1<TAB>lang2...) and writes packs/hand/<name>.csv.

Usage: python3 freq_build.py <repo_root> <branch> <name> <lang,lang,...> <rows.tsv>...
Rules (CLAUDE.md / PROVENANCE.md): one short word or term, in the language's own script, no digits,
no duplicates in the topic, nothing blocked by rules.py. A word the writer was unsure of is simply absent
(empty cell): it is never guessed and never replaced by another language. Prints a report.
"""
import collections
import csv
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import freq_candidates  # noqa: E402
import hand  # noqa: E402
import rules  # noqa: E402

SCRIPTS = {'ar': 'Arab', 'fa': 'Arab', 'ur': 'Arab', 'ru': 'Cyrl', 'uk': 'Cyrl', 'bg': 'Cyrl', 'sr': 'Cyrl',
           'el': 'Grek', 'he': 'Hebr', 'hi': 'Deva', 'bn': 'Beng', 'th': 'Thai', 'ko': 'Hang',
           'ja': 'Jpan', 'zh': 'Hans', 'zh_Hant': 'Hant'}
RANGES = {'Arab': r'؀-ۿݐ-ݿࢠ-ࣿ', 'Cyrl': r'Ѐ-ӿ', 'Grek': r'Ͱ-Ͽἀ-῿',
          'Hebr': r'֐-׿', 'Deva': r'ऀ-ॿ', 'Beng': r'ঀ-৿', 'Thai': r'฀-๿',
          'Hang': r'가-힯', 'Jpan': r'぀-ヿ一-鿿', 'Hans': r'一-鿿', 'Hant': r'一-鿿'}
LATIN = r'A-Za-zÀ-ɏḀ-ỿ'


def word_ok(word, lang):
    """Returns None when fine, else the reason it is rejected."""
    w = word.strip()
    if not w or len(w) > 40 or '\n' in w:
        return 'empty or too long'
    if re.search(r'\d', w):
        return 'contains digits'
    if len(w.split()) > 3:
        return 'not a short term'
    ranges = RANGES.get(SCRIPTS.get(lang, 'Latn'), LATIN)
    if not re.fullmatch(rf"[{ranges}̀-ͯـ '\-’·.]+", w):
        return 'wrong script'
    if lang == 'ar' and rules.BANNED_AR.search(w):
        return 'blocked (Arabic rules)'
    if rules.BANNED.search(w) or rules.screen(w):
        return 'blocked by content rules'
    return None


def build(rows_files, langs, branch):
    """Returns (csv_rows, added Counter, rejected Counter of (lang, reason))."""
    seen, out = set(), []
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
                if word_ok(cells['ar'], 'ar'):
                    rej[('ar', word_ok(cells['ar'], 'ar'))] += 1
                    continue            # the Arabic pivot is required for a shared concept
                row = {'branch': branch, 'en': en, 'ar': cells['ar']}
                for lg in langs:
                    why = word_ok(cells[lg], lg) if cells[lg] else 'empty'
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
    out, added, rej = build(files, langs, branch)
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
