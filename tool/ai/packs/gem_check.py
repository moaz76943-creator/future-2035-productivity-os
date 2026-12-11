#!/usr/bin/env python3
"""Pre-ingest check for Gemini replies (lines `english|lang=word`, as fed to fill_lines.py).

Usage: python3 gem_check.py <lang> <in.txt> [--write]
Flags (never deletes anything by itself; --write drops only the flagged lines into <in>.clean):
  script   word not written in the language's own script (Latin leaks, mixed scripts, glued Latin letters)
  english  word equals the English concept (an untranslated copy)
  dup      the same word given to 2+ different concepts in the file (true synonyms are rare; later ones dropped)
  short    one-letter word in a script where that is almost never a real word
Run it before fill_lines.py. Then read the flagged list: a flag is a reason to look, not a verdict.
"""
import sys
import unicodedata

SCRIPT = {  # language -> unicode name prefixes of its script; None = Latin
    'my': ('MYANMAR',), 'km': ('KHMER',), 'am': ('ETHIOPIC',), 'ps': ('ARABIC',), 'ur': ('ARABIC',),
    'ka': ('GEORGIAN',), 'hy': ('ARMENIAN',), 'pa': ('GURMUKHI',), 'gu': ('GUJARATI',),
    'kn': ('KANNADA',), 'ml': ('MALAYALAM',), 'ta': ('TAMIL',), 'te': ('TELUGU',), 'ne': ('DEVANAGARI',),
    'mr': ('DEVANAGARI',), 'hi': ('DEVANAGARI',), 'si': ('SINHALA',), 'mn': ('CYRILLIC',),
    'ky': ('CYRILLIC',), 'kk': ('CYRILLIC',), 'uk': ('CYRILLIC',), 'mk': ('CYRILLIC',),
}


def script_ok(word, prefixes):
    for ch in word:
        if not ch.isalpha():
            continue  # marks, ZWJ, apostrophes, hyphens are fine
        if not unicodedata.name(ch, '').startswith(prefixes):
            return False
    return True


def main(argv):
    write = '--write' in argv
    argv = [a for a in argv if a != '--write']
    lang, path = argv[1], argv[2]
    pre = SCRIPT.get(lang)
    rows = []
    for line in open(path, encoding='utf-8'):
        line = line.rstrip('\n')
        if '|' not in line or '=' not in line:
            continue
        en, cell = line.split('|', 1)
        word = cell.split('=', 1)[1].strip()
        rows.append((line, en.strip(), word))
    owner = {}
    flags = {}
    for line, en, word in rows:
        why = []
        if pre and not script_ok(word, pre):
            why.append('script')
        if not pre and word.lower() == en.lower():
            why.append('english')
        if pre and len([c for c in word if c.isalpha()]) == 1 and lang not in ('ka', 'hy'):
            why.append('short')
        if word in owner:
            why.append('dup(%s)' % owner[word])
        else:
            owner[word] = en
        if why:
            flags[line] = (en, word, why)
    for line, (en, word, why) in flags.items():
        print('%-9s %-18s %s' % (','.join(why), en, word))
    print('%s: %d lines, %d flagged' % (lang, len(rows), len(flags)))
    if write:
        with open(path + '.clean', 'w', encoding='utf-8') as f:
            for line, en, word in rows:
                if line not in flags:
                    f.write(line + '\n')
        print('wrote', path + '.clean')


if __name__ == '__main__':
    main(sys.argv)
