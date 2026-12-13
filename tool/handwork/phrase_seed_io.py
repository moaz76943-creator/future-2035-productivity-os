"""Append phrase rows without replacing earlier seed batches."""
import hashlib
import json
import os
import tempfile
from pathlib import Path


# Published section lengths bind each immutable prefix. Added seeds go after
# the original rows, even when their CEFR level sorts before a published seed.
_PUBLISHED = {
    'w5': ('14f08ff162ea', (8, 10, 8, 5, 15, 18, 20, 8, 2, 5, 2, 13, 30, 27, 18, 26,
                            11, 28, 21, 15, 14, 8, 5, 37, 16, 14, 17, 17, 15, 11, 27,
                            41, 15, 19, 31, 21)),
    'w6': ('fc98d9ce57a3', (11, 9, 7, 7, 7, 7, 12, 9, 9, 10, 10, 7, 6, 7, 11, 7, 9,
                            7, 10, 10, 6, 11, 11, 6, 8, 7, 7, 7, 5, 7, 10, 10, 9, 8,
                            11, 12, 8, 10, 8, 12)),
}


def ordered_seeds(batch, sections):
    expected, lengths = _PUBLISHED[batch]
    published, later = [], []
    for index, (section, items) in enumerate(sections.items()):
        limit = lengths[index] if index < len(lengths) else 0
        for i, line in enumerate(items):
            level, text = line.split('|', 1)
            (published if i < limit else later).append((section, text, level))
    published.sort(key=lambda r: r[2])
    if hashlib.sha256(repr(published).encode()).hexdigest()[:12] != expected:
        raise ValueError(f'Seed order has changed in {batch}')
    return published + sorted(later, key=lambda r: r[2])


def _encoded(data, previous):
    raw = json.dumps(data, ensure_ascii=False, indent=0).encode('utf-8')
    if b'\r\n' in previous:
        raw = raw.replace(b'\n', b'\r\n')
    if previous.endswith(b'\n'):
        raw += b'\r\n' if previous.endswith(b'\r\n') else b'\n'
    if previous.startswith(b'\xef\xbb\xbf'):
        raw = b'\xef\xbb\xbf' + raw
    return raw


def _stage(path, raw):
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as stream:
        tmp = Path(stream.name)
        try:
            stream.write(raw)
            tmp.chmod(path.stat().st_mode if path.exists() else 0o644)
        except OSError:
            tmp.unlink(missing_ok=True)
            raise
    return tmp


def append_rows(root, batch, rows):
    if not rows:
        return
    tools = Path(root) / 'tool'
    table = tools / 'taxonomy/phrase_rows.json'
    wave = tools / 'handwork' / f'{batch}_seeds.json'
    before = {table: table.read_bytes(), wave: wave.read_bytes() if wave.exists() else b''}
    sections = json.loads(before[table])
    seeds = json.loads(before[wave] or b'{}')
    authored = {line.partition('|')[2].casefold(): sid
                for sid, lines in sections.items() for line in lines}
    for section, items in rows.items():
        if section not in sections:
            raise ValueError(f'Unknown phrase section {section}')
        for item in items:
            level, sep, en = item.partition('|')
            if level not in ('A1', 'A2', 'B1', 'B2', 'C1', 'C2') or not sep or not en.strip():
                raise ValueError('Invalid phrase seed')
            key = en.casefold()
            if key in authored:
                if authored[key] != section or item not in sections[section]:
                    raise ValueError(f'Conflicting phrase in {section}')
                continue
            authored[key] = section
            sections[section].append(item)
            seeds.setdefault(section, []).append(item)
    staged = {}
    try:
        for path, data in ((table, sections), (wave, seeds)):
            raw = _encoded(data, before[path])
            if raw != before[path]:
                staged[path] = _stage(path, raw)
        if any((p.read_bytes() if p.exists() else b'') != raw for p, raw in before.items()):
            raise ValueError('Phrase files changed during import')
        # Keep the original table available if publication of the wave fails.
        if table in staged:
            os.replace(staged[table], table)
        try:
            if wave in staged:
                os.replace(staged[wave], wave)
        except OSError:
            if table in staged:
                os.replace(_stage(table, before[table]), table)
            raise
    finally:
        for tmp in staged.values():
            tmp.unlink(missing_ok=True)
