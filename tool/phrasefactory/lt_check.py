#!/usr/bin/env python3
"""Batch grammar check with LanguageTool (only where it supports the language). usage: lt_check.py FACTORY_DIR LT_LIB_DIR LANG...
Writes FACTORY_DIR/<lang>/lt-flags.jsonl and updates records: grammar.result = 'pass' (by languagetool, auto) when
nothing is flagged, 'flagged' otherwise. An automatic pass is NOT approval (APPROVED still needs a native reviewer)."""
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
# Rules that contradict project cell rules (no inverted marks, no end punctuation, no tashkeel) or fire on fragments.
IGNORE = ('ES_INITIAL_QUESTION_MARK', 'POINT', 'POINTS_2', 'AR_DIACRITICS_REPLACE', 'PLACE_DE_LA_VIRGULE', 'O',
          'GREEK_PUNC_1', 'INTERJECTIONS_PUNTUATION', 'CIARKA_CITOSLOVCE')


def build(lib):
    cls = os.path.join(lib, '..', 'LtBatch.class')
    if not os.path.exists(cls) or os.path.getmtime(cls) < os.path.getmtime(HERE + '/LtBatch.java'):
        subprocess.check_call(['javac', '-encoding', 'UTF-8', '-cp', lib + '/*', '-d', os.path.join(lib, '..'),
                               HERE + '/LtBatch.java'], stderr=subprocess.DEVNULL)
    return os.path.join(lib, '..')


def main(fac, lib, langs):
    cdir = build(lib)
    for lang in langs:
        path = os.path.join(fac, lang, 'records.jsonl')
        recs = [json.loads(l) for l in open(path, encoding='utf-8')]
        inp = ''.join('%s\t%s\t%s\n' % (lang, r['id'], r['text']) for r in recs)
        p = subprocess.run(['java', '-Xmx2g', '-cp', cdir + ':' + lib + '/*', 'LtBatch'], input=inp,
                           capture_output=True, text=True, encoding='utf-8')
        flags, unsup = {}, False
        for l in p.stdout.splitlines():
            if l.startswith('{'):
                d = json.loads(l)
                if 'unsupported' in d:
                    unsup = True
                elif d['rule'] not in IGNORE:
                    flags.setdefault(d['id'], []).append(d['rule'] + ': ' + d['msg'])
        if unsup:
            print(lang, 'LanguageTool unsupported')
            continue
        with open(path, 'w', encoding='utf-8') as f, open(os.path.join(fac, lang, 'lt-flags.jsonl'), 'w', encoding='utf-8') as g:
            for r in recs:
                fl = flags.get(r['id'])
                r['checks']['grammar'] = {'result': 'flagged' if fl else 'pass', 'by': 'languagetool', 'auto': True}
                if fl:
                    g.write(json.dumps({'id': r['id'], 'text': r['text'], 'seed_en': r.get('seed_en'), 'flags': fl}, ensure_ascii=False) + '\n')
                f.write(json.dumps(r, ensure_ascii=False) + '\n')
        print(lang, 'checked', len(recs), 'flagged', len(flags))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2], sys.argv[3:])
