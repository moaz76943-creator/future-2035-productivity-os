#!/usr/bin/env python3
"""Checks the batch ledger (packs/ledger/*.jsonl) written by packs_agent.py.

    python3 tool/ai/packs/ledger_check.py <content>/packs/ledger [--lang xx]

Prints, per drafter model: batches and words; then flags batches a person should look at:
same writer and reviewer, a word used for many concepts in one batch, a word repeated inside
the same section, Latin letters in a non-Latin script language, or a high share dropped by the critic.
"""
import collections
import glob
import json
import os
import re
import sys

LATIN = re.compile(r'[A-Za-z]')
NON_LATIN = {'ar', 'fa', 'ur', 'he', 'ru', 'uk', 'bg', 'be', 'mk', 'sr', 'kk', 'ky', 'mn', 'hy', 'ka', 'el', 'th', 'ja', 'ko', 'zh', 'zh_Hant',
             'hi', 'bn', 'mr', 'ne', 'gu', 'pa', 'ta', 'te', 'kn', 'ml', 'si'}


def main(argv):
    args = [a for a in argv if not a.startswith('--')]
    only = argv[argv.index('--lang') + 1] if '--lang' in argv else None
    folder = args[0] if args else 'packs/ledger'
    rows = []
    for f in sorted(glob.glob(os.path.join(folder, '*.jsonl'))):
        for line in open(f, encoding='utf-8'):
            try:
                rows.append(json.loads(line))
            except ValueError:
                print('unreadable line in', f)
    if only:
        rows = [r for r in rows if r['lang'] == only]
    by_model = collections.Counter()
    batches = collections.Counter()
    flags = []
    seen = collections.defaultdict(dict)  # (lang, section) -> word -> id
    for r in rows:
        by_model[r['drafter']] += len(r['words'])
        batches[r['drafter']] += 1
        label = f"{r['lang']} {r['section']} ({r['drafter']})"
        if r.get('critic') and r['critic'] == r['drafter']:
            flags.append(f'{label}: writer and reviewer are the same model')
        counts = collections.Counter(r['words'].values())
        for w, n in counts.items():
            if n > 2:
                flags.append(f'{label}: "{w}" used for {n} concepts')
        sec = seen[(r['lang'], r['section'])]
        for k, w in r['words'].items():
            if w in sec and sec[w] != k:
                flags.append(f'{label}: "{w}" already used in this section for {sec[w]}')
            sec[w] = k
        if r['lang'] in NON_LATIN:
            for k, w in r['words'].items():
                if LATIN.search(w) and r['lang'] not in ('ja', 'zh', 'zh_Hant', 'ko'):
                    flags.append(f'{label}: Latin letters in "{w}"')
        if r['asked'] and r['dropped'] / r['asked'] > 0.4:
            flags.append(f'{label}: critic dropped {r["dropped"]} of {r["asked"]}')
    print(f'{len(rows)} batches, {sum(by_model.values())} words')
    for m, n in by_model.most_common():
        print(f'  {m}: {batches[m]} batches, {n} words')
    print(f'{len(flags)} flags')
    for f in flags[:80]:
        print(' -', f)
    return 1 if flags else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
