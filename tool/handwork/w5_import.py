#!/usr/bin/env python3
"""Turn w5_import_src.SRC into spec rows and append them to tool/taxonomy/phrase_spec.py (python3 w5_import.py [--write]).
Normalises like the existing seeds (expanded contractions, lower case except I, no end punctuation, no digits, <=48),
drops fragments and anything on the owner's never list, removes duplicates of existing seeds (exact or >=0.9 similar).
CEFR is a HEURISTIC from length (<=3 words A1, <=5 A2, <=7 B1, else B2): not validated against any corpus."""
import difflib
import json
import os
import re
import sys

from w5_import_src import SRC

R = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
sys.path.insert(0, R + '/tool/phrasefactory')
from schema import norm

CONTR = [("let's", 'let us'), ("i'm", 'I am'), ("i'll", 'I will'), ("i'd", 'I would'), ("i've", 'I have'), ("it's", 'it is'),
         ("that's", 'that is'), ("what's", 'what is'), ("how's", 'how is'), ("there's", 'there is'), ("you're", 'you are'),
         ("we're", 'we are'), ("we've", 'we have'), ("don't", 'do not'), ("didn't", 'did not'), ("doesn't", 'does not'),
         ("isn't", 'is not'), ("couldn't", 'could not'), ("can't", 'can not'), ("wasn't", 'was not'), ("you've", 'you have'),
         ("who's", 'who is'), ("he's", 'he is'), ("won't", 'will not')]
NEVER = re.compile(r'bank|tax|interest|insur|loan|invest|credit|deposit|salary|halal|eid|bless|peace be|condolence|break a leg|'
                   r'married|single|beard|charged|alcohol|wine|beer|god |pray', re.I)
SEC = {1: 'hello_bye', 2: 'intro', 3: 'thanks', 4: 'smalltalk', 5: 'time_plans', 6: 'weather', 7: 'eat_order', 8: 'shop_find',
       9: 'airport', 10: 'hotel', 11: 'dir_ask', 12: 'sights', 13: 'emergency', 14: 'pain', 16: 'office', 17: 'office',
       18: 'meeting', 19: 'call', 20: 'message', 21: 'class', 22: 'friends', 23: 'feel', 24: 'opinion', 25: 'request',
       26: 'home_talk', 27: 'shop_find', 28: 'shop_try', 29: 'tech', 30: 'routine_talk', 31: 'routine_talk',
       32: 'transport', 33: 'hotel', 35: 'wishes', 36: 'request', 37: 'shop_price', 38: 'reply', 39: 'wishes', 40: 'reply'}
KEY = [  # (regex, section) first match inside the topic's default
    (r'sorry|apolog|mistake|mean to|forgive', 'sorry'), (r'^(thank|my pleasure|do not mention|that is very kind|i really appreciate)', 'thanks'),
    (r'table|reservation|wait|window', 'eat_table'), (r'bill|receipt|split', 'eat_bill'), (r'vegetarian|spicy|allerg', 'eat_diet'),
    (r'price|cost|discount|sale|pay|cash|warranty|return|exchange|refund|deal|offer|terms|contract', 'shop_price'),
    (r'tight|fit|try|color|size|shirt|jacket|shoes|coat|fabric', 'shop_try'),
    (r'bus|train|metro|station|stops|ticket|taxi|car|drive|park here|parking|highway|gas|gps|mirrors|headlights|tire', 'transport'),
    (r'pharmacy|prescription|medicine|side effect|appointment|symptom|allergic to any', 'pharmacy'),
    (r'opinion|think|point of view|if you ask|agree|disagree|point|fair|contrary|sure about', 'opinion'),
    (r'wake|ready for work|bed|nap|alarm|sleep|every morning|jog|gym|work out|hobby|hiking|picnic', 'routine_talk'),
    (r'dinner|recipe|stove|simmer|chop|fridge|set the table|clean|laundry|trash|dishes|iron|sweep|plants|closet|towel', 'home_talk'),
]


def clean(p):
    t = p.strip().rstrip('.!?').strip()
    for a, b in CONTR:
        t = re.sub(r'\b' + re.escape(a) + r'\b', b, t, flags=re.I)
    t = t.replace('Wi-Fi', 'wi-fi')
    return t[0].lower() + t[1:] if not t.startswith('I ') and t != 'I' else t


def level(t):
    n = len(t.split())
    return 'A1' if n <= 3 else 'A2' if n <= 5 else 'B1' if n <= 7 else 'B2'


def main(write):
    tree = json.load(open(R + '/tool/taxonomy/phrase_sections.json', encoding='utf-8'))
    have = [norm(p['en']) for g in tree['groups'] for s in g['sections'] for p in s['phrases']]
    seen, rows, drop = list(have), {}, {'never': 0, 'fragment/len/digit': 0, 'duplicate': 0}
    for topic, line in SRC.items():
        for raw in line.split('|'):
            t = clean(raw)
            if NEVER.search(t):
                drop['never'] += 1
                continue
            if len(t) > 48 or re.search(r'\d|\.\.\.', t) or len(t.split()) < 1:
                drop['fragment/len/digit'] += 1
                continue
            n = norm(t)
            if any(n == s or difflib.SequenceMatcher(None, n, s).ratio() >= 0.9 for s in seen if abs(len(s) - len(n)) < 6):
                drop['duplicate'] += 1
                continue
            seen.append(n)
            sec = SEC[topic]
            if topic in (3, 7, 8, 14, 23, 24, 26, 27, 30, 31, 25, 36, 11, 32, 33):
                for rx, s2 in KEY:
                    if re.search(rx, t, re.I):
                        sec = s2
                        break
            rows.setdefault(sec, []).append('%s|%s' % (level(t), t))
    total = sum(len(v) for v in rows.values())
    print('new seeds', total, 'dropped', drop, 'by level', {l: sum(1 for v in rows.values() for x in v if x.startswith(l)) for l in ('A1', 'A2', 'B1', 'B2')})
    if write:
        f = R + '/tool/taxonomy/phrase_spec.py'
        s = open(f, encoding='utf-8').read()
        for sec, rs in rows.items():
            m = re.search(r"\('%s',[^\n]*?\"\"\"(.*?)\"\"\"\)" % sec, s, re.S)
            end = m.end(1)
            body = m.group(1)
            s = s[:end] + ('' if body.endswith('\n') else '\n') + '\n'.join(rs) + s[end:]
        open(f, 'w', encoding='utf-8').write(s)
        json.dump(rows, open(R + '/tool/handwork/w5_seeds.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)


if __name__ == '__main__':
    main('--write' in sys.argv)
