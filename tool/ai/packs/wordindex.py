"""Fast SQLite index of every word already in the packs, kept fresh automatically.

  python3 wordindex.py build    <root>                      full rebuild (only needed if the file is damaged)
  python3 wordindex.py has      <root> <lang> <word>        exit 0 + where it is / exit 1 absent (accent-insensitive near match marked ~)
  python3 wordindex.py find     <root> <text> [lang]        substring search over words and English
  python3 wordindex.py new      <root> <lang> <file>        words of <file> (one per line) not yet in <lang>
  python3 wordindex.py plan     <root> <lang> [n] [out.tsv] concepts (English<TAB>Arabic) that <lang> still lacks: a ready fill-in template
  python3 wordindex.py coverage <root> [target]          every language: words, concepts, remaining to its own cap (or to [target])
  python3 wordindex.py stats    <root>                      unique words per language
  python3 wordindex.py sample   <root> <lang> [n] [seed]    random words for spot review
  python3 wordindex.py audit    <root> <lang> [limit]       runs the project word checks on every word of <lang>
  python3 wordindex.py dupes    <root> [lang]               same word under different concepts in one topic
  python3 wordindex.py real     <root> [lang...]            real pack size vs cap per language (content-packs), lowest % first
  python3 wordindex.py rules    <root> <lang>               that language's class, cap and specifics only (not the whole rules file)
  python3 wordindex.py held     <root>                      what the filters held in packs/held/*.csv (nothing is deleted)

The index (build/wordindex.sqlite) is generated and git-ignored. Every query first compares each source file's
size+mtime with the stored value and re-reads only the files that changed, so words added by any tool, by hand
or by `git pull` are searchable immediately at no token cost. Sources are read only; user data is never touched.
"""
import glob
import json
import os
import sqlite3
import sys

import wordindex_rows as wr
import wordindex_reports as rep

norm, fold = wr.norm, wr.fold


def db_path(root):
    return os.path.join(root, 'build', 'wordindex.sqlite')


def _sources(root):
    out = {}
    for pat in wr.PATTERNS:
        for p in glob.glob(os.path.join(root, pat)):
            st = os.stat(p)
            out[os.path.relpath(p, root)] = f'{st.st_size}:{st.st_mtime_ns}'
    return out


def _open(root):
    os.makedirs(os.path.dirname(db_path(root)), exist_ok=True)
    db = sqlite3.connect(db_path(root))
    db.executescript("""
        CREATE TABLE IF NOT EXISTS words(lang TEXT, word TEXT, norm TEXT, fold TEXT, en TEXT, pivot TEXT, branch TEXT, src TEXT);
        CREATE TABLE IF NOT EXISTS files(src TEXT PRIMARY KEY, sig TEXT);
        CREATE INDEX IF NOT EXISTS i_norm ON words(lang, norm);
        CREATE INDEX IF NOT EXISTS i_fold ON words(lang, fold);
        CREATE INDEX IF NOT EXISTS i_pivot ON words(lang, pivot);
        CREATE INDEX IF NOT EXISTS i_en ON words(en);
        CREATE INDEX IF NOT EXISTS i_src ON words(src);""")
    return db


def refresh(root, db):
    """Re-reads only new/changed sources and drops removed ones. Returns the number of files touched."""
    now, have = _sources(root), dict(db.execute('SELECT src, sig FROM files'))
    todo = [s for s, sig in now.items() if have.get(s) != sig]
    for s in list(have):
        if s not in now:
            todo.append(s)
    for s in todo:
        db.execute('DELETE FROM words WHERE src=?', (s,))
        db.execute('DELETE FROM files WHERE src=?', (s,))
        if s in now:
            db.executemany('INSERT INTO words VALUES (?,?,?,?,?,?,?,?)', wr.rows_of(root, s))
            db.execute('INSERT INTO files VALUES (?,?)', (s, now[s]))
    db.commit()
    return len(todo)


def connect(root):
    db = _open(root)
    refresh(root, db)
    return db


def build(root):
    if os.path.exists(db_path(root)):
        os.remove(db_path(root))
    db = _open(root)
    refresh(root, db)
    return db.execute('SELECT COUNT(*) FROM words').fetchone()[0]


def has(db, lang, word):
    exact = db.execute('SELECT word, branch, src FROM words WHERE lang=? AND norm=? LIMIT 5', (lang, norm(word))).fetchall()
    if exact:
        return exact
    near = db.execute('SELECT "~" || word, branch, src FROM words WHERE lang=? AND fold=? LIMIT 5', (lang, fold(word))).fetchall()
    return near


def new_words(db, lang, words):
    seen = {r[0] for r in db.execute('SELECT DISTINCT fold FROM words WHERE lang=?', (lang,))}
    return [w for w in words if w.strip() and fold(w) not in seen]


def find(db, text, lang=None):
    t = f'%{norm(text)}%'
    q = 'SELECT lang, word, en, branch FROM words WHERE (norm LIKE ? OR en LIKE ?)' + (' AND lang=?' if lang else '') + ' LIMIT 30'
    return db.execute(q, (t, t) + ((lang,) if lang else ())).fetchall()


def held_concepts(root, lang):
    """English concepts the filters held (packs/held/*.csv), for this language or for all: plan never proposes them again."""
    import csv
    out = set()
    for path in glob.glob(os.path.join(root, 'packs', 'held', '*.csv')):
        with open(path, encoding='utf-8', newline='') as f:
            for r in csv.DictReader(f):
                if r.get('kind') == 'concept' or r.get('lang') in (lang, '-'):
                    out.add((r.get('en') or '').strip().lower())
    out.discard('')
    return out


def plan(db, lang, n=100, skip=frozenset()):
    # The Arabic shown for a concept is its MOST COMMON Arabic word (ties: the smaller word). MIN(word) alone could pick a
    # misaligned old row, so writers/Gemini saw an Arabic gloss that did not match the English (Dec 2026 lesson).
    q = ("SELECT en, word, MIN(branch), COUNT(*) FROM words WHERE lang='ar' AND en!='' "
         "AND en NOT IN (SELECT en FROM words WHERE lang=?1 AND en!='') "
         "AND norm NOT IN (SELECT pivot FROM words WHERE lang=?1 AND pivot!='') GROUP BY en, word")
    best = {}
    for en, word, branch, cnt in db.execute(q, (lang,)):
        cur = best.get(en)
        if cur is None or cnt > cur[3] or (cnt == cur[3] and word < cur[1]):
            best[en] = (en, word, branch, cnt)
    rows = sorted(best.values(), key=lambda r: (r[2], r[0]))
    return [r[:3] for r in rows if r[0] not in skip][:n]


def main(argv):
    cmd, root = argv[1], argv[2]
    a = argv[3:]
    if cmd == 'build':
        print(f'indexed {build(root)} word rows -> {db_path(root)}')
        return 0
    db = connect(root)
    if cmd == 'has':
        hit = has(db, a[0], a[1])
        print('\n'.join(' | '.join(h) for h in hit))
        return 0 if hit else 1
    if cmd == 'find':
        print('\n'.join(' | '.join(r) for r in find(db, a[0], a[1] if len(a) > 1 else None)))
    elif cmd == 'new':
        with open(a[1], encoding='utf-8') as f:
            print('\n'.join(new_words(db, a[0], f.read().split('\n'))))
    elif cmd == 'plan':
        rows = plan(db, a[0], int(a[1]) if len(a) > 1 else 100, held_concepts(root, a[0]))
        text = '\n'.join(f'{en}\t{ar}\t{br}' for en, ar, br in rows)
        if len(a) > 2:
            open(a[2], 'w', encoding='utf-8').write(text + '\n')
            print(f'{len(rows)} concepts without a {a[0]} word -> {a[2]}')
        else:
            print(text)
    else:
        return rep.run(cmd, root, db, a)
    return 0


if __name__ == '__main__':
    try:
        sys.exit(main(sys.argv))
    except BrokenPipeError:
        sys.exit(0)
