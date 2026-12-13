#!/usr/bin/env python3
"""Add new English feature messages without resetting the maintained ARB."""
import collections
import json
import os
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ARB = HERE.parent / 'lib/l10n/app_en.arb'
FRAGMENTS = HERE / 'strings'
# Retired by the app. The older feature snapshots still declare these keys.
_RETIRED = {
    'flashcardsNewCount', 'focusTargetCaption', 'goalsPercentOfTarget', 'notesTagsHint',
    'taskDeleteConfirm', 'taskEstimateValue', 'taskTrackedValue', 'taskSubtaskDetailsHint',
    'taskNoLabels', 'taskMoreDetails',
}


def _unique(entries):
    data = collections.OrderedDict(entries)
    if len(data) != len(entries):
        raise ValueError('Duplicate localization key')
    return data


def _read(path):
    return json.loads(path.read_bytes(), object_pairs_hook=_unique)


def merge(template, directory):
    """Existing messages and metadata always come from the current template."""
    if template.get('@@locale') != 'en' or len(template) == 1:
        raise ValueError('Expected the existing English ARB')
    result = template.copy()
    seen = set()
    for fragment in sorted(directory.glob('*.json')):
        for key, entry in _read(fragment).items():
            if key in seen or not key or key.startswith('@'):
                raise ValueError(f'Duplicate or invalid feature key {key} in {fragment.name}')
            seen.add(key)
            if key in template or key in _RETIRED:
                continue
            if '@' + key in template or not entry['text'].strip() or not entry['desc'].strip():
                raise ValueError(f'Incomplete feature entry {key}')
            result[key] = entry['text']
            meta = {'description': entry['desc']}
            if entry.get('placeholders'):
                meta['placeholders'] = {n: {'type': t} for n, t in entry['placeholders'].items()}
            result['@' + key] = meta
    return result


def generate(path=ARB, directory=FRAGMENTS):
    before = path.read_bytes()
    current = json.loads(before, object_pairs_hook=_unique)
    result = merge(current, directory)
    if result == current:
        return result
    # Preserve existing layout. Only append complete pairs to the top-level object.
    bom = b'\xef\xbb\xbf' if before.startswith(b'\xef\xbb\xbf') else b''
    raw = before[len(bom):].decode('utf-8')
    newline = '\r\n' if '\r\n' in raw else '\n'
    additions = {k: v for k, v in result.items() if k not in current}
    extra = json.dumps(additions, ensure_ascii=False, indent=2)[2:-2].replace('\n', newline)
    end = raw.rindex('}')
    pos = len(raw[:end].rstrip())
    encoded = bom + (raw[:pos] + ',' + newline + extra + raw[pos:]).encode('utf-8')
    if json.loads(encoded, object_pairs_hook=_unique) != result:
        raise ValueError('Invalid merged English messages')
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as stream:
        staged = Path(stream.name)
        stream.write(encoded)
    try:
        staged.chmod(path.stat().st_mode)
        if before != path.read_bytes():
            raise ValueError('English template changed during generation')
        os.replace(staged, path)
    finally:
        staged.unlink(missing_ok=True)
    return result


# Existing tools import S, s and out. Importing this module never writes the ARB.
S = collections.OrderedDict()


def s(key, text, desc, **ph):
    S[key] = (text, desc, ph)


out = merge(_read(ARB), FRAGMENTS)
for key, value in out.items():
    if not key.startswith('@'):
        metadata = out['@' + key]
        fields = {k: v['type'] for k, v in metadata.get('placeholders', {}).items()}
        S[key] = (value, metadata['description'], fields)


if __name__ == '__main__':
    generate()
    print(len(S), 'keys')
