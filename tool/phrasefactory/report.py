#!/usr/bin/env python3
"""Per-language quality/readiness report from the factory records. usage: report.py FACTORY_DIR [OUT.md]
Counts only; nothing is estimated. Token cost of this pipeline so far: 0 model tokens (rules + LanguageTool)."""
import collections
import json
import os
import sys

from registry import LANGS, source_state
from release import gate
from schema import CEFR_TARGET


def main(fac, out=None):
    rows, lines = [], []
    langs = [l[0] for l in LANGS] + ['zh_Hant']
    for code in langs:
        p = os.path.join(fac, code, 'records.jsonl')
        if not os.path.exists(p):
            rows.append((code, 0, 0, 0, 0, '-', 'no records'))
            continue
        rs = [json.loads(x) for x in open(p, encoding='utf-8')]
        lvl = collections.Counter(r['cefr'] for r in rs)
        g = collections.Counter((r['checks']['grammar'] or {}).get('result', 'none') for r in rs)
        native = sum(1 for r in rs if (r['checks']['naturalness'] or {}).get('by') == 'native_reviewer')
        lic = source_state('own_generation')[0]
        rows.append((code, len(rs), g['pass'], g['flagged'], native, '%d/%d/%d' % (lvl['A1'], lvl['A2'], lvl['B1']),
                     'blocked: ' + ('licence' if lic != 'OK' else 'native review') + ', gap to 1200 = %d' % max(0, 1200 - len(rs))))
    lines.append('| lang | records | grammar pass (auto) | flagged | native-reviewed | A1/A2/B1 | release |')
    lines.append('|---|---|---|---|---|---|---|')
    for r in rows:
        lines.append('| ' + ' | '.join(str(x) for x in r) + ' |')
    tot = sum(r[1] for r in rows)
    lines.append('\nTotal records %d; native-reviewed 0; approved 0; released 0. Target per language: %s = 1200.' % (tot, CEFR_TARGET))
    text = '\n'.join(lines)
    if out:
        open(out, 'w', encoding='utf-8').write(text + '\n')
    print(text)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else None)
