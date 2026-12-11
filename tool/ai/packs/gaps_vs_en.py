"""English concepts a language still lacks (compared with English), with a flag when Arabic has no pivot for them either.

  python3 gaps_vs_en.py <root> <lang> [out.tsv]     rows: english<TAB>branch<TAB>has_arabic_pivot (1/0)
Concepts with pivot 1 are also in `wordindex.py plan`; with 0 the writer gives the Arabic word too (rows mode of freq_build.py).
Many are basic words the language already has without an English label: use freq_build.py --fresh so they are skipped, not duplicated.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import wordindex  # noqa: E402


def gaps(db, lang):
    q = ("SELECT DISTINCT en, branch, CASE WHEN en IN (SELECT en FROM words WHERE lang='ar' AND en!='') THEN 1 ELSE 0 END "
         "FROM words WHERE lang='en' AND en!='' AND en NOT IN (SELECT en FROM words WHERE lang=? AND en!='') ORDER BY branch, en")
    return db.execute(q, (lang,)).fetchall()


if __name__ == '__main__':
    rows = gaps(wordindex.connect(sys.argv[1]), sys.argv[2])
    text = ''.join(f'{e}\t{b}\t{p}\n' for e, b, p in rows)
    if len(sys.argv) > 3:
        open(sys.argv[3], 'w', encoding='utf-8').write(text)
        print(f'{len(rows)} English concepts without a {sys.argv[2]} word -> {sys.argv[3]}')
    else:
        print(text, end='')
