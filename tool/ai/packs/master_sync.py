"""Add words to a temporary pack checkout without modifying an existing checkout."""
import json
import re
import subprocess
import tempfile
from pathlib import Path

import levels
import rules
from master_rows import EXCLUDED_LANGS, pack_code, validate_item


def _safe_path(folder, name):
    path = folder / name
    if path.is_symlink() or path.resolve().parent != folder.resolve():
        raise ValueError('Unexpected linked pack path')
    return path


def _write_pack(folder, code, candidates, names):
    path = _safe_path(folder, code + '.json')
    if path.exists():
        pack = json.loads(path.read_bytes())
        if pack.get('lang') != code or not isinstance(pack.get('items'), dict):
            raise ValueError('Unexpected pack header')
    else:
        pack = {'lang': code, 'names': dict(names), 'items': {}, 'pron': {}}
    items = pack['items']
    cap = levels.lang_cap(code)['max_items']
    for key, word in candidates.items():
        if len(items) >= cap:
            break
        if key not in items and validate_item(code, word, '')[0]:
            items[key] = word
    if 'pron' in pack:
        pack['pron'] = {}
    data = json.dumps(pack, ensure_ascii=False, indent=2, sort_keys=True)
    path.write_text(data, encoding='utf-8')


def update_packs(folder, store):
    en = json.loads(_safe_path(folder, 'en.json').read_bytes())
    by_word = {(r[4].lower(), r[5].lower(), r[7].lower()): r[6]
               for r in store.get('en', {}).values()
               if not (rules.BANNED.search(r[7]) or rules.screen(r[7])
                       or rules.BANNED_AR.search(r[6]) or rules.cell_screen(r[6]))}
    ar_items, by_hint = {}, {}
    for key, text in en['items'].items():
        topic = key.lower().split('.')[:2]
        ar = by_word.get((*topic, text.strip().lower()))
        if ar:
            ar_items[key] = ar
            lookup = (*topic, ar)
            # Ambiguous hints must not connect a translation to a different word.
            by_hint[lookup] = key if lookup not in by_hint else None
    _write_pack(folder, 'ar', ar_items, {})
    updated = ['ar']
    for lang, rows in sorted(store.items()):
        code = pack_code(lang)
        if code in EXCLUDED_LANGS | {'en', 'ar'} or len(rows) < 650:
            continue
        if not re.fullmatch(r'[a-z]{2,3}(?:_[A-Za-z]{2,4})?', code):
            raise ValueError('Invalid language code')
        candidates = {by_hint[k]: row[7] for k, row in rows.items() if by_hint.get(k)}
        _write_pack(folder, code, candidates, en.get('names', {}))
        updated.append(code)
    return updated


def sync_content_packs(repo_root: str, master_path: str, store: dict, push: bool):
    """Use a detached, private staging directory and a non-forced publication."""
    git = ['git', '-C', str(repo_root)]
    with tempfile.TemporaryDirectory(prefix='pack-sync-') as tmp:
        checkout = Path(tmp) / 'checkout'
        subprocess.check_call([*git, 'fetch', '--no-tags', 'origin', 'content-packs'])
        subprocess.check_call([*git, 'worktree', 'add', '--detach', str(checkout), 'FETCH_HEAD'])
        try:
            packs = _safe_path(checkout, 'packs')
            updated = update_packs(packs, store)
            seed = _safe_path(packs, 'seed')
            seed.mkdir(exist_ok=True)
            _safe_path(seed, 'master_all.csv').write_bytes(Path(master_path).read_bytes())
            print(f'Synced {len(updated)} packs and master_all.csv')
            if not push:
                return
            local = ['git', '-C', str(checkout)]
            subprocess.check_call([*local, 'add', '--', 'packs/'])
            result = subprocess.run([*local, 'diff', '--cached', '--quiet'])
            if result.returncode == 0:
                return
            if result.returncode != 1:
                result.check_returncode()
            # Worktrees share the repository config. Limit identity to this command.
            subprocess.check_call([*local, '-c', 'user.name=github-actions[bot]',
                                   '-c', 'user.email=41898282+github-actions[bot]@users.noreply.github.com',
                                   'commit', '-m', f'Update master CSV and {len(updated)} packs'])
            subprocess.check_call([*local, 'push', 'origin', 'HEAD:refs/heads/content-packs'])
        finally:
            subprocess.run([*git, 'worktree', 'remove', '--force', str(checkout)],
                           stderr=subprocess.DEVNULL, check=True)
