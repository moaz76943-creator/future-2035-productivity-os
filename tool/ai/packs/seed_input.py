"""Local seed validation shared by the agent and the legacy list pack exporter."""
import csv
import json
import unicodedata
from pathlib import Path

import levels
import rules


def wrong_script(code, word):
    """Reject script mismatches and corrupted mixed-script fragments.

    A short borrowed abbreviation alongside native letters is legitimate.
    Unknown scripts stay available for review by the existing language gates.
    """
    script = levels.lang_script(code)
    expected = rules.SCRIPTS.get(script)
    if not expected:
        return False
    letters = [c for c in word if c.isalpha() and unicodedata.category(c) != 'Lm']
    foreign = [c for c in letters if not unicodedata.name(c, '').startswith(expected)]
    if not foreign:
        return False
    # Retain ordinary combinations such as T-shirt in Japanese and SIM in Cyrillic.
    if len(foreign) < len(letters) and all('A' <= c <= 'Z' for c in foreign):
        return False
    return len(foreign) > len(letters) / 10 or any(
        unicodedata.name(c, '').startswith(('GREEK', 'CYRILLIC', 'HEBREW')) for c in foreign)


def read_seeds(root):
    """Keep the historical pair shape with an empty reserved second field."""
    seeds = {}
    for path in sorted((Path(root) / 'packs/seed').glob('*.csv')):
        with path.open(encoding='utf-8-sig', newline='') as stream:
            for row in csv.DictReader(stream):
                code = row.get('lang', '')
                code = {'zh-CN': 'zh', 'zh-TW': 'zh_Hant', 'pt-BR': 'pt'}.get(code, code)
                key = f"{row.get('main', '')}.{row.get('sub', '')}"
                ar, word = (row.get('ar') or '').strip(), (row.get('target') or '').strip()
                if code and ar and word and not wrong_script(code, word):
                    seeds.setdefault(code, {})[(key, ar)] = (word, '')
    return seeds


def stage_list(source, destination):
    """Keep snapshots intact. Only export usable items from legacy list packs."""
    path = Path(source)
    data = json.loads(path.read_text(encoding='utf-8'))
    code = data['lang']
    if code != path.stem or not isinstance(data['items'], list) or data['count'] != len(data['items']):
        raise ValueError(f'Unexpected pack schema in {path.name}')
    prohibited = {'pron', 'pronunciation', 'phonetic', 'ipa'}
    if any(v for k, v in data.items() if k.casefold() in prohibited):
        raise ValueError(f'Unexpected pronunciation field in {path.name}')
    items = []
    for item in data['items']:
        word = item.get('target')
        if not isinstance(word, str) or not word.strip() or wrong_script(code, word):
            continue
        if any(v for k, v in item.items() if k.casefold() in prohibited):
            continue
        items.append(item)
    if not items:
        return 0
    data.update(items=items, count=len(items))
    Path(destination).write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    return len(items)
