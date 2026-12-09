#!/usr/bin/env python3
"""Builds tool/taxonomy/phrase_sections.json from phrase_spec.py and checks the rules.
usage: python3 tool/taxonomy/phrase_build.py [PACKS_DIR]   (PACKS_DIR = content-packs checkout; adds the existing phrase concepts)
Rules (also tested in test_phrases.py): 8-12 groups, 3-6 sections per group, one section per phrase, a level A1-C2 per phrase,
no phrase caught by the owner screen (rules.screen) and no existing key or alias is renamed (this file only adds)."""
import json, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, '..', 'ai', 'packs'))
import rules
from phrase_spec import GROUPS

LEVELS = ('A1', 'A2', 'B1', 'B2', 'C1', 'C2')
# Existing shared concepts that are phrases or sentences -> section (matched on the English text, lower case).
EXISTING = {
    'hello_bye': {'hello', 'hi', 'bye', 'goodbye', 'good morning', 'good afternoon', 'good evening', 'good night', 'see you later', 'have a nice day', 'take care', 'welcome'},
    'intro': {'nice to meet you'},
    'smalltalk': {'how are you', 'I am fine'},
    'thanks': {'thank you', 'thanks', 'thank you very much', 'thank you for your time', 'thank you for your patience', 'Thank you for your cooperation',
               'thank you in advance', 'I appreciate it', 'I appreciate your help', 'I am grateful for your support', "I'm grateful", 'I would like to thank you',
               'Please accept my gratitude', 'I would be most grateful', 'I would be most appreciative'},
    'sorry': {'sorry', 'I am sorry', 'excuse me', 'pardon me', 'no problem', 'no worries', 'sorry for the inconvenience', 'I apologize for the delay',
              'Please accept my apologies', 'excuse me for the interruption'},
    'request': {'please', 'could you help me', 'could you please', 'could you repeat that', 'may I ask', 'if you don\'t mind', 'please go ahead', 'I would like to',
                'I kindly request', 'I would appreciate it if you could', 'May I suggest', 'Please allow me to', 'may I have a moment'},
    'reply': {'of course', 'that sounds good', 'I understand', 'well done', 'after you'},
    'formal': {'Best regards', 'Kind regards', 'Warm regards', 'Best wishes', 'Respectfully yours', 'I look forward to', 'I look forward to your response',
               'at your earliest convenience', 'I am at your service', 'I am at your disposal', 'Please find attached', 'Please find enclosed', 'Please advise',
               'Kindly let me know', 'let me know', 'please let me know', 'Should you need anything', 'It would be my pleasure', 'I would be most obliged',
               'I am obliged', 'I am honored', 'I would be honored to', 'I am happy to assist', 'I am delighted to assist', 'I would be delighted to assist',
               'I would be pleased to help', 'I am happy to help further', 'Please feel free to reach out', 'please don\'t hesitate to', 'I value your input',
               'I appreciate your consideration', 'I wish you success', 'I would like to propose', 'Please allow me to clarify', 'May I offer my assistance',
               'I would welcome the opportunity', 'I would be happy to accommodate', 'With appreciation'},
    'eat_table': {'table for two', 'window table', 'reserve a table'},
    'eat_order': {'water please', 'daily special', 'tasting menu', 'dessert menu', 'drinks menu', 'special dish', 'a la carte', 'main course', 'side dish'},
    'eat_diet': {'I am vegetarian', 'less salt', 'no sugar', 'not spicy', 'extra spicy', 'vegetarian dish'},
    'eat_bill': {'the bill please', 'enjoy your meal'},
    'shop_find': {'shopping list', 'new arrival', 'in stock', 'out of stock'},
    'shop_price': {'price tag', 'total price', 'second hand', 'cash on delivery', 'bulk buying'},
    'shop_try': {'try on', 'fitting room'},
    'shop_pay': {'shopping bag'},
    'dir_ask': {'where is', 'go straight', 'turn left', 'turn right', 'on the left', 'on the right', 'at the corner', 'behind you', 'follow the road',
                'walking distance', 'how far', 'opposite side'},
    'airport': {'boarding pass', 'hand luggage', 'lost luggage', 'window seat', 'seat number', 'flight number', 'round trip'},
    'hotel': {'check in', 'check out', 'room service', 'double room', 'extra bed', 'breakfast included'},
    'call': {'answer the phone', 'hang up', 'call back', 'leave a message', 'wrong number', 'speaker phone', 'missed call', 'busy line'},
    'message': {'text message', 'voice message', 'group chat'},
    'tech': {'low battery', 'no network'},
    'class': {'repeat please', 'speak slowly'},
    'emergency': {'emergency number', 'fire alarm', 'stay calm', 'emergency exit'},
}


def key_of(en):
    return re.sub(r'[^a-z0-9]+', '_', en.lower()).strip('_')


def build(packs=None):
    concepts = {}
    if packs:
        con = json.load(open(os.path.join(packs, 'concepts.json'), encoding='utf-8'))
        for b, ws in con.items():
            for cid, c in ws.items():
                concepts.setdefault(c['en'].lower(), []).append(f'{b}.{cid}')
    out, seen, dropped = {'version': 1, 'levels': list(LEVELS), 'groups': []}, {}, []
    for gid, gtitle, gemoji, sections in GROUPS:
        g = {'id': gid, 'title': gtitle, 'emoji': gemoji, 'sections': []}
        for sid, stitle, semoji, rows in sections:
            s = {'id': sid, 'title': stitle, 'emoji': semoji, 'phrases': []}
            def add(en, level, existing=None):
                k = en.lower()
                if k in seen:
                    dropped.append((en, f'duplicate of {seen[k]}'))
                    return
                if rules.screen(en):
                    dropped.append((en, f'screen: {rules.screen(en)}'))
                    return
                seen[k] = f'{gid}.{sid}'
                p = {'en': en, 'level': level}
                if existing:
                    p['keys'] = existing
                s['phrases'].append(p)
            for line in rows.strip().split('\n'):
                level, en = line.split('|', 1)
                assert level in LEVELS, line
                add(en.strip(), level, concepts.get(en.strip().lower()))
            for en in sorted(EXISTING.get(sid, ()), key=str.lower):
                keys = concepts.get(en.lower())
                if packs and not keys:
                    continue
                n = len(en.split())
                add(en, 'A1' if n <= 2 else 'A2' if n <= 4 else 'B1' if n <= 6 else 'B2', keys)
            s['phrases'].sort(key=lambda p: (LEVELS.index(p['level']), len(p['en'].split()), p['en'].lower()))
            g['sections'].append(s)
        out['groups'].append(g)
    return out, dropped


def check(tree):
    errs = []
    if not 8 <= len(tree['groups']) <= 12:
        errs.append(f"{len(tree['groups'])} groups (need 8-12)")
    seen = set()
    for g in tree['groups']:
        if not 3 <= len(g['sections']) <= 6:
            errs.append(f"group {g['id']}: {len(g['sections'])} sections (need 3-6)")
        for s in g['sections']:
            n = len(s['phrases'])
            if n < 8:
                errs.append(f"{g['id']}.{s['id']}: only {n} phrases")
            for p in s['phrases']:
                if p['en'].lower() in seen:
                    errs.append(f"duplicate phrase {p['en']}")
                seen.add(p['en'].lower())
                if p['level'] not in LEVELS:
                    errs.append(f"bad level {p['en']}")
    return errs


if __name__ == '__main__':
    packs = next((a for a in sys.argv[1:] if not a.startswith('--')), None)
    tree, dropped = build(packs)
    errs = check(tree)
    with open(os.path.join(HERE, 'phrase_sections.json'), 'w', encoding='utf-8') as f:
        json.dump(tree, f, ensure_ascii=False, indent=1)
        f.write('\n')
    total = sum(len(s['phrases']) for g in tree['groups'] for s in g['sections'])
    linked = sum(1 for g in tree['groups'] for s in g['sections'] for p in s['phrases'] if p.get('keys'))
    print(f"groups {len(tree['groups'])}, sections {sum(len(g['sections']) for g in tree['groups'])}, phrases {total}, linked to existing concepts {linked}")
    print(f'{len(dropped)} duplicate or screened rows skipped (listed with --verbose)')
    for en, why in (dropped if '--verbose' in sys.argv else []):
        print('dropped:', en, why)
    for e in errs:
        print('PROBLEM:', e)
    sys.exit(1 if errs else 0)
