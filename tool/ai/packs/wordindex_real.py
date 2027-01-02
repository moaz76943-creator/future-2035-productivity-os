"""Real pack sizes (branch content-packs) against each language's cap, cached so a status check costs ~nothing."""
import json
import os
import subprocess

import levels


def _git(root, *args):
    return subprocess.run(['git', '-C', root, *args], capture_output=True, timeout=120)


def real_counts(root, codes, ref='origin/content-packs'):
    """{code: number of words in the real pack or None}. Cached in build/real_counts.json per content-packs commit."""
    sha = _git(root, 'rev-parse', ref).stdout.decode().strip()
    path = os.path.join(root, 'build', 'real_counts.json')
    cache = {}
    try:
        with open(path, encoding='utf-8') as f:
            cache = json.load(f)
    except (OSError, ValueError):
        pass
    if sha and cache.get('sha') == sha and all(c in cache.get('counts', {}) for c in codes):
        return cache['counts']
    counts = {}
    for c in codes:
        r = _git(root, 'show', f'{ref}:packs/{c}.json')
        try:
            counts[c] = len(json.loads(r.stdout).get('items', {})) if r.returncode == 0 else None
        except ValueError:
            counts[c] = None
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8') as f:
        json.dump({'sha': sha, 'counts': counts}, f)
    return counts


def status_lines(root, only=None):
    codes = only or list(levels.cfg().get('languages', {}))
    counts = real_counts(root, codes)
    rows = []
    for c in codes:
        cap, n = levels.lang_cap(c)['max_items'], counts.get(c)
        rows.append((100 * n / cap if n else -1, c, levels.lang_class(c), n, cap))
    out = [f"{'lang':8s} {'cls':3s} {'real':>6s} {'cap':>6s} {'%':>5s}  left"]
    for pct, c, k, n, cap in sorted(rows):
        out.append(f"{c:8s} {k:3s} {'-' if n is None else n:>6} {cap:6d} {'-' if n is None else round(pct):>5}  {'-' if n is None else max(0, cap - n)}")
    return out
