"""packs/STATS.md: one readable table of how many words every language has and how well they link."""
import datetime
import glob
import json
import os


def collect(root):
    en = {}
    try:
        with open(os.path.join(root, 'packs', 'en.json'), encoding='utf-8') as f:
            en = json.load(f).get('items', {})
    except (OSError, ValueError):
        pass
    # shared concepts = the English pack plus every branch.concept of the catalog (packs/concepts.json),
    # so hand-written words that link through the catalog are counted as shared too
    en = dict(en)
    try:
        with open(os.path.join(root, 'packs', 'concepts.json'), encoding='utf-8') as f:
            for branch, cids in json.load(f).items():
                if isinstance(cids, dict):
                    for cid in cids:
                        en.setdefault(f'{branch}.{cid}', None)
    except (OSError, ValueError):
        pass
    rows = []
    for f in sorted(glob.glob(os.path.join(root, 'packs', '*.json'))):
        code = os.path.basename(f)[:-5]
        try:
            with open(f, encoding='utf-8') as fh:
                p = json.load(fh)
        except (OSError, ValueError):
            continue
        if not isinstance(p, dict) or not isinstance(p.get('items'), dict) or code in ('concepts', 'media_manifest'):
            continue
        items = p['items']
        shared = sum(1 for k in items if k in en)
        listed = len(items) - shared
        bridged = sum(1 for k in items if k not in en and (k in (p.get('gloss') or {}) or k in (p.get('ar') or {})))
        qa = p.get('qa') if isinstance(p.get('qa'), dict) else {}
        rate = f"{100 * qa.get('flagged', 0) / qa['checked']:.1f}% of {qa['checked']}" if qa.get('checked') else '-'
        rows.append({'code': code, 'words': len(items), 'shared': shared, 'list': listed, 'qa': rate,
                     'gloss': len(p.get('gloss') or {}), 'bridged': bridged})
    return len(en), rows


def render(root):
    concepts, rows = collect(root)
    rows.sort(key=lambda r: (-r['words'], r['code']))
    total = sum(r['words'] for r in rows)
    lines = ['# Word packs status', '',
             f'Updated {datetime.datetime.now(datetime.timezone.utc):%Y-%m-%d %H:%M} UTC (written by the pack agent).', '',
             f'- shared concepts (English): **{concepts}**', f'- languages: **{len(rows)}**',
             f'- words in all packs: **{total}**', '',
             '| language | words | on shared concepts | list words | list words with a bridge (gloss or Arabic) | spot-check error rate |',
             '|---|---:|---:|---:|---:|---:|']
    lines += [f"| {r['code']} | {r['words']} | {r['shared']} | {r['list']} | {r['bridged']} | {r['qa']} |" for r in rows]
    return '\n'.join(lines) + '\n'


def write(root):
    path = os.path.join(root, 'packs', 'STATS.md')
    tmp = path + '.tmp'
    with open(tmp, 'w', encoding='utf-8') as f:
        f.write(render(root))
    os.replace(tmp, path)
