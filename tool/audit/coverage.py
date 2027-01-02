"""Offline cross-file checks and local counts. No translation text in reports."""
import csv
import unicodedata
from collections import Counter, defaultdict
from pathlib import Path


def phrase_conflicts(root):
    """Flag every differing Arabic hint for the same section and English phrase.

    Rebuild this small index on resume. A changed peer can invalidate a finding
    in an otherwise cached file. The index is never persisted.
    """
    phrases = defaultdict(lambda: defaultdict(list))
    for path in sorted((root / 'packs/hand').glob('*.csv')):
        if path.is_symlink() or path.name.startswith('.') or path.name == 'pending_review.csv':
            continue
        try:
            with path.open(encoding='utf-8-sig', newline='') as stream:
                rows = csv.reader(stream, strict=True)
                header = next(rows, [])
                if header[:2] != ['branch', 'en'] or 'ar' not in header:
                    continue
                col = header.index('ar')
                for pos, row in enumerate(rows, 2):
                    if len(row) != len(header) or not row[0].startswith('phrases.'):
                        continue
                    hint = unicodedata.normalize('NFC', row[col].strip())
                    if hint:
                        phrases[tuple(row[:2])][hint].append((path, pos))
        except (csv.Error, UnicodeError):
            # The per-file scanner reports malformed sources.
            continue
    issues = defaultdict(list)
    for alternatives in phrases.values():
        if len(alternatives) > 1:
            for locations in alternatives.values():
                for path, pos in locations:
                    issues[path].append([pos, 'ar', 'vocabulary', 'phrase-hint-conflict'])
    return issues


def scope(name):
    path = Path(name)
    if path.suffix == '.arb':
        return 'localization'
    folder = path.parent.as_posix()
    if folder.startswith('packs/') or folder.startswith('assets/taxonomy/'):
        return folder
    return 'metadata' if path.suffix == '.json' else 'code'


FIELDS = ('files', 'passed_files', 'findings', 'chunks', 'passed_chunks',
          'reviewed_chunks', 'pending_chunks')


class Coverage:
    def __init__(self):
        self.counts = defaultdict(Counter)

    def file(self, name, findings):
        entry = self.counts[scope(name)]
        entry['files'] += 1
        entry['passed_files'] += not findings
        entry['findings'] += len(findings)

    def chunk(self, name, machine, meaning):
        entry = self.counts[scope(name)]
        entry['chunks'] += 1
        entry['passed_chunks'] += machine == 'passed'
        entry[meaning + '_chunks'] += 1

    def write(self, out):
        temp = out / 'coverage.tmp'
        with temp.open('w', encoding='utf-8', newline='') as stream:
            writer = csv.writer(stream)
            writer.writerow(['scope', *FIELDS])
            for group, counts in sorted(self.counts.items()):
                writer.writerow([group, *(counts[k] for k in FIELDS)])
        temp.replace(out / 'coverage.csv')


def show(out):
    """Show the last successful scan without repeating a full phone scan."""
    path = out / 'coverage.csv'
    if not path.exists():
        raise SystemExit('Run python3 tool/audit/run.py first.')
    print('Group                    Files passed     Chunks passed     Meaning reviewed')
    with path.open(encoding='utf-8', newline='') as stream:
        for row in csv.DictReader(stream):
            group = row['scope']
            files = f"{row['passed_files']}/{row['files']}"
            passed = f"{row['passed_chunks']}/{row['chunks']}" if int(row['chunks']) else '—'
            reviewed = f"{row['reviewed_chunks']}/{row['chunks']}" if int(row['chunks']) else '—'
            print(f'{group:24} {files:16} {passed:17} {reviewed}')


if __name__ == '__main__':
    show(Path(__file__).resolve().parents[2] / '.audit')
