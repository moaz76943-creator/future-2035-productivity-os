"""Picks new English concept candidates by frequency (rank only; nothing is copied from the frequency list).

Usage: python3 freq_candidates.py <repo_root> <count> <out.txt> [skip]
Keeps single plain lowercase words that no hand CSV already has, passing rules.concept_problem.
Rejects are counted by reason so each batch can print a report.
"""
import collections
import csv
import glob
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hand  # noqa: E402
import wordindex  # noqa: E402
import rules  # noqa: E402

WORD = re.compile(r'^[a-z]{3,16}$')
# function words and forms that make poor stand-alone vocabulary cards
SKIP = set('''the and for are but not you all any can had her was one our out has his how its may new now old see two way who
did get him let put say she too use that this with have from they will would there their what about which when your said
them then than these those been were into some could other more also only over such after before where while very just
like even most much many each because being does done doing here made make well back through during should still both
yes yeah okay really going gonna wanna gotta ain lol dont didnt isnt wasnt cant wont'''.split())

# topics the project excludes that rules.py does not catch (politics, war, nationalities, law, money)
TOPIC = re.compile(r'^(govern\w*|politic\w*|president\w*|minister\w*|senat\w*|congress|election\w*|vote\w*|voter\w*|part(y|ies)|'
                   r'war\w*|army|armies|soldier\w*|militar\w*|troop\w*|weapon\w*|attack\w*|battle\w*|kill\w*|murder\w*|crime\w*|'
                   r'criminal\w*|prison\w*|police|court\w*|judge\w*|law\w*|legal|illegal|lawyer\w*|state(s)?|nation\w*|'
                   r'american|british|european|russian|chinese|german|french|japanese|indian|israeli?|arab\w*|muslim\w*|jewish|'
                   r'christian\w*|church\w*|god|gods|pray\w*|bible|islam\w*|money|cash|pay\w*|paid|price\w*|cost\w*|tax\w*|'
                   r'bank\w*|loan\w*|debt\w*|credit|insur\w*|invest\w*|stock\w*|profit\w*|econom\w*|financ\w*|dollar\w*|'
                   r'bet|bets|betting|gambl\w*|casino|drug\w*|alcohol|wine|beer|drunk|sex\w*|porn\w*|nude|naked|damn\w*|'
                   r'trump|obama|biden|united|republic\w*|democra\w*|terror\w*|bomb\w*|gun|guns|shoot\w*|death|dead|die|died|dies)$')


def inflected(w, vocab):
    """True for a plural / -ing / -ed / -ly form whose base word is also in the list (the base is the card)."""
    for suf in ('s', 'es', 'ed', 'd', 'ing', 'ly', 'er', 'est'):
        if w.endswith(suf) and len(w) - len(suf) >= 3:
            base = w[:-len(suf)]
            if base in vocab or base + 'e' in vocab or (len(base) > 3 and base[-1] == base[-2] and base[:-1] in vocab):
                return True
    return False


def existing_en(root):
    """English words already in the app: from the fast index when present, else by reading the CSVs."""
    if os.path.exists(wordindex.db_path(root)):
        db = wordindex.connect(root)
        return {r[0] for r in db.execute("SELECT DISTINCT en FROM words WHERE en!=''")}
    seen = set()
    for path in glob.glob(os.path.join(root, 'packs', 'hand', '*.csv')):
        with open(path, encoding='utf-8', newline='') as f:
            for r in csv.DictReader(f):
                seen.add((r.get('en') or '').strip().lower())
    return seen


def pick(root, count, skip=0, ranked=None):
    """Returns (words, rejected Counter). `ranked` is an iterable of words by rank (default: wordfreq)."""
    if ranked is None:
        import wordfreq
        ranked = wordfreq.top_n_list('en', 200000)
    ranked = list(ranked)
    vocab = set(ranked)
    have, out, rej = existing_en(root), [], collections.Counter()
    for w in ranked:
        if not WORD.match(w):
            rej['not a plain word'] += 1
        elif w in SKIP:
            rej['function word'] += 1
        elif TOPIC.match(w):
            rej['excluded topic'] += 1
        elif inflected(w, vocab):
            rej['inflected form'] += 1
        elif w in have:
            rej['already in the app'] += 1
        elif rules.concept_problem('x_' + w, {'en': w}):
            rej['blocked by content rules'] += 1
        else:
            if skip > 0:
                skip -= 1
                continue
            out.append(w)
            have.add(w)
            if len(out) >= count:
                break
    return out, rej


def main(argv):
    root, count, path = argv[1], int(argv[2]), argv[3]
    words, rej = pick(root, count, int(argv[4]) if len(argv) > 4 else 0)
    with open(path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(words) + '\n')
    print(f'picked {len(words)}; rejected: ' + ', '.join(f'{k}={v}' for k, v in rej.most_common()))


if __name__ == '__main__':
    main(sys.argv)
