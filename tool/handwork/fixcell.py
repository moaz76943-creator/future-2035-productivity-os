"""usage: python3 fixcell.py FILE LANG IDX 'new text' [IDX 'text' ...]  - patch cells (index-checked) in a phrasesNN_data.py"""
import re, sys
f, c = sys.argv[1], sys.argv[2]
s = open(f, encoding='utf-8').read()
m = re.search(r"(LANG\['%s'\] = \"\"\")(.*?)(\"\"\")" % c, s, re.S)
L = m.group(2).split('\n')
a = sys.argv[3:]
for i in range(0, len(a), 2):
    n = int(a[i]); assert L[n - 1][:3] == '%03d' % n; L[n - 1] = '%03d%s' % (n, (' ' + a[i + 1]) if a[i + 1] else '')
open(f, 'w', encoding='utf-8').write(s[:m.start(2)] + '\n'.join(L) + s[m.end(2):])
