#!/usr/bin/env python3
"""One-time conversion of old list-style word packs to the map format, in place.

Usage: python3 tool/convert_word_packs.py <content-packs checkout>/packs

Old packs (`items` is a list of {main, sub, ar, target, lvl, id}) have no topic names and
only Arabic meanings. Each list pack goes through the packs agent's own `norm_pack`, so a
word takes the concept key of ar.json (the app then explains it in every app language)
and every word keeps its Arabic meaning in `ar` (the app's fallback). English is left as
it is (older app versions take the topic list from it); the agent translates the topic
names of the other languages on its next runs. Map packs stay untouched.
Never written: Hebrew (he, iw) and Syriac (syr). Pronunciation is dropped (never shown).
"""
import json
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'ai', 'packs'))
import levels  # noqa: E402

# English stays a list for now: app versions before the map-format topic order build
# their topic list from it.
SKIP = {'he', 'iw', 'syr', 'en'}


def main(packs):
    with open(os.path.join(packs, 'ar.json'), encoding='utf-8') as f:
        concepts = json.load(f).get('items') or {}
    by_ar = levels.concept_index(concepts)
    by_keys = set(concepts)
    converted = matched = words = 0
    for name in sorted(os.listdir(packs)):
        code = name[:-5]
        if not name.endswith('.json') or name == 'concepts.json' or code.split('-')[0] in SKIP:
            continue
        path = os.path.join(packs, name)
        with open(path, encoding='utf-8') as f:
            pack = json.load(f)
        if not isinstance(pack, dict) or not isinstance(pack.get('items'), list):
            continue
        pack = levels.norm_pack(pack, code, by_ar)
        converted += 1
        words += len(pack['items'])
        matched += sum(1 for k in pack['items'] if k in by_keys)
        tmp = path + '.tmp'
        with open(tmp, 'w', encoding='utf-8') as f:
            json.dump(pack, f, ensure_ascii=False, indent=1, sort_keys=True)
            f.write('\n')
        os.replace(tmp, path)
    print(f'converted {converted} packs, {words} words, {matched} on shared concept keys')


if __name__ == '__main__':
    main(sys.argv[1])
