"""Concepts the owner's filter no longer allows (tax, banks, interest, ...) leave the shared list and every pack.
Nothing is lost: removed words are appended to packs/quarantine/<lang>.json."""
import rules


def banned_keys(concepts, en_items):
    keys = {f'{b}.{cid}' for b, ws in concepts.items() for cid, c in ws.items() if rules.concept_problem(cid, c) == 'not allowed'}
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
    bad = [k for k, v in items.items() if k in keys or rules.finance_term(text(v))]
    return {k: items.pop(k) for k in bad}
