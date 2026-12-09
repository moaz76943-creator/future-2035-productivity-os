"""Durable SQLite store: phrase records, task queue with leases, receipts, checkpoints, release lock."""
import json
import os
import sqlite3
import time

from schema import NEXT


class Store:
    def __init__(self, path):
        self.path = path
        self.db = sqlite3.connect(path, timeout=30, isolation_level=None)
        self.db.executescript('''
        PRAGMA journal_mode=WAL;
        CREATE TABLE IF NOT EXISTS phrases(id TEXT PRIMARY KEY, lang TEXT, status TEXT, body TEXT);
        CREATE TABLE IF NOT EXISTS tasks(id TEXT PRIMARY KEY, lang TEXT, batch INTEGER, state TEXT,
          owner TEXT, lease_until REAL, attempts INTEGER DEFAULT 0, receipt TEXT);
        CREATE TABLE IF NOT EXISTS checkpoints(task TEXT PRIMARY KEY, data TEXT);
        CREATE INDEX IF NOT EXISTS ix_p ON phrases(lang, status);''')

    # --- records (idempotent; an approved/released record is never overwritten)
    def put(self, r):
        cur = self.db.execute('SELECT status FROM phrases WHERE id=?', (r['id'],)).fetchone()
        if cur and cur[0] in ('APPROVED', 'RELEASED'):
            return False
        self.db.execute('INSERT OR REPLACE INTO phrases VALUES(?,?,?,?)',
                        (r['id'], r['lang'], r['status'], json.dumps(r, ensure_ascii=False)))
        return True

    def records(self, lang, status=None):
        q, a = 'SELECT body FROM phrases WHERE lang=?', [lang]
        if status:
            q += ' AND status=?'
            a.append(status)
        return [json.loads(b) for (b,) in self.db.execute(q + ' ORDER BY id', a)]

    def counts(self, lang):
        return dict(self.db.execute('SELECT status,COUNT(*) FROM phrases WHERE lang=? GROUP BY status', (lang,)))

    # --- queue: 40 languages x 24 batches x 50 phrases
    def plan(self, langs, batches=24):
        for lang in langs:
            for b in range(batches):
                self.db.execute('INSERT OR IGNORE INTO tasks(id,lang,batch,state) VALUES(?,?,?,"todo")',
                                ('%s:%02d' % (lang, b), lang, b))

    def claim(self, owner, lease=600, now=None):
        now = now or time.time()
        self.db.execute('BEGIN IMMEDIATE')
        try:
            row = self.db.execute('SELECT id FROM tasks WHERE state="todo" OR (state="leased" AND lease_until<?) '
                                  'ORDER BY lang,batch LIMIT 1', (now,)).fetchone()
            if row:
                self.db.execute('UPDATE tasks SET state="leased",owner=?,lease_until=?,attempts=attempts+1 WHERE id=?',
                                (owner, now + lease, row[0]))
            self.db.execute('COMMIT')
        except Exception:
            self.db.execute('ROLLBACK')
            raise
        return row[0] if row else None

    def checkpoint(self, task, data):
        self.db.execute('INSERT OR REPLACE INTO checkpoints VALUES(?,?)', (task, json.dumps(data)))

    def resume(self, task):
        r = self.db.execute('SELECT data FROM checkpoints WHERE task=?', (task,)).fetchone()
        return json.loads(r[0]) if r else None

    def finish(self, task, owner, receipt, max_attempts=3):
        """Complete only if this owner still holds the lease (a stale worker cannot overwrite)."""
        cur = self.db.execute('UPDATE tasks SET state="done",receipt=? WHERE id=? AND owner=? AND state="leased"',
                              (receipt, task, owner))
        return cur.rowcount == 1

    def fail(self, task, owner, max_attempts=3):
        n = self.db.execute('SELECT attempts FROM tasks WHERE id=?', (task,)).fetchone()[0]
        state = 'dead' if n >= max_attempts else 'todo'
        self.db.execute('UPDATE tasks SET state=?,owner=NULL WHERE id=? AND owner=?', (state, task, owner))
        return state

    def progress(self, lang):
        return dict(self.db.execute('SELECT state,COUNT(*) FROM tasks WHERE lang=? GROUP BY state', (lang,)))


class ReleaseLock:
    """Single-writer protection for release files (O_EXCL lock file)."""
    def __init__(self, path):
        self.path = path

    def __enter__(self):
        try:
            self.fd = os.open(self.path, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
        except FileExistsError:
            raise RuntimeError('another release writer holds ' + self.path)
        return self

    def __exit__(self, *a):
        os.close(self.fd)
        os.unlink(self.path)
