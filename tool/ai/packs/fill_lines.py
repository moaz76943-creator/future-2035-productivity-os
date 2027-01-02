#!/usr/bin/env python3
"""Turns compact writer lines into the plan/fill files `freq_build.py fill` needs (fewest tokens for the writer).

Usage: python3 fill_lines.py <langs csv> <plan.tsv> <in.txt> <out_dir>
  in.txt line:  english|lang=word;lang=word;...     (Arabic + branch come from plan.tsv = `wordindex.py plan` output)
  A line whose english is not in plan.tsv is reported and skipped (the concept already exists or is held).
  New concept (not in any plan): use  english|arabic|branch|lang=word;...  with --new.
Writes <out_dir>/plan_new.tsv and <out_dir>/fill_new.tsv, then run:
  python3 freq_build.py fill . <name> <langs> <out_dir>/plan_new.tsv <out_dir>/fill_new.tsv --verify
"""
import os
import sys


def main(argv):
    new = '--new' in argv
    argv = [a for a in argv if a != '--new']
    langs, plan_path, src, out = argv[1].split(','), argv[2], argv[3], argv[4]
    plan = {}
    if not new:
        for line in open(plan_path, encoding='utf-8'):
            p = line.rstrip('\n').split('\t')
            plan[p[0]] = p
    pl = open(os.path.join(out, 'plan_new.tsv'), 'w', encoding='utf-8')
    fl = open(os.path.join(out, 'fill_new.tsv'), 'w', encoding='utf-8')
    miss = []
    for line in open(src, encoding='utf-8'):
        line = line.strip()
        if not line:
            continue
        if new:
            en, ar, branch, cells = line.split('|', 3)
            row = [en, ar, branch]
        else:
            en, cells = line.split('|', 1)
            if en not in plan:
                miss.append(en)
                continue
            row = plan[en]
        d = dict(c.split('=', 1) for c in cells.split(';') if '=' in c)
        bad = [k for k in d if k not in langs]
        if bad:
            sys.exit(f'{en}: unknown language {bad}')
        pl.write('\t'.join(row) + '\n')
        fl.write(en + '\t' + '\t'.join(d.get(k, '') for k in langs) + '\n')
    print('not in plan (skipped):', miss)


if __name__ == '__main__':
    main(sys.argv)
