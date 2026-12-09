#!/usr/bin/env python3
"""usage: cli.py registry | plan DB | report DB | claim DB OWNER"""
import json
import sys

import registry
from store import Store


def main(a):
    if not a:
        print(__doc__)
        return 2
    if a[0] == 'registry':
        print(json.dumps({'languages': registry.languages(),
                          'sources': [dict(zip(('id', 'name', 'class', 'note'), s)) | {'verified': s[0] in registry.SOURCES_VERIFIED}
                                      for s in registry.SOURCES]}, ensure_ascii=False, indent=1))
    elif a[0] == 'plan':
        s = Store(a[1]); s.plan([l[0] for l in registry.LANGS]); print('tasks', s.db.execute('SELECT COUNT(*) FROM tasks').fetchone()[0])
    elif a[0] == 'report':
        s = Store(a[1])
        for l in registry.LANGS:
            print(l[0], s.counts(l[0]), s.progress(l[0]))
    elif a[0] == 'claim':
        print(Store(a[1]).claim(a[2]))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
