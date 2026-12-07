#!/usr/bin/env python3
"""Read-only audit of every pack (use --fix LANG... to quarantine certain defects of those packs).

    python3 tool/ai/packs/audit.py --root <content checkout> --src <source checkout> [--fix hi ru]

Writes packs/AUDIT.md (counts and examples per language). With --fix, certain defects of the
named languages are moved to packs/quarantine/<lang>.json (nothing is lost; the agent redoes the
word later) and the Persian/Urdu letters are normalized.
"""
import glob
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import quality  # noqa: E402


def load(path, default):
    try:
        with open(path, encoding='utf-8') as f:
            return json.load(f)
    except (OSError, ValueError):
        return default


def write_quarantine(root, code, gone):
    """Appends quarantined words to packs/quarantine/<lang>.json (nothing is ever lost)."""
    if not gone:
        return
    path = os.path.join(root, 'packs', 'quarantine', f'{code}.json')
    old = load(path, {})
    old.update(gone)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8') as fh:
        json.dump(old, fh, ensure_ascii=False, indent=1, sort_keys=True)
        fh.write('\n')


def run(root, src, fix=()):
    scripts = {x['code']: x.get('script', 'Latn') for x in load(os.path.join(src, 'lib', 'l10n', 'languages.json'), [])}
    concepts = set(load(os.path.join(root, 'packs', 'en.json'), {}).get('items', {}))
    rows = []
    for f in sorted(glob.glob(os.path.join(root, 'packs', '*.json'))):
        code = os.path.basename(f)[:-5]
        pack = load(f, None)
        if code in ('concepts', 'media_manifest') or not isinstance(pack, dict) or not isinstance(pack.get('items'), dict):
            continue
        script = scripts.get(code)  # None: not an app language, script checks are skipped
        res = quality.audit_pack(pack, code, script, concepts)
        moved = 0
        if code in fix:
            changed, gone, _ = quality.clean_pack(pack, code, script, concepts)
            moved = len(gone)
            write_quarantine(root, code, gone)
            if changed:
                with open(f, 'w', encoding='utf-8') as fh:
                    json.dump(pack, fh, ensure_ascii=False, indent=1, sort_keys=True)
                    fh.write('\n')
        rows.append((code, len(pack['items']), res['errors'], res['warnings'], moved))
    return rows


def report(rows):
    lines = ['# Pack audit', '', 'Certain defects (errors) are quarantined and redone; warnings are only listed.', '',
             '| language | words | errors | warnings | example |', '|---|---:|---:|---:|---|']
    for code, n, errs, warns, _ in sorted(rows, key=lambda r: -len(r[2]) - len(r[3]) / 100):
        if not errs and not warns:
            continue
        ex = (errs or warns)[0]
        lines.append(f'| {code} | {n} | {len(errs)} | {len(warns)} | {ex[0]}: {ex[1]} |')
    return '\n'.join(lines) + '\n'


if __name__ == '__main__':
    a = sys.argv[1:]
    get = lambda n, d: a[a.index(n) + 1] if n in a else d  # noqa: E731
    fix = a[a.index('--fix') + 1:] if '--fix' in a else []
    root, src = get('--root', '.'), get('--src', '.')
    rows = run(root, src, fix)
    text = report(rows)
    with open(os.path.join(root, 'packs', 'AUDIT.md'), 'w', encoding='utf-8') as f:
        f.write(text)
    print(text[:3000])
