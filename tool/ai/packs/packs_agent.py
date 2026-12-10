#!/usr/bin/env python3
"""Builds the downloadable word packs, a little every hour, with two models agreeing.

    python3 tool/ai/packs/packs_agent.py --root <content checkout> --shard 0 --shards 4

Tree: catalog.json (Claude) -> concepts (English words per branch, shard 0 adds them)
-> packs/<lang>.json (one file per language, shard k handles languages i % shards == k,
so parallel jobs never write the same file). Every word passes rules.py, a worker
model and a critic from another provider; anything in doubt is left out. Work is only
added, never wiped: an existing word is removed only when two different critics both
call it wrong, and it is then redone on a later run. Progress is saved after every
branch, so a stop, a timeout or an empty quota loses nothing.
"""
import csv
import datetime
import glob
import json
import os
import random
import re
import signal
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.dirname(HERE))
import audit  # noqa: E402
import concepts  # noqa: E402
import gloss  # noqa: E402
import hand  # noqa: E402
import levels  # noqa: E402
import lists  # noqa: E402
import pick  # noqa: E402
import promote  # noqa: E402
import purge  # noqa: E402
import quality  # noqa: E402
import rules  # noqa: E402
import spotcheck  # noqa: E402
import stats  # noqa: E402
from router import NoModelAvailable, Router  # noqa: E402

FORBIDDEN = {'he', 'iw', 'syr'}
RULES = rules.POLICY


def load(path, default):
    try:
        return json.load(open(path, encoding='utf-8'))
    except (OSError, ValueError):
        return default


_BY_AR = {}


def norm_pack(pack, code):
    return levels.norm_pack(pack, code, _BY_AR)


def save(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = path + '.tmp'
    with open(tmp, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=1, sort_keys=True)
        f.write('\n')
    os.replace(tmp, path)  # atomic: a killed run never leaves a broken file


def as_json(text):
    try:
        out = json.loads(re.sub(r'^```(?:json)?|```$', '', text.strip(), flags=re.M))
    except ValueError:
        return None
    return out if isinstance(out, dict) else None


class Agent:
    def __init__(self, root, src, shard, shards, minutes, only=(), audit_only=False):
        self.root, self.src, self.shard, self.shards = root, src, shard, shards
        self.only = [c for c in only if c]
        self.audit_only = audit_only
        self.stop_at = time.time() + minutes * 60
        self.concept_until = time.time() + minutes * 60 * 0.45  # concepts never use more than 45%
        self.catalog = {k: v for k, v in load(os.path.join(HERE, 'catalog.json'), {}).items() if k[0] != '_'}
        self.concepts_path = os.path.join(root, 'packs', 'concepts.json')
        self.concepts = load(self.concepts_path, {})
        _BY_AR.clear()
        _BY_AR.update(levels.concept_index(load(os.path.join(root, 'packs', 'ar.json'), {}).get('items')))
        self.en_items = load(os.path.join(root, 'packs', 'en.json'), {}).get('items') or {}
        self.banned = purge.banned_keys(self.concepts, self.en_items)   # no longer allowed: removed everywhere
        self.shared = gloss.concept_keys(self.concepts, self.en_items)
        self.by_ar = _BY_AR
        self.router = Router(log=self.log)
        self.lines = []
        self.seeds = self.load_seeds()

    # ---- 0. the user's own word lists (packs/seed/*.csv) ---------------------------
    def load_seeds(self):
        """lang -> {(branch, arabic meaning): (word, pronunciation)} from the user's CSV files."""
        seeds = {}
        for f in sorted(glob.glob(os.path.join(self.root, 'packs', 'seed', '*.csv'))):
            with open(f, encoding='utf-8') as fh:
                for row in csv.DictReader(fh):
                    lang = {'zh-CN': 'zh', 'zh-TW': 'zh_Hant', 'pt-BR': 'pt'}.get(row.get('lang', ''), row.get('lang', ''))
                    key = f"{row.get('main', '')}.{row.get('sub', '')}"
                    ar, word = (row.get('ar') or '').strip(), (row.get('target') or '').strip()
                    if lang and ar and word:
                        seeds.setdefault(lang, {})[(key, ar)] = (word, (row.get('pron') or '').strip())
        return seeds

    def in_tree(self, key):
        cat, _, sub = key.partition('.')
        return sub in self.catalog.get(cat, {}).get('subs', {})

    def log(self, msg):
        print(msg, flush=True)
        # The log file keeps results ('-') and the first model failures ('  ...'), so a run
        # that produced nothing says why (cheap to review, capped).
        if msg.startswith('-') or (msg.startswith('  ') and len(self.lines) < 60):
            self.lines.append(msg.rstrip())

    def save_concepts(self):
        save(self.concepts_path, self.concepts)

    def clean(self, lang):
        """Certain defects of this language's pack go to packs/quarantine/ and are redone; words are
        normalized (NFC, Persian letters). Runs before any new work on the language."""
        code = lang['code']
        pack = self.load_pack(code)
        had_pron = 'pron' in load(self.pack_path(code), {})   # written pronunciation is never kept
        removed = purge.split_pack(pack['items'], self.banned | purge.hand_removals(self.src).get(code, set()))
        changed, gone, note = quality.clean_pack(pack, code, lang.get('script'), self.shared)
        gone = {**gone, **removed}
        changed = changed or had_pron or bool(removed)
        if note:
            self.log(f'- {code} audit: {note}')
        if changed:
            audit.write_quarantine(self.root, code, gone)
            self.save_pack(code, pack)
            self.log(f'- {code} audit: {len(gone)} defective words quarantined, spelling normalized')

    def pack_path(self, code):
        return os.path.join(self.root, 'packs', f'{code}.json')

    def load_pack(self, code):
        return norm_pack(load(self.pack_path(code), {'lang': code, 'names': {}, 'items': {}}), code)

    def save_pack(self, code, pack):
        save(self.pack_path(code), pack)

    def ledger(self, code, key, drafter, critic, kept, asked, dropped):
        """One JSON line per accepted batch (who wrote it, who reviewed it, every word), so a person can
        verify the work: python3 tool/ai/packs/ledger_check.py <content>/packs/ledger"""
        d = os.path.join(self.root, 'packs', 'ledger')
        os.makedirs(d, exist_ok=True)
        row = {'t': time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime()), 'lang': code, 'section': key,
               'drafter': drafter, 'critic': critic, 'asked': asked, 'dropped': dropped, 'words': kept}
        with open(os.path.join(d, time.strftime('%Y-%m-%d', time.gmtime()) + f'-s{self.shard}.jsonl'), 'a', encoding='utf-8') as f:
            f.write(json.dumps(row, ensure_ascii=False) + '\n')

    def time_left(self):
        return time.time() < self.stop_at

    def ask(self, system, prompt, avoid=None):
        if not self.time_left():
            raise NoModelAvailable('out of time for this run')
        text, label = self.router.ask(system, prompt, lambda t: None if as_json(t) is not None else 'not JSON',
                                      avoid=avoid)
        return as_json(text), label

    def critic(self, task, items, drafted_by):
        """Returns the set of flagged ids, or None when no other provider answered."""
        if not items:
            return set()
        system = ('You are a strict reviewer and assume the draft has mistakes. ' + task +
                  ' Answer JSON {"bad": ["id", ...]} (empty list if all are good).')
        try:
            out, self.last_critic = self.ask(system, json.dumps(items, ensure_ascii=False), avoid=drafted_by)
        except NoModelAvailable:
            if not drafted_by or '/' not in drafted_by:
                return None
            # No other provider answered: a different model of the same provider still
            # reviews independently (other providers were blocked or overloaded).
            try:
                out, self.last_critic = self.ask(system, json.dumps(items, ensure_ascii=False),
                                                 avoid='/' + drafted_by.split('/', 1)[1])
            except NoModelAvailable:
                return None
        bad = out.get('bad') if out else None
        return {str(b) for b in bad} if isinstance(bad, list) else None

    # ---- 2. translations ------------------------------------------------------------
    def languages(self):
        langs = [x for x in load(os.path.join(self.src, 'lib', 'l10n', 'languages.json'), [])
                 if not x.get('base') and x['code'] != 'en' and x['code'].lower().split('-')[0] not in FORBIDDEN]
        if self.only:  # explicit list: language k of the list goes to shard k % shards (never two writers)
            mine = [x for x in langs if x['code'] in self.only and self.only.index(x['code']) % self.shards == self.shard]
        else:
            mine = [x for i, x in enumerate(langs) if i % self.shards == self.shard]

        backlog = {}

        def todo(x):  # still below its cap, or list words still without meaning bridges
            pack = self.load_pack(x['code'])
            backlog[x['code']] = len(gloss.targets(pack, self.shared))
            return len(pack['items']) < levels.lang_cap(x['code'])['max_items'] or backlog[x['code']] > 0
        pool = (self.only or self.audit_only) and mine or [x for x in mine if todo(x)] or mine
        prio = levels.priority_langs()  # hub language (Hindi) is always handled first
        # hub first, then the languages with the most list words nobody can read yet (per 500)
        return sorted(pool, key=lambda x: (x['code'] not in prio, -(backlog.get(x['code'], 0) // 500), levels.lang_tier(x['code']),
                                          x['code'] not in self.seeds and x['code'] != 'ar', random.random()))

    def translate(self, lang, max_branches=16):
        code, name, script = lang['code'], lang['english'], lang.get('script', 'Latn')
        path = os.path.join(self.root, 'packs', f'{code}.json')
        pack = norm_pack(load(path, {'lang': code, 'names': {}, 'items': {}}), code)
        system = (f'You are a native {name} lexicographer. For each id give the word a native speaker '
                  f'naturally uses in everyday life for that English word in the sense of its note: not a '
                  f'literal or word-for-word translation, no explanation. Standard spelling in {script} '
                  f'script. Nouns singular; include the article or gender marker where learners need it '
                  f'(for example German der/die/das, French le/la). Verbs in dictionary form. ' + RULES +
                  ' If the usual word is rude, inappropriate or has a bad second meaning, give "". '
                  'Follow the conventions of this language (gender, articles, formality, regional '
                  'standard) rather than English ones. Never include written pronunciation '
                  'or romanization. '
                  'Answer JSON {"id": {"word": "..."}, ...}.' +
                  (f' Project rules for {name} (written in Arabic, follow them): {levels.lang_rules(code)}'
                   if levels.lang_rules(code) else ''))
        review = (f'You are a native {name} reviewer. Flag ids whose {name} word is wrong, unnatural, a '
                  f'literal calque, a different sense than the note, misspelled, not in {script} script, '
                  f'or rude or inappropriate in any common meaning. {RULES}')
        names = {}
        for cat, c in self.catalog.items():
            names[cat] = {'en': c['en'], 'note': 'title of a vocabulary topic'}
            for sub, title in c['subs'].items():
                names[f'{cat}.{sub}'] = {'en': title, 'note': f'title of a vocabulary list under {c["en"]}'}
        jobs = [('names', {k: v for k, v in names.items() if k not in pack['names']})]
        seed = self.seeds.get(code, {})
        cap = levels.lang_cap(code)
        if pack['items'] and levels.tag_pack(pack, code):
            save(path, pack)
        hand_done = pick.hand_keys(self.src, code)  # words we wrote by hand are never asked again
        for key in pick.branch_order(self.concepts, pack['items'], self.src):  # thinnest sections first
            if not self.in_tree(key) or len(pack['items']) >= cap['max_items']:
                continue
            have_b = sum(1 for k in pack['items'] if k.startswith(f'{key}.'))
            need = min(60, cap['per_branch'] - have_b, cap['max_items'] - len(pack['items']))
            if need <= 0:
                continue
            todo = {}
            for cid, w in pick.todo_for_branch(self.concepts, key, pack['items'], hand_done, need).items():
                todo[f'{key}.{cid}'] = {'en': w['en'], 'note': w.get('note') or w.get('ar', ''),
                                        'seed': (w['ar'], '') if code == 'ar' and w.get('ar') else seed.get((key, w.get('ar')))}
            if todo:
                jobs.append((key, todo))
        done = 0
        for key, todo in jobs:
            if not todo or done >= max_branches or not self.time_left():
                continue
            done += 1
            # The user's own lists first: they only need the critic's review, not a worker.
            draft, label = {}, 'seed/user'
            for k, t in todo.items():
                if t.get('seed') and not rules.term_problem(t['seed'][0], script, t['en']):
                    draft[k] = t['seed'][0]
            rest = {k: {'en': t['en'], 'note': t['note']} for k, t in todo.items() if k not in draft}
            if rest:
                out, label = self.ask(system, json.dumps(rest, ensure_ascii=False))
                for k, v in (out or {}).items():
                    say = ''
                    if isinstance(v, dict):
                        v, say = v.get('word', ''), str(v.get('pron') or '').strip()[:60]
                    if k in rest and isinstance(v, str) and v.strip():
                        v = quality.normalize(v, code, script)
                        if not rules.term_problem(v, script, rest[k]['en']) and not quality.word_problems(v, code, script)[0]:
                            draft[k] = v
                            if say and script != 'Latn':
                                todo[k]['seed'] = (draft[k], say)  # keeps the pronunciation
            bad = self.critic(review, {k: {'en': todo[k]['en'], 'note': todo[k]['note'], 'word': v}
                                       for k, v in draft.items()}, label)
            if bad is None:
                self.log(f'- {code} {key}: no independent critic, retried later')
                continue
            target = pack['names'] if key == 'names' else pack['items']
            kept = {k: v for k, v in draft.items() if k not in bad}
            if key != 'names':
                kept = quality.dedupe(kept, [w for k, w in pack['items'].items() if k.startswith(f'{key}.')])
                fresh = {k: {'en': todo[k]['en'], 'note': todo[k]['note'], 'word': v} for k, v in kept.items()
                         if not (todo[k].get('seed') and todo[k]['seed'][0] == v)}  # the user's own lists stay
                kept = {k: v for k, v in kept.items() if k not in quality.backcheck(self, name, fresh, label)}
            if quality.too_many_dropped(len(draft), len(kept)):
                self.log(f'- {code} {key}: batch not trusted ({len(draft) - len(kept)} of {len(draft)} dropped), redone later')
                continue
            target.update(kept)
            levels.tag_pack(pack, code)
            save(path, pack)
            self.log(f'- {code} {key}: +{len(kept)} of {len(todo)} (critic dropped {len(draft) - len(kept)})')
            if key != 'names' and kept:
                self.ledger(code, key, label, getattr(self, 'last_critic', ''), kept, len(todo), len(draft) - len(kept))
        if len(pack['items']) >= cap['max_items']:
            self.recheck(code, review, pack, path)

    def recheck(self, code, review, pack, path, sample=20):
        """Continuous improvement: two different critics must both flag a word to remove it."""
        if not self.time_left() or len(pack['items']) < sample:
            return
        keys = random.sample(sorted(pack['items']), sample)
        items = {}
        for k in keys:
            cat_sub, _, cid = k.rpartition('.')
            w = self.concepts.get(cat_sub, {}).get(cid)
            if w:
                items[k] = {'en': w['en'], 'note': w.get('note', ''), 'word': pack['items'][k]}
        first = self.critic(review, items, None)
        if not first:
            return
        second = self.critic(review, {k: items[k] for k in first if k in items}, self.last_critic)
        both = (first & second) if second else set()
        for k in both:
            pack['items'].pop(k, None)
        if both:
            save(path, pack)
            self.log(f'- {code} recheck: removed {len(both)} words both critics rejected (redone later)')

    def english(self):
        names = {}
        for cat, c in self.catalog.items():
            names[cat] = c['en']
            for sub, title in c['subs'].items():
                names[f'{cat}.{sub}'] = title
        items = {f'{k}.{cid}': w['en'] for k, ws in self.concepts.items() if self.in_tree(k) for cid, w in ws.items()}
        pron = {f'{k}.{cid}': self.seeds.get('en', {}).get((k, w.get('ar')), ('', ''))[1]
                for k, ws in self.concepts.items() if self.in_tree(k) for cid, w in ws.items()}
        emoji = {f'{cat}': c.get('emoji', '') for cat, c in self.catalog.items()}
        emoji.update({f'{k}.{cid}': w['emoji'] for k, ws in self.concepts.items() for cid, w in ws.items() if w.get('emoji')})
        # Phrases (packs/hand/phrases_*.csv, branch phrases.<section>) have no catalog topic, but English
        # must carry them: it is the pivot, the app language of many users and a language to learn.
        for r in hand.rows(self):
            if r['branch'].startswith('phrases.'):
                text = re.sub(r'\bi\b', 'I', r['en'].strip())
                items.setdefault(f"{r['branch']}.{hand.concept_id(r['en'])}", text[:1].upper() + text[1:])
        # English words that came from the user's own lists (v_en_..., not concepts) stay.
        kept = load(os.path.join(self.root, 'packs', 'en.json'), {}).get('items', {})
        items = {**{k: v for k, v in kept.items() if k not in items and k not in self.banned and isinstance(v, str)}, **items}
        en_pack = {'lang': 'en', 'names': names, 'items': items, 'emoji': emoji}
        levels.tag_pack(en_pack, 'en')
        save(os.path.join(self.root, 'packs', 'en.json'), en_pack)

    def run(self):
        # `timeout` ends a run with SIGTERM: leave through `finally` so the log and the models'
        # health are saved (before, a killed run left no trace at all).
        signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
        self.log(f'  shard {self.shard}/{self.shards} start, {len(self.router.providers)} providers')
        try:
            if self.shard == 0 and not self.audit_only:
                if purge.drop_concepts(self.concepts, self.banned):
                    save(self.concepts_path, self.concepts)
                concepts.import_seed(self)
                hand.import_concepts(self)
                concepts.fill(self)
                if time.time() < self.concept_until:
                    promote.run(self)
                self.english()
            langs = self.languages()
            if self.audit_only and self.shard == 0:  # packs of languages the app has no table for
                known = {x['code'] for x in load(os.path.join(self.src, 'lib', 'l10n', 'languages.json'), [])}
                extra = [os.path.basename(f)[:-5] for f in glob.glob(os.path.join(self.root, 'packs', '*.json'))]
                audit.run(self.root, self.src, fix=[c for c in extra if c not in known and c not in ('concepts', 'media_manifest')])
            for lang in langs:   # file-only: every language is audited each run, even if time runs out later
                self.clean(lang)
                if not self.audit_only:
                    hand.run(self, lang)   # hand-written words (packs/hand): no model, never skipped when models rest
            for lang in langs:
                if not self.time_left():
                    break
                if self.audit_only:
                    continue
                # A big pile of list words nobody can read yet comes first: more words are worth
                # less than making the existing ones usable in every app language.
                big = len(gloss.targets(self.load_pack(lang['code']), self.shared)) > 500
                if big:
                    gloss.run(self, lang, self.shared)
                self.translate(lang)
                if self.time_left():
                    lists.run(self, lang)   # the owner's own lists, reviewed
                if not big and self.time_left():
                    gloss.run(self, lang, self.shared)
                if self.time_left():
                    spotcheck.run(self, lang, self.en_items)
        except NoModelAvailable:
            self.log('- every model is resting; progress so far is saved')
        finally:
            if self.shard == 0:
                stats.write(self.root)
                with open(os.path.join(self.root, 'packs', 'AUDIT.md'), 'w', encoding='utf-8') as f:
                    f.write(audit.report(audit.run(self.root, self.src)))
            self.router.save()
            day = datetime.date.today().isoformat()
            log = os.path.join(self.root, 'packs', 'log', f'{day}-s{self.shard}.md')
            os.makedirs(os.path.dirname(log), exist_ok=True)
            with open(log, 'a', encoding='utf-8') as f:
                f.write(f'## {datetime.datetime.now(datetime.timezone.utc):%H:%M} shard {self.shard}\n' + '\n'.join(self.lines) + '\n\n')


def arg(name, default):
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default


if __name__ == '__main__':
    Agent(arg('--root', '.'), arg('--src', '.'), int(arg('--shard', '0')), int(arg('--shards', '1')),
          float(arg('--minutes', '30')), arg('--langs', '').replace(',', ' ').split(), '--audit-only' in sys.argv).run()
