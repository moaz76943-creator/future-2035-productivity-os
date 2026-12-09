"""Phrase record schema, status machine and per-record validation."""
import hashlib
import re
import unicodedata

from registry import source_state

STATUSES = ['PENDING', 'CANDIDATE', 'VALIDATING', 'REVIEW_REQUIRED', 'APPROVED',
            'REJECTED', 'BLOCKED_LICENSE', 'RELEASED']
NEXT = {
    'PENDING': {'CANDIDATE', 'REJECTED', 'BLOCKED_LICENSE'},
    'CANDIDATE': {'VALIDATING', 'REJECTED', 'BLOCKED_LICENSE'},
    'VALIDATING': {'REVIEW_REQUIRED', 'REJECTED', 'BLOCKED_LICENSE'},
    'REVIEW_REQUIRED': {'APPROVED', 'REJECTED', 'BLOCKED_LICENSE'},
    'APPROVED': {'RELEASED', 'REJECTED'},
    'REJECTED': set(), 'BLOCKED_LICENSE': {'CANDIDATE'}, 'RELEASED': set(),
}
CATEGORIES = ['greetings', 'basic', 'questions', 'daily', 'home_family', 'food', 'travel',
              'shopping', 'work_edu', 'health', 'feelings', 'social']
CEFR = ['A1', 'A2', 'B1']
CEFR_TARGET = {'A1': 500, 'A2': 400, 'B1': 300}
EVIDENCE_KINDS = {'corpus_count', 'aggregate_stat', 'original'}  # 'model_estimate' is never accepted
MAX_LEN = 48


def norm(text):
    t = unicodedata.normalize('NFKC', text).casefold()
    t = re.sub(r'[\W_]+', ' ', t, flags=re.U)
    return re.sub(r'\s+', ' ', t).strip()


def phrase_id(lang, text):
    return '%s-%s' % (lang, hashlib.sha256(norm(text).encode('utf-8')).hexdigest()[:12])


def new_record(lang, locale, text, category, cefr, source_id, evidence, register='neutral'):
    return {
        'id': phrase_id(lang, text), 'lang': lang, 'locale': locale, 'text': text.strip(),
        'category': category, 'cefr': cefr, 'register': register, 'status': 'PENDING', 'version': 1,
        'frequency': evidence,  # {'kind','rank','source','value'}; 'original' needs rank None
        'checks': {'grammar': None, 'naturalness': None, 'semantic': None, 'variant': None},
        'provenance': {'source': source_id, 'license_ref': None}, 'duplicate_of': None,
    }


def check_record(r):
    """Return a list of problems (empty = structurally valid). Does not approve anything."""
    p = []
    if not r.get('text') or len(r['text']) > MAX_LEN:
        p.append('text empty or longer than %d' % MAX_LEN)
    if re.search(r'\d', r.get('text', '')):
        p.append('digits in text')
    if r.get('text', '')[-1:] in '.!?;:。！？':
        p.append('final punctuation')
    if r.get('category') not in CATEGORIES:
        p.append('bad category')
    if r.get('cefr') not in CEFR:
        p.append('bad cefr')
    if r.get('status') not in STATUSES:
        p.append('bad status')
    f = r.get('frequency') or {}
    if f.get('kind') not in EVIDENCE_KINDS:
        p.append('frequency evidence kind not accepted: %r' % f.get('kind'))
    if f.get('kind') in ('corpus_count', 'aggregate_stat') and not isinstance(f.get('rank'), int):
        p.append('frequency rank missing')
    return p


def can_approve(r):
    """APPROVED needs a verified license, all checks passed and naturalness by a native reviewer."""
    p = check_record(r)
    state, why = source_state(r['provenance']['source'])
    if state != 'OK':
        p.append('license: ' + why)
    c = r['checks']
    for k in ('grammar', 'naturalness', 'semantic', 'variant'):
        if not c.get(k) or c[k].get('result') != 'pass':
            p.append('check %s not passed' % k)
    if c.get('naturalness') and c['naturalness'].get('by') != 'native_reviewer':
        p.append('naturalness must be confirmed by a native reviewer')
    if r.get('duplicate_of'):
        p.append('duplicate of ' + r['duplicate_of'])
    return p


def move(r, new):
    if new not in NEXT[r['status']]:
        raise ValueError('illegal transition %s -> %s' % (r['status'], new))
    if new == 'APPROVED':
        bad = can_approve(r)
        if bad:
            raise ValueError('cannot approve: ' + '; '.join(bad))
    r['status'] = new
    r['version'] += 1
    return r
