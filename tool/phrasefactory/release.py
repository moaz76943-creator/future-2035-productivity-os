"""Phrase compiler and release manager. A release FAILS unless every gate holds; nothing is padded."""
import hashlib
import json
import os
import sqlite3

from registry import source_state
from schema import check_record, norm
from store import ReleaseLock

REQUIRED = 1200


def gate(records, required=REQUIRED):
    """Return the list of blocking issues for a language (empty list = releasable)."""
    issues = []
    ok = [r for r in records if r['status'] == 'APPROVED']
    if len(ok) != required:
        issues.append('approved count %d != %d' % (len(ok), required))
    seen = set()
    for r in ok:
        n = norm(r['text'])
        if n in seen or r.get('duplicate_of'):
            issues.append('duplicate %s' % r['id'])
        seen.add(n)
        for p in check_record(r):
            issues.append('%s: %s' % (r['id'], p))
        st, why = source_state(r['provenance']['source'])
        if st != 'OK':
            issues.append('%s: license %s' % (r['id'], why))
        for k, c in r['checks'].items():
            if not c or c.get('result') != 'pass':
                issues.append('%s: check %s not passed' % (r['id'], k))
    return issues


def build_pack(lang, records, outdir, required=REQUIRED):
    issues = gate(records, required)
    if issues:
        raise RuntimeError('release blocked for %s: %d issues, first: %s' % (lang, len(issues), issues[0]))
    ok = [r for r in records if r['status'] == 'APPROVED']
    d = os.path.join(outdir, 'language-pack', lang)
    with ReleaseLock(os.path.join(outdir, '.release.lock')):
        os.makedirs(d, exist_ok=True)
        public = [{k: r[k] for k in ('id', 'lang', 'locale', 'text', 'category', 'cefr', 'register', 'version')} for r in ok]
        with open(os.path.join(d, 'phrases.jsonl'), 'w', encoding='utf-8') as f:
            for p in public:
                f.write(json.dumps(p, ensure_ascii=False) + '\n')
        db = sqlite3.connect(os.path.join(d, 'phrases.sqlite'))
        db.execute('CREATE TABLE IF NOT EXISTS phrase(id TEXT PRIMARY KEY, text TEXT, category TEXT, cefr TEXT, register TEXT)')
        db.executemany('INSERT OR REPLACE INTO phrase VALUES(?,?,?,?,?)',
                       [(p['id'], p['text'], p['category'], p['cefr'], p['register']) for p in public])
        db.commit()
        db.close()
        json.dump({'lang': lang, 'count': len(public), 'schema': 1}, open(os.path.join(d, 'manifest.json'), 'w'))
        json.dump({'approved': len(public), 'issues': []}, open(os.path.join(d, 'quality-report.json'), 'w'))
        json.dump({r['id']: r['provenance'] for r in ok}, open(os.path.join(d, 'provenance-audit.json'), 'w'))
        sums = ['%s  %s' % (hashlib.sha256(open(os.path.join(d, n), 'rb').read()).hexdigest(), n)
                for n in sorted(os.listdir(d)) if n != 'checksums.sha256']
        open(os.path.join(d, 'checksums.sha256'), 'w').write('\n'.join(sums) + '\n')
    return d
