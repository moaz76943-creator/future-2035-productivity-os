#!/usr/bin/env python3
"""Writes assets/taxonomy/phrases.json (the phrase groups and sections the app shows next to the
word groups) from tool/taxonomy/phrase_sections.json.

Ids get the prefix 'ph_' so they never clash with word sections ('tech', 'transport', 'travel' ...).
A pack key 'phrases.<section>.<id>' belongs to section 'ph_<section>' (see Taxonomy.sectionOfKey).

Usage: python3 tool/taxonomy/phrase_asset.py [--check]"""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'phrase_sections.json')
OUT = os.path.join(HERE, '..', '..', 'assets', 'taxonomy', 'phrases.json')


def build():
    src = json.load(open(SRC, encoding='utf-8'))
    groups = []
    for g in src['groups']:
        groups.append({
            'id': 'ph_' + g['id'], 'en': g['title'], 'emoji': g['emoji'],
            'sections': [{'id': 'ph_' + s['id'], 'en': s['title'], 'emoji': s['emoji']} for s in g['sections']],
        })
    return {'version': 1, 'groups': groups}


if __name__ == '__main__':
    text = json.dumps(build(), ensure_ascii=False, indent=1) + '\n'
    if '--check' in sys.argv:
        ok = os.path.exists(OUT) and open(OUT, encoding='utf-8').read() == text
        print('phrases.json up to date' if ok else 'phrases.json is stale: run tool/taxonomy/phrase_asset.py')
        sys.exit(0 if ok else 1)
    open(OUT, 'w', encoding='utf-8').write(text)
    print('wrote', os.path.normpath(OUT), sum(len(g['sections']) for g in build()['groups']), 'sections')
