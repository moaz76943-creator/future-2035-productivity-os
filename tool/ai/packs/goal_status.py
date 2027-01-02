#!/usr/bin/env python3
"""Progress of the owner's growth goal (packs/language_goals.json): concepts with a word / target / gap per language.

Usage: python3 goal_status.py [--all]   (--all also lists the strong languages for comparison)
Needs the index: python3 wordindex.py build .
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE)
import wordindex as wi  # noqa: E402


def main(argv):
    goals = json.load(open(os.path.join(ROOT, 'packs', 'language_goals.json'), encoding='utf-8'))
    total = goals['total_concepts']
    t = goals['targets']
    langs = goals['advanced_finish'] + goals['priority_order']
    if '--all' in argv:
        rules = json.load(open(os.path.join(ROOT, 'packs', 'language_rules.json'), encoding='utf-8'))['languages']
        langs += [c for c in rules if c not in langs and c not in ('en', 'ar') and rules[c].get('ability') in ('A', 'B')]
    db = wi.connect(ROOT)
    print(f'{"lang":6}{"have":>7}{"missing":>9}{"gap to 7000":>13}{"gap to 7300":>13}  stage')
    for lang in langs:
        miss = len(wi.plan(db, lang, 99999, wi.held_concepts(ROOT, lang)))
        have = total - miss
        stage = 'final' if have >= t['final_concepts'] else 'target' if have >= t['target_concepts'] else 'milestone' if have >= t['milestone_concepts'] else 'below'
        print(f'{lang:6}{have:7}{miss:9}{max(0, t["target_concepts"] - have):13}{max(0, t["final_concepts"] - have):13}  {stage}')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
