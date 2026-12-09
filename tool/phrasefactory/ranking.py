"""Ranking model (initial weights, to be validated on real data), near-duplicate detection, selection."""
import difflib
from collections import defaultdict

from schema import CEFR_TARGET, CATEGORIES, norm

WEIGHTS = {'frequency': .35, 'usefulness': .25, 'diversity': .15, 'education': .15, 'naturalness': .10}


def score(sig):
    """sig: dict of 0..1 signals. Missing signal = 0 (never invented). Frequency must come from evidence."""
    return round(sum(w * min(1.0, max(0.0, sig.get(k, 0.0))) for k, w in WEIGHTS.items()), 6)


def dedupe(records, threshold=0.92):
    """Mark near-duplicates (same normalised text or similarity >= threshold). Keeps the first-ranked."""
    kept, buckets, dups = [], defaultdict(list), []
    for r in records:
        n = norm(r['text'])
        hit = None
        for k in (len(n) - 2, len(n) - 1, len(n), len(n) + 1, len(n) + 2):
            for o, on in buckets.get(k, []):
                if on == n or difflib.SequenceMatcher(None, on, n).ratio() >= threshold:
                    hit = o
                    break
            if hit:
                break
        if hit:
            r['duplicate_of'] = hit['id']
            dups.append(r)
        else:
            buckets[len(n)].append((r, n))
            kept.append(r)
    return kept, dups


def select(records, total=1200, per_cat=None):
    """Take the best records by r['score'] honouring CEFR targets and ~equal categories.
    Returns (chosen, shortfall report). Never pads: if there are not enough good candidates the gap is reported."""
    per_cat = per_cat or total // len(CATEGORIES)
    scale = total / sum(CEFR_TARGET.values())
    need = {k: round(v * scale) for k, v in CEFR_TARGET.items()}
    pool = sorted(records, key=lambda r: -r.get('score', 0))
    chosen, c_lvl, c_cat = [], defaultdict(int), defaultdict(int)
    for r in pool:
        if c_lvl[r['cefr']] < need.get(r['cefr'], 0) and c_cat[r['category']] < per_cat + 15:
            chosen.append(r)
            c_lvl[r['cefr']] += 1
            c_cat[r['category']] += 1
    gap = {'total': max(0, total - len(chosen)),
           'cefr': {k: max(0, need[k] - c_lvl[k]) for k in need},
           'category': {k: max(0, per_cat - c_cat[k]) for k in CATEGORIES if c_cat[k] < per_cat}}
    return chosen, gap
