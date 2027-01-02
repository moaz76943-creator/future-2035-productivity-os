#!/usr/bin/env python3
"""Where each language stands against its cap: content-packs real count + words added by the hand CSVs of this repo.

Usage: python3 cap_status.py [trim <lang> <excess>]
  (no argument)       list the languages still below their cap, lowest percentage first
  trim <lang> <n>     blank the last n cells of <lang> in the newest batch CSVs (never touches old packs): keeps a language at its cap
Real counts come from `wordindex.py real` (origin/content-packs, last df-packs build); batches merged after that build
are counted from packs/hand/*_gap_*.csv, *_new_*.csv, c_*.csv and eu_mix_*.csv.
"""
import collections
import csv
import glob
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
PATTERNS = ('*_gap_*.csv', '*_new_*.csv', 'c_*.csv', 'eu_mix_*.csv')


def batch_files():
    return [p for g in PATTERNS for p in glob.glob(os.path.join(ROOT, 'packs', 'hand', g))]


def real_counts():
    out = subprocess.run(['python3', os.path.join(HERE, 'wordindex.py'), 'real', ROOT], capture_output=True, text=True).stdout.split('\n')
    real, cap = {}, {}
    for line in out[1:]:
        p = line.split()
        if len(p) >= 5 and p[2].isdigit():
            real[p[0]], cap[p[0]] = int(p[2]), int(p[3])
    return real, cap


def added():
    c = collections.Counter()
    for p in batch_files():
        for x in csv.DictReader(open(p, encoding='utf-8')):
            for k, v in x.items():
                if k not in ('branch', 'en', 'ar') and v:
                    c[k] += 1
    return c


def trim(lang, excess):
    for p in sorted(batch_files(), key=os.path.getmtime, reverse=True):
        if excess <= 0:
            break
        rows = list(csv.reader(open(p, encoding='utf-8')))
        if lang not in rows[0]:
            continue
        i, n = rows[0].index(lang), 0
        for r in reversed(rows[1:]):
            if excess > 0 and r[i]:
                r[i] = ''
                excess -= 1
                n += 1
        csv.writer(open(p, 'w', encoding='utf-8', newline='')).writerows(rows)
        print(p, n)


def main(argv):
    if len(argv) > 3 and argv[1] == 'trim':
        return trim(argv[2], int(argv[3]))
    real, cap = real_counts()
    add = added()
    rows = sorted(((l, real[l] + add[l], cap[l]) for l in real if real[l]), key=lambda r: r[1] / r[2])
    print(' '.join(f'{l}:{t}/{c}(left {c - t})' for l, t, c in rows if t < c))


if __name__ == '__main__':
    main(sys.argv)
