"""Wave 5 phrase batches. Keep both published seed layouts reproducible."""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
_L = {'A1': 0, 'A2': 1, 'B1': 2, 'B2': 3}
_d = json.loads((HERE / 'w5_seeds.json').read_text(encoding='utf-8'))
ALL = sorted([(section, item.split('|', 1)[1], item.split('|', 1)[0])
              for section, values in _d.items() for item in values],
             key=lambda row: _L[row[2]])

# Batches 42–97 used the 592 seeds that remained after excluding existing
# vocabulary. Batches 131–138 used all 598. Never derive historical positions
# from today's mutable taxonomy or a newly assigned vocabulary key.
_ADDITIONS = {'first of all', 'for example', 'furthermore', 'however', 'therefore', 'meanwhile'}
_ORIGINAL = {
    (0, 74): '21b3847cb9cb', (74, 154): '06d9ed2e8869',
    (154, 234): '88d7c94d4f36', (234, 314): '75381996bc98',
    (314, 394): 'b4632b6b8aa4', (394, 474): 'da3fda31d059',
    (474, 554): 'e60f22c7abce', (554, 592): '4d99a339271f',
}
_LATER = {
    (0, 80): '5037797e171a', (80, 160): '06d9ed2e8869',
    (160, 240): '88d7c94d4f36', (240, 320): '75381996bc98',
    (320, 400): 'b4632b6b8aa4', (400, 480): 'da3fda31d059',
    (480, 592): '0f0bb5e0138e', (592, 598): 'c38fb6580364',
}


def seeds(a, b):
    key = a, b
    pool = ALL
    if key in _ORIGINAL:
        pool = [row for row in ALL if row[1] not in _ADDITIONS]
    result = pool[a:b]
    expected = _ORIGINAL.get(key, _LATER.get(key))
    if expected and hashlib.sha256(repr(result).encode('utf-8')).hexdigest()[:12] != expected:
        raise ValueError(f'Wave 5 English seed order changed in {a}:{b}')
    return result


def listing(a, b):
    return '\n'.join(f'{i:03d} {en}' for i, (_, en, _) in enumerate(seeds(a, b), 1))


def build(LANG, a, b):
    rows = seeds(a, b)
    cols = {}
    for code, block in LANG.items():
        lines = block.strip().splitlines()
        if len(lines) != len(rows):
            raise ValueError(f'Unexpected number of {code} translations in {a}:{b}')
        cols[code] = []
        for i, line in enumerate(lines, 1):
            idx, _, value = line.strip().partition(' ')
            if idx != f'{i:03d}':
                raise ValueError(f'Bad {code} row index at {i}')
            cols[code].append(value.strip())
    result = {}
    for i, (section, en, _) in enumerate(rows):
        text = '|'.join(col[i] for col in cols.values())
        result.setdefault(section, []).append(f'{en}={text}')
    return {key: '\n'.join(values) for key, values in result.items()}
