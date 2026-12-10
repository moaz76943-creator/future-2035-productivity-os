"""One fast SQLite index of every word already in the packs, so agents never re-read the CSV/JSON files.

  python3 wordindex.py build  <root>                     rebuild build/wordindex.sqlite (a few seconds)
  python3 wordindex.py has    <root> <lang> <word>       exit 0 + where it is, exit 1 if absent
  python3 wordindex.py find   <root> <text> [lang]       prefix/substring search over words and English
  python3 wordindex.py new    <root> <lang> <file>       prints only the words of <file> (one per line) NOT yet in <lang>
  python3 wordindex.py gaps   <root> <lang> [limit]      English concepts that have no word in <lang>
  python3 wordindex.py stats  <root>                     words per language and source

Sources (read only, never written): packs/hand/*.csv, packs/built/*.json, packs/seed/*.csv, packs/candidates/*.csv.
The index is generated, git-ignored, and safe to delete. Nothing here touches user data or the app database.
"""
import csv
import glob
import json
import os
import re
import sqlite3
import sys
import unicodedata

ARTICLES = re.compile(r"^(der|die|das|ein|eine|el|la|los|las|un|una|le|les|l'|il|lo|gli|i|o|a|os|as|the|to|de|het|een|en|et)[ ']\s*", re.I)
SKIP_COLS = {'branch', 'en', 'ar', 'note', 'lang', 'id', 'lvl', 'pos', 'main', 'sub', 'target', 'pron'}


def norm(word):
    w = unicodedata.normalize('NFKC', str(word)).strip().lower()
    w = re.sub(r"[ً-ٟـ]", '', w)          # Arabic diacritics and tatweel
    w = ARTICLES.sub('', w)
    return re.sub(r'\s+', ' ', w.strip(" .,;:!?'\"()"))


def db_path(root):
    return os.path.join(root, 'build', 'wordindex.sqlite')


def _hand(root):
    for path in sorted(glob.glob(os.path.join(root, 'packs', 'hand', '*.csv'))):
        src = 'hand/' + os.path.basename(path)
        with open(path, encoding='utf-8', newline='') as f:
            for r in csv.DictReader(f):
                en, branch = (r.get('en') or '').strip(), r.get('branch') or ''
                if not en:
                    continue
                if (r.get('ar') or '').strip():
                    yield 'ar', r['ar'], en, branch, src
                yield 'en', en, en, branch, src
                for k, v in r.items():
                    if k and k not in SKIP_COLS and v and v.strip():
                        yield k, v, en, branch, src


def _built(root):
    for path in sorted(glob.glob(os.path.join(root, 'packs', 'built', '*.json'))):
        try:
            with open(path, encoding='utf-8') as f:
                d = json.load(f)
        except ValueError:
            continue
        lang, items = d.get('lang') or os.path.basename(path)[:-5], d.get('items')
        for it in items if isinstance(items, list) else []:
            if it.get('target'):
                yield lang, it['target'], '', f"{it.get('main', '')}.{it.get('sub', '')}", 'built/' + os.path.basename(path)
            if it.get('ar'):
                yield 'ar', it['ar'], '', f"{it.get('main', '')}.{it.get('sub', '')}", 'built/' + os.path.basename(path)


def _csv_lists(root, folder):
    for path in sorted(glob.glob(os.path.join(root, 'packs', folder, '*.csv'))):
        with open(path, encoding='utf-8', newline='') as f:
            for r in csv.DictReader(f):
                lang = r.get('lang') or os.path.basename(path)[:-4]
                if r.get('target'):
                    yield lang, r['target'], '', f"{r.get('main', '')}.{r.get('sub', '')}", f'{folder}/' + os.path.basename(path)


def build(root):
    path = db_path(root)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = path + '.tmp'
    if os.path.exists(tmp):
        os.remove(tmp)
    db = sqlite3.connect(tmp)
    db.execute('CREATE TABLE words(lang TEXT, word TEXT, norm TEXT, en TEXT, branch TEXT, src TEXT)')
    rows = [(lg, w.strip(), norm(w), en.lower(), br, src)
            for gen in (_hand(root), _built(root), _csv_lists(root, 'seed'), _csv_lists(root, 'candidates'))
            for lg, w, en, br, src in gen if w and w.strip()]
    db.executemany('INSERT INTO words VALUES (?,?,?,?,?,?)', rows)
    db.execute('CREATE INDEX i_lang_norm ON words(lang, norm)')
    db.execute('CREATE INDEX i_en ON words(en)')
    db.commit()
    db.close()
    os.replace(tmp, path)
    return len(rows)


def connect(root):
    if not os.path.exists(db_path(root)):
        build(root)
    return sqlite3.connect(db_path(root))


def has(db, lang, word):
    return db.execute('SELECT word, branch, src FROM words WHERE lang=? AND norm=? LIMIT 5', (lang, norm(word))).fetchall()


def new_words(db, lang, words):
    seen = {r[0] for r in db.execute('SELECT DISTINCT norm FROM words WHERE lang=?', (lang,))}
    return [w for w in words if w.strip() and norm(w) not in seen]


def find(db, text, lang=None):
    t = norm(text)
    q = 'SELECT lang, word, en, branch FROM words WHERE (norm LIKE ? OR en LIKE ?)' + (' AND lang=?' if lang else '') + ' LIMIT 30'
    return db.execute(q, (f'%{t}%', f'%{t}%') + ((lang,) if lang else ())).fetchall()


def gaps(db, lang, limit=50):
    q = ("SELECT DISTINCT en FROM words WHERE en!='' AND en NOT IN (SELECT en FROM words WHERE lang=? AND en!='') LIMIT ?")
    return [r[0] for r in db.execute(q, (lang, limit))]


def stats(db):
    return db.execute('SELECT lang, COUNT(DISTINCT norm), COUNT(*) FROM words GROUP BY lang ORDER BY 2 DESC').fetchall()


def main(argv):
    cmd, root = argv[1], argv[2]
    if cmd == 'build':
        print(f'indexed {build(root)} word rows -> {db_path(root)}')
        return 0
    db = connect(root)
    if cmd == 'has':
        hit = has(db, argv[3], argv[4])
        for h in hit:
            print(' | '.join(h))
        return 0 if hit else 1
    if cmd == 'find':
        for r in find(db, argv[3], argv[4] if len(argv) > 4 else None):
            print(' | '.join(r))
    elif cmd == 'new':
        with open(argv[4], encoding='utf-8') as f:
            print('\n'.join(new_words(db, argv[3], f.read().split('\n'))))
    elif cmd == 'gaps':
        print('\n'.join(gaps(db, argv[3], int(argv[4]) if len(argv) > 4 else 50)))
    elif cmd == 'stats':
        for lg, uniq, rows in stats(db):
            print(f'{lg:8s} unique={uniq:6d} rows={rows:6d}')
    return 0


if __name__ == '__main__':
    try:
        sys.exit(main(sys.argv))
    except BrokenPipeError:   # e.g. piped into head
        sys.exit(0)
