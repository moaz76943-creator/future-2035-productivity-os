#!/usr/bin/env python3
"""Writes packs/hand/levels.json: ONE CEFR level per shared concept (key branch.concept_id(en)), applied to every language.
Rule: each branch has a base level (everyday topics low, specialised ones higher); inside a branch the list order is the
frequency order, so the first third keeps the base level, the middle third +1 step, the rest +2 (capped at C1)."""
import json, os, sys, collections
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'ai', 'packs'))
from hand import concept_id
W = os.path.dirname(os.path.abspath(__file__))
LV = ['A1', 'A2', 'B1', 'B2', 'C1']
BASE = {'A1': ['home.furniture', 'home.house_rooms', 'life.drinks', 'life.dairy_bakery', 'life.restaurant', 'life.body_health',
               'life.relationships', 'life.produce', 'life.clothing', 'study.adverbs', 'study.prepositions', 'study.calendar',
               'study.quantities', 'study.verbs_daily', 'world.directions', 'world.shapes_sizes', 'world.farm_pets', 'life.appearance'],
        'A2': ['study.business', 'study.documents', 'study.media_news', 'study.science_lab', 'study.computing', 'study.math',
               'world.environment', 'world.safety', 'world.workplace_tools', 'life.medical', 'world.airport', 'study.exams_study'],
        'B1': ['study.language_learning', 'study.verbs_mind', 'world.materials', 'life.personality', 'world.space']}
base = {b: l for l, bs in BASE.items() for b in bs}
rows = json.load(open(W + '/allrows.json', encoding='utf8'))
per = collections.defaultdict(list)
for b, en, _ in rows: per[b].append(f'{b}.{concept_id(en)}')
out = {}
for b, keys in per.items():
    i0 = LV.index(base.get(b, 'A1'))
    n = len(keys)
    for i, k in enumerate(keys): out[k] = LV[min(i0 + (3 * i) // n, len(LV) - 1)]
json.dump({'scale': 'CEFR', 'levels': out}, open(os.path.join(W, '..', '..', 'packs', 'hand', 'levels.json'), 'w'), ensure_ascii=False, separators=(',', ':'))
print(len(out), collections.Counter(out.values()))
