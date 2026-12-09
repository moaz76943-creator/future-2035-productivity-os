"""Concepts the owner's filter no longer allows (tax, banks, interest, ...) leave the shared list and every pack.
Nothing is lost: removed words are appended to packs/quarantine/<lang>.json."""
import rules


SCREEN_CAP = 0.03   # the unified screen flagging more than this share of the concepts means a rule is broken: apply none of it


def screen_keys(concepts):
    """Concepts the unified screen (haram / religious / rude / brand-or-person) catches, {key: category}.
    Quiet by design: it never raises, the caller quarantines the words and the build goes on."""
    out = {}
    for b, ws in concepts.items():
        for cid, c in ws.items():
            cat = rules.screen(c.get('en', '')) or rules.screen(c.get('note', ''))
            if cat:
                out[f'{b}.{cid}'] = cat
    total = sum(len(ws) for ws in concepts.values())
    return {} if total and len(out) > SCREEN_CAP * total else out


def banned_keys(concepts, en_items):
    keys = {f'{b}.{cid}' for b, ws in concepts.items() for cid, c in ws.items() if rules.concept_problem(cid, c, screened=False) == 'not allowed'}
    keys |= set(screen_keys(concepts))
    keys |= {k for k, txt in (en_items or {}).items() if isinstance(txt, str) and rules.BANNED.search(txt)}
    return keys


def drop_concepts(concepts, keys):
    n = 0
    for b, ws in concepts.items():
        for cid in [c for c in ws if f'{b}.{c}' in keys]:
            del ws[cid]
            n += 1
    return n


def split_pack(items, keys):
    """-> (removed words {key: word}); [items] is edited in place."""
    def text(v):
        return v if isinstance(v, str) else ' '.join(x for x in v.values() if isinstance(x, str)) if isinstance(v, dict) else ''
    bad = [k for k, v in items.items() if k in keys or rules.finance_term(text(v)) or rules.cell_screen(text(v))]
    return {k: items.pop(k) for k in bad}


def hand_removals(src):
    """packs/hand/remove.csv (lang,branch,en,reason): cells a review found wrong. -> {lang: {key}}.
    The words go to packs/quarantine like every other removal; nothing is lost."""
    import csv, glob, os
    from hand import concept_id
    out = {}
    for path in glob.glob(os.path.join(src, 'packs', 'hand', 'remove*.csv')):
        with open(path, encoding='utf-8', newline='') as f:
            for r in csv.DictReader(f):
                if r.get('lang') and r.get('branch') and r.get('en'):
                    out.setdefault(r['lang'], set()).add(f"{r['branch']}.{concept_id(r['en'])}")
    return out


def csv_hits(src):
    """Hand-written CSV cells (packs/hand/core_*.csv) the screen would reject: [(file, lang, en, cell, category)].
    The hand.run step skips them silently; this only reports, so the author never gets an error."""
    import csv, glob, os
    out = []
    for path in sorted(glob.glob(os.path.join(src, 'packs', 'hand', 'core_*.csv'))):
        with open(path, encoding='utf-8', newline='') as f:
            for r in csv.DictReader(f):
                for lang, cell in r.items():
                    if lang in ('branch', 'en') or not cell:
                        continue
                    cat = rules.cell_screen(cell) or rules.screen(r['en'])
                    if cat:
                        out.append((os.path.basename(path), lang, r['en'], cell, cat))
    return out


def report(packs, src):
    """Dry run of the whole screen on the packs directory: what a purge would quarantine and why (no file is changed)."""
    import glob, json, os
    concepts = json.load(open(os.path.join(packs, 'concepts.json'), encoding='utf-8'))
    en = {f'{b}.{cid}': c['en'] for b, ws in concepts.items() for cid, c in ws.items()}
    lines = []
    sk = screen_keys(concepts)
    for k, cat in sorted(sk.items()):
        lines.append(f'concept\t{cat}\t{en.get(k, k)}')
    for path in sorted(glob.glob(os.path.join(packs, '*.json'))):
        code = os.path.basename(path)[:-5]
        if code in ('concepts', 'en', 'media_manifest'):
            continue
        try:
            items = json.load(open(path, encoding='utf-8')).get('items', {})
        except Exception:
            continue
        for k, v in items.items():
            cat = rules.cell_screen(v) if isinstance(v, str) else None
            if k in sk:
                lines.append(f'cell\t{sk[k]}\t{code}\t{en.get(k, k)}\t{v}')
            elif cat:
                lines.append(f'cell\t{cat}\t{code}\t{en.get(k, k)}\t{v}')
    for f, lang, e, cell, cat in csv_hits(src):
        lines.append(f'csv\t{cat}\t{lang}\t{e}\t{cell}\t{f}')
    return lines


if __name__ == '__main__':
    import sys, collections
    if len(sys.argv) > 2 and sys.argv[1] == 'report':
        rows = report(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else '.')
        print('\n'.join(rows))
        c = collections.Counter((r.split('\t')[0], r.split('\t')[1]) for r in rows)
        print('SUMMARY', dict(c), file=sys.stderr)
