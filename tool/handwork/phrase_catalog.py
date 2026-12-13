"""Validate phrase sources and reproduce hand CSVs without network access."""
import csv
import importlib
import io
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
# Published keys stay stable when a phrase is moved to another topic.
_HISTORICAL = {
    ('language_help', 'could you write it down'): 'request',
    ('shop_try', 'where is the fitting room'): 'shop_find',
    ('time_plans', 'I will be there in ten minutes'): 'message',
}


def modules():
    for path in sorted(HERE.glob('phrases[0-9]*_data.py')):
        yield importlib.import_module(path.stem)


def entries(module):
    for section, block in module.T.items():
        for line in block.strip().splitlines():
            en, equals, rest = line.partition('=')
            fields = [item.strip() for item in rest.split('|')]
            if not equals or not en or len(fields) not in (len(module.CODES), len(module.CODES) + 1):
                raise ValueError(f'Invalid columns in {module.__name__} for {en}')
            yield section, en, fields


def catalog():
    doc = json.loads((ROOT / 'tool/taxonomy/phrase_sections.json').read_text(encoding='utf-8'))
    where = {(s['id'], p['en']) for g in doc['groups'] for s in g['sections']
             for p in s['phrases'] if all(k.startswith('phrases.') for k in p.get('keys', []))}
    hints = {}
    for module in modules():
        for section, en, fields in entries(module):
            if len(fields) == len(module.CODES) + 1:
                key = (_HISTORICAL.get((section, en), section), en)
                if fields[0] and hints.get(key) and hints[key] != fields[0]:
                    raise ValueError(f'Conflicting Arabic hints for {section} / {en}')
                hints[key] = fields[0] or hints.get(key, '')
    return where, hints


def rows_for(module, reference):
    where, hints = reference
    overrides = getattr(module, 'HINTS', {})
    rows, seen = [], set()
    for section, en, fields in entries(module):
        key = section, en
        current_key = (_HISTORICAL.get(key, section), en)
        if current_key not in where:
            raise ValueError(f'Unknown seed in {section} / {en}')
        if en in seen:
            raise ValueError(f'Duplicate phrase in {module.__name__} for {en}')
        seen.add(en)
        if len(fields) == len(module.CODES):
            hint = overrides.get(en, hints.get(key, hints.get(current_key)))
            if hint is None:
                raise ValueError(f'Missing Arabic hint for {section} / {en}')
            fields.insert(0, hint)
        rows.append([f'phrases.{section}', en, *fields])
    if set(overrides) - seen:
        raise ValueError(f'Unknown override in {module.__name__}')
    return rows


def render(codes, rows, original=b''):
    """Retain UTF-8 BOM, quoting, logical keys and each existing line ending."""
    header = ['branch', 'en', 'ar', *codes]
    bom = b'\xef\xbb\xbf' if original.startswith(b'\xef\xbb\xbf') else b''
    lines = original[len(bom):].splitlines(keepends=True)
    if original and len(lines) != len(rows) + 1:
        raise ValueError('Unexpected record count or multiline phrase')
    output = bytearray(bom)
    for i, row in enumerate([header, *rows]):
        if len(row) != len(header) or any('\r' in c or '\n' in c for c in row):
            raise ValueError('Unexpected CSV shape')
        if not original:
            buf = io.StringIO(newline='')
            csv.writer(buf).writerow(row)
            output.extend(buf.getvalue().encode())
            continue
        line = lines[i].decode('utf-8')
        previous = next(csv.reader([line], strict=True))
        if len(previous) != len(row) or previous[:2] != row[:2] or (i == 0 and previous != row):
            raise ValueError(f'Existing CSV keys or columns changed at record {i + 1}')
        if previous != row:
            fields = list(re.finditer(r'(?:^|,)("(?:[^"]|"")*"|[^,"\r\n]*)', line))
            if len(fields) != len(row):
                raise ValueError(f'Unexpected quoting at record {i + 1}')
            for match, value, old in reversed(list(zip(fields, row, previous))):
                if value == old:
                    continue
                start, end = match.span(1)
                if line[start:end].startswith('"'):
                    value = '"' + value.replace('"', '""') + '"'
                elif ',' in value or '"' in value:
                    raise ValueError(f'New quoting required at record {i + 1}')
                line = line[:start] + value + line[end:]
            if next(csv.reader([line], strict=True)) != row:
                raise ValueError(f'Could not preserve CSV fields at record {i + 1}')
        output.extend(line.encode())
    return bytes(output)
