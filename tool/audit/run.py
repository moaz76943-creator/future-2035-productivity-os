#!/usr/bin/env python3
"""Run from any directory with Python 3.9+. No network or third-party packages."""
import argparse
import csv
import hashlib
import io
import json
import os
import sys
from collections import Counter
from pathlib import Path

# Use a qualified name to avoid importing the optional coverage package.
sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from tool.audit.coverage import Coverage, phrase_conflicts
from tool.audit.scanners import Content, ROOT, source

OUT = ROOT / '.audit'
REVIEWS = ROOT / 'tool/audit/reviewed.tsv'
SIZE = 128


def digest(raw):
    return hashlib.sha256(raw).hexdigest()[:12]


def inputs():
    yield ROOT / 'android/app/build.gradle.kts'
    for directory, extensions in [
        ('lib', {'.dart', '.arb', '.json'}), ('test', {'.dart'}),
        ('android/app/src', {'.kt', '.java', '.xml'}),
        ('tool', {'.py', '.dart', '.json'}), ('assets', {'.json'}),
        ('packs', {'.csv', '.json'}),
    ]:
        for path in sorted((ROOT / directory).rglob('*')):
            if path.suffix not in extensions or path.is_symlink() or not path.is_file():
                continue
            if path.name.startswith('.') or path.name.endswith(('.freezed.dart', '.g.dart')):
                continue
            if 'gen' in path.relative_to(ROOT).parts or path.name == 'pending_review.csv':
                continue
            yield path


def chunks(path, text, reference):
    """Bind approval to header, translation and English source, even across branches."""
    if path.suffix == '.csv':
        rows = csv.reader(io.StringIO(text, newline=''), strict=True)
        header = next(rows, [])
    else:
        data = json.loads(text)
        if path.parent.name == 'built':
            header = [data.get('lang')]
            rows = iter(data['items'])
        else:
            header = []
            rows = iter(data.items() if isinstance(data, dict) else data)
    batch = []
    for row in rows:
        if path.suffix == '.arb':
            row = (*row, reference.get(row[0]))
        batch.append(row)
        if len(batch) == SIZE:
            yield digest(json.dumps([header, batch], ensure_ascii=False).encode())
            batch.clear()
    if batch:
        yield digest(json.dumps([header, batch], ensure_ascii=False).encode())


def scan(path, raw, content):
    findings = []
    def flag(row, key, group, rule):
        findings.append([row, key, group, rule])
    hashes = []
    count = 0
    try:
        text = raw.decode('utf-8-sig')
        if path.suffix == '.csv':
            count = content.table(text, flag)
        elif path.suffix in ('.arb', '.json'):
            count = content.document(path, text, flag)
        else:
            count = source(path, text, flag)
        if path.suffix in ('.arb', '.csv', '.json'):
            hashes = list(chunks(path, text, content.en))
    except (ValueError, csv.Error, UnicodeError, RecursionError):
        flag(0, '', 'format', 'invalid-encoding-or-schema')
    return dict(count=count, hashes=hashes, findings=findings)


def save(path, result):
    temp = path.with_suffix('.tmp')
    temp.write_text(json.dumps(result, separators=(',', ':')), encoding='utf8')
    os.replace(temp, path)


def valid_cache(value, signature):
    """Recover from an interrupted or damaged local checkpoint."""
    if not isinstance(value, dict) or value.get('signature') != signature:
        return False
    if type(value.get('count')) is not int or value['count'] < 0:
        return False
    hashes, issues = value.get('hashes'), value.get('findings')
    if not isinstance(hashes, list) or not isinstance(issues, list):
        return False
    if any(not valid_digest(h) for h in hashes):
        return False
    if Path(signature[0]).suffix in ('.arb', '.json', '.csv'):
        if len(hashes) != (value['count'] + SIZE - 1) // SIZE:
            return False
    return all(isinstance(row, list) and len(row) == 4 and type(row[0]) is int
               and all(isinstance(f, str) for f in row[1:]) for row in issues)


def valid_digest(token):
    return (isinstance(token, str) and len(token) == 12
            and all(c in '0123456789abcdef' for c in token))


def cached(path, content, version, full):
    raw = path.read_bytes()
    name = path.relative_to(ROOT).as_posix()
    cache = OUT / 'cache' / (digest(name.encode()) + '.json')
    signature = [name, version, digest(raw)]
    if not full and cache.exists():
        try:
            value = json.loads(cache.read_bytes())
            if valid_cache(value, signature):
                return value, True
        except (KeyError, ValueError, TypeError):
            pass
    value = scan(path, raw, content)
    value['signature'] = signature
    save(cache, value)
    return value, False


def report(content, version, full):
    reviewed = set()
    coordinates = set()
    if REVIEWS.exists():
        with REVIEWS.open(encoding='utf8', newline='') as f:
            for name, number, token in csv.reader(f, delimiter='\t'):
                key = (name, int(number))
                if key[1] < 1 or key in coordinates or not valid_digest(token):
                    raise ValueError(f'Invalid or duplicate review at {name} chunk {number}')
                coordinates.add(key)
                reviewed.add((*key, token))
    coverage = Coverage()
    conflicts = phrase_conflicts(ROOT)
    totals = Counter()
    rules = Counter()
    with (OUT / 'pending.tmp').open('w', newline='', encoding='utf8') as f, (
            OUT / 'progress.tmp').open('w', newline='', encoding='utf8') as g:
        pending, progress = csv.writer(f), csv.writer(g)
        pending.writerow(['path', 'record', 'column', 'group', 'rule'])
        progress.writerow(['path', 'records', 'chunk', 'sha256_12', 'machine', 'meaning'])
        for path in inputs():
            value, reused = cached(path, content, version, full)
            name = value['signature'][0]
            totals['files'] += 1
            totals['reused'] += reused
            totals[path.suffix] += value['count']
            issues = set()
            findings = value['findings'] + conflicts.get(path, [])
            coverage.file(name, findings)
            for row, key, group, rule in findings:
                pending.writerow([name, row, key, group, rule])
                rules[group + '/' + rule] += 1
                index = row - (2 if path.suffix == '.csv' else 1)
                issues.add(index // SIZE + 1)
            totals['flagged_files' if issues else 'machine_passed_files'] += 1
            for i, token in enumerate(value['hashes'] or [''], 1):
                machine = 'flagged' if i in issues or 0 in issues or not token and issues else 'passed'
                key = (name, i, token)
                meaning = 'pending' if token else 'n/a'
                if token:
                    totals['chunks'] += 1
                    if key in reviewed:
                        meaning = 'reviewed'
                        totals['meaning_reviewed'] += 1
                        reviewed.remove(key)
                    coverage.chunk(name, machine, meaning)
                progress.writerow([name, value['count'], i, token, machine, meaning])
    os.replace(OUT / 'pending.tmp', OUT / 'pending_review.csv')
    os.replace(OUT / 'progress.tmp', OUT / 'progress.csv')
    coverage.write(OUT)
    totals['stale_reviews'] = len(reviewed)
    totals['findings'] = sum(rules.values())
    save(OUT / 'summary.json', dict(totals=totals, rules=rules))
    print(dict(totals))
    print(rules.most_common(12))
    blocking = ('format/invalid-encoding-or-schema', 'vocabulary/phrase-hint-conflict',
                'vocabulary/header', 'vocabulary/width', 'language/plural-fallback')
    return bool(reviewed or any(rules[rule] for rule in blocking))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--full', action='store_true', help='ignore cached checks')
    parser.add_argument('--strict', action='store_true', help='fail on any review hint')
    args = parser.parse_args()
    (OUT / 'cache').mkdir(parents=True, exist_ok=True)
    deps = [Path(__file__), Path(__file__).with_name('scanners.py'), ROOT / 'tool/ai/packs/rules.py',
            ROOT / 'tool/data/l10n_support.json']
    deps.extend(ROOT / name for name in ('tool/check_l10n.py', 'tool/l10n_common.py',
                                         'packs/language_rules.json'))
    deps.extend(ROOT / 'lib/l10n' / name for name in
                ('app_en.arb', 'languages.json', 'same_as_english.json'))
    version = digest(b'\0'.join(f.read_bytes() for f in deps))
    failed = report(Content(), version, args.full)
    if args.strict:
        failed |= bool(json.loads((OUT / 'summary.json').read_bytes())['totals']['findings'])
    return int(failed)


if __name__ == '__main__':
    raise SystemExit(main())
