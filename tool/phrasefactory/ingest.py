#!/usr/bin/env python3
"""Collect every hand-written phrase cell (packs/hand/phrases_NN.csv + tool/taxonomy/phrase_sections.json) into
per-language factory records. Zero model tokens. usage: ingest.py OUT_DIR

Each record: category from the section, CEFR from the seed (A1-B1 only; B2+ are counted and left out), status
REVIEW_REQUIRED (naturalness needs a native reviewer), provenance own_generation (license NOT yet verified, so a
release stays blocked), derivation 'translation_of_seed' (honest: these are not independent discoveries)."""
import csv
import glob
import json
import os
import sys

import schema
from corrections import FIXES
from store import Store

R = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
CAT = {}
for cat, secs in {
    'greetings': 'hello_bye intro smalltalk wishes', 'basic': 'thanks sorry reply',
    'questions': 'request', 'social': 'formal call message tech friends invite',
    'shopping': 'shop_find shop_price shop_try shop_pay', 'food': 'eat_table eat_order eat_diet eat_bill',
    'travel': 'dir_ask transport airport hotel sights', 'work_edu': 'office meeting class language_help',
    'health': 'pain pharmacy emergency', 'feelings': 'feel opinion',
    'daily': 'time_plans weather routine_talk', 'home_family': 'home_talk',
}.items():
    for s in secs.split():
        CAT[s] = cat
LOCALE = {}


def main(out):
    from registry import LANGS
    for l in LANGS:
        LOCALE[l[0]] = l[2]
    LOCALE.update({'nb': 'nb-NO', 'zh_Hant': 'zh-TW'})
    tree = json.load(open(R + '/tool/taxonomy/phrase_sections.json', encoding='utf-8'))
    lvl = {p['en']: (s['id'], p['level']) for g in tree['groups'] for s in g['sections'] for p in s['phrases']}
    recs, skipped = {}, {'beyond_B1': 0, 'unknown_seed': 0}
    for f in sorted(glob.glob(R + '/packs/hand/phrases_[0-9][0-9].csv')):
        for row in csv.DictReader(open(f, encoding='utf-8')):
            en = row['en']
            if en not in lvl:
                skipped['unknown_seed'] += 1
                continue
            sec, level = lvl[en]
            if level not in schema.CEFR:
                skipped['beyond_B1'] += 1
                continue
            for code, text in row.items():
                if code in ('branch', 'en') or not (text or '').strip():
                    continue
                text = FIXES.get((code, en), text)
                r = schema.new_record(code, LOCALE.get(code, code), text, CAT[sec], level, 'own_generation',
                                      {'kind': 'original', 'rank': None})
                r['seed_en'], r['section'], r['derivation'] = en, sec, 'translation_of_seed'
                r['status'] = 'REVIEW_REQUIRED'
                recs.setdefault(code, {})[r['id']] = r      # same text twice in a language = one record
    os.makedirs(out, exist_ok=True)
    st = Store(os.path.join(out, 'factory.sqlite'))
    summary = {}
    for code, d in sorted(recs.items()):
        bad = 0
        os.makedirs(os.path.join(out, code), exist_ok=True)
        with open(os.path.join(out, code, 'records.jsonl'), 'w', encoding='utf-8') as fh:
            for r in sorted(d.values(), key=lambda x: x['id']):
                probs = schema.check_record(r)
                if probs:
                    r['status'], r['problems'] = 'REJECTED', probs
                    bad += 1
                st.put(r)
                fh.write(json.dumps(r, ensure_ascii=False) + '\n')
        summary[code] = {'records': len(d), 'rejected_by_rules': bad}
    json.dump({'languages': summary, 'skipped': skipped}, open(os.path.join(out, 'ingest-summary.json'), 'w'), indent=1)
    print(len(summary), 'languages,', sum(v['records'] for v in summary.values()), 'records', skipped)


if __name__ == '__main__':
    main(sys.argv[1])
