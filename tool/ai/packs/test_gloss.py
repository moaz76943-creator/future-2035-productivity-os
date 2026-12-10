"""python3 -m unittest discover -s tool/ai/packs -p 'test_*.py'  (no network, no models)"""
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import concepts  # noqa: E402
import gloss  # noqa: E402
import levels  # noqa: E402
import promote  # noqa: E402
import quality  # noqa: E402
import stats  # noqa: E402


class FakeAgent:
    def __init__(self, pack, answer, bad=()):
        self.pack, self.answer, self.bad, self.lines, self.saved = pack, answer, set(bad), [], 0

    def pack_path(self, code):
        return code

    def load_pack(self, code):
        return self.pack

    def save_pack(self, code, pack):
        self.saved += 1

    def time_left(self):
        return True

    def ask(self, system, prompt, avoid=None):
        return self.answer, 'fake/model'

    def critic(self, task, items, drafted_by):
        return self.bad & set(items)

    def log(self, msg):
        self.lines.append(msg)


class CleanTests(unittest.TestCase):
    def test_accepts_good_entry(self):
        e = gloss.clean_entry({'en': 'Bike Lane', 'hi': 'साइकिल लेन', 'ar': 'مسار الدراجات'}, 'de')
        self.assertEqual(e, {'en': 'bike lane', 'hi': 'साइकिल लेन', 'ar': 'مسار الدراجات'})

    def test_rejects_romanized_or_wrong_script_hindi(self):
        self.assertEqual(gloss.clean_entry({'en': 'door', 'hi': 'darwaza', 'ar': 'باب'}, 'de'),
                         {'en': 'door', 'ar': 'باب'})
        self.assertEqual(gloss.clean_entry({'en': 'door', 'hi': 'दरवाज़ा (darwaza)'}, 'de'), {'en': 'door'})

    def test_needs_english(self):
        self.assertIsNone(gloss.clean_entry({'hi': 'दरवाज़ा', 'ar': 'باب'}, 'de'))

    def test_banned_english_meaning_is_dropped(self):
        self.assertIsNone(gloss.clean_entry({'en': 'wine', 'hi': 'शराब'}, 'de'))

    def test_too_long_or_digits_dropped(self):
        self.assertIsNone(gloss.clean_field('en', 'a very long explanation here', 'de'))
        self.assertIsNone(gloss.clean_field('en', 'room 5', 'de'))

    def test_own_language_is_skipped(self):
        e = gloss.clean_entry({'en': 'door', 'hi': 'दरवाज़ा', 'ar': 'باب'}, 'hi')
        self.assertNotIn('hi', e)


class RunTests(unittest.TestCase):
    def pack(self):
        return {'items': {'a.b.shared': 'x', 'v_de_1': 'der Radweg', 'v_de_2': 'die Ausfahrt'}, 'ar': {}}

    def test_targets_skip_shared_and_done(self):
        p = self.pack()
        p['gloss'] = {'v_de_2': {'en': 'exit'}}
        self.assertEqual(gloss.targets(p, {'a.b.shared'}), ['v_de_1'])

    def test_run_adds_gloss_and_arabic_bridge_and_respects_critic(self):
        p = self.pack()
        answer = {'v_de_1': {'en': 'bike lane', 'hi': 'साइकिल लेन', 'ar': 'مسار الدراجات'},
                  'v_de_2': {'en': 'exit', 'hi': 'निकास', 'ar': 'مخرج'}, 'unknown': {'en': 'x'}}
        ag = FakeAgent(p, answer, bad={'v_de_2'})
        n = gloss.run(ag, {'code': 'de', 'english': 'German', 'script': 'Latn'}, {'a.b.shared'})
        self.assertEqual(n, 1)
        self.assertEqual(list(p['gloss']), ['v_de_1'])
        self.assertEqual(p['ar']['v_de_1'], 'مسار الدراجات')
        self.assertEqual(ag.saved, 1)

    def test_no_critic_means_nothing_saved(self):
        class NoCritic(FakeAgent):
            def critic(self, *a):
                return None
        p = self.pack()
        ag = NoCritic(p, {'v_de_1': {'en': 'bike lane'}})
        self.assertEqual(gloss.run(ag, {'code': 'de', 'english': 'German'}, set()), 0)
        self.assertNotIn('v_de_1', p['gloss'])

    def test_orphan_gloss_removed(self):
        p = self.pack()
        p['gloss'] = {'gone': {'en': 'x'}}
        gloss.run(FakeAgent(p, {}), {'code': 'de', 'english': 'German'}, set())
        self.assertNotIn('gone', p['gloss'])


class ConfigTests(unittest.TestCase):
    def test_hindi_is_priority_with_a_class_a_cap(self):
        self.assertEqual(levels.priority_langs()[0], 'hi')
        self.assertIn('hi', levels.pivot_langs())
        self.assertGreaterEqual(levels.lang_cap('hi')['max_items'], levels.lang_cap('mn')['max_items'])
        self.assertEqual(levels.lang_cap('hi')['tier'], 1)


class QualityTests(unittest.TestCase):
    def test_same_meaning_text(self):
        self.assertTrue(quality.same_meaning_text('the door', 'door'))
        self.assertTrue(quality.same_meaning_text('To Run', 'run'))
        self.assertFalse(quality.same_meaning_text('river bank', 'bank'))
        self.assertFalse(quality.same_meaning_text('bank', 'river'))
        self.assertFalse(quality.same_meaning_text('', 'door'))

    def test_dedupe_keeps_first_and_existing(self):
        out = quality.dedupe({'a': 'Tisch', 'b': 'tisch', 'c': 'Stuhl', 'd': 'Lampe'}, ['lampe'])
        self.assertEqual(out, {'a': 'Tisch', 'c': 'Stuhl'})

    def test_batch_gate(self):
        self.assertFalse(quality.too_many_dropped(5, 0))      # tiny batches are not judged
        self.assertTrue(quality.too_many_dropped(20, 10))     # half dropped: not trusted
        self.assertFalse(quality.too_many_dropped(20, 16))

    def test_backcheck_drops_wrong_words_only_after_critic(self):
        class A(FakeAgent):
            def ask(self, system, prompt, avoid=None):
                return {'k1': 'door', 'k2': 'river bank'}, 'other/model'

            def critic(self, task, items, drafted_by):
                assert set(items) == {'k2'}  # only the mismatch is sent to the critic
                return {'k2'}
        items = {'k1': {'en': 'door', 'note': '', 'word': 'Tür'}, 'k2': {'en': 'bank', 'note': 'money', 'word': 'Ufer'}}
        self.assertEqual(quality.backcheck(A({}, {}), 'German', items, 'x/y'), {'k2'})

    def test_backcheck_is_silent_without_a_model(self):
        class A(FakeAgent):
            def ask(self, *a, **k):
                raise RuntimeError('none')
        self.assertEqual(quality.backcheck(A({}, {}), 'German', {'k': {'en': 'a', 'note': '', 'word': 'b'}}, None), set())


class PromoteStatsTests(unittest.TestCase):
    def _root(self, tmp):
        import json
        os.makedirs(os.path.join(tmp, 'packs'))
        for code, key in (('de', 'v_de_1'), ('ru', 'v_ru_1'), ('pl', 'v_pl_1'), ('sv', 'v_sv_1')):
            en = 'bike lane' if code != 'sv' else 'rare thing'
            with open(os.path.join(tmp, 'packs', f'{code}.json'), 'w', encoding='utf-8') as f:
                json.dump({'items': {f'transport.road.{key}': 'x'}, 'gloss': {f'transport.road.{key}': {'en': en, 'ar': 'مسار'}}}, f)
        with open(os.path.join(tmp, 'packs', 'en.json'), 'w', encoding='utf-8') as f:
            json.dump({'items': {'transport.road.car': 'car'}}, f)

    def test_candidates_need_three_languages(self):
        import tempfile
        with tempfile.TemporaryDirectory() as tmp:
            self._root(tmp)
            c = promote.candidates(tmp, {'car'}, lambda b: True)
            self.assertEqual([(b, e) for b, e, _ in c], [('transport.road', 'bike lane')])
            self.assertIn('ar: مسار', c[0][2])
            self.assertEqual(promote.candidates(tmp, {'bike lane'}, lambda b: True), [])

    def test_stats_counts_bridges(self):
        import tempfile
        with tempfile.TemporaryDirectory() as tmp:
            self._root(tmp)
            n, rows = stats.collect(tmp)
            de = [r for r in rows if r['code'] == 'de'][0]
            self.assertEqual((n, de['words'], de['shared'], de['list'], de['bridged']), (1, 1, 0, 1, 1))
            self.assertIn('| de | 1 |', stats.render(tmp))


class ConceptsTests(unittest.TestCase):
    def agent(self, answer, bad=()):
        import time

        class A(FakeAgent):
            catalog = {'home': {'en': 'Home', 'subs': {'kitchen': 'Kitchen'}}}
            concept_until = time.time() + 600
            seeds = {'en': {('home.kitchen', 'قدر'): ('pot', ''), ('home.kitchen', 'خمر'): ('wine', '')}}
            concepts_path = 'x'

            def __init__(self):
                super().__init__({}, answer, bad)
                self.concepts = {}
                self.concept_saves = 0

            def save_concepts(self):
                self.concept_saves += 1
        return A()

    def test_seed_import_applies_rules(self):
        ag = self.agent({})
        concepts.import_seed(ag)
        self.assertEqual(list(ag.concepts['home.kitchen']), ['pot'])  # 'wine' is refused by rules
        self.assertEqual(ag.concept_saves, 1)

    def test_fill_adds_reviewed_concepts_only(self):
        ans = {'items': [{'id': 'fridge', 'en': 'fridge', 'note': 'cold box', 'emoji': ''},
                         {'id': 'beer', 'en': 'beer', 'note': '', 'emoji': ''},
                         {'id': 'spoon', 'en': 'spoon', 'note': '', 'emoji': ''}]}
        ag = self.agent(ans, bad={'spoon'})
        concepts.fill(ag, max_branches=1)
        self.assertEqual(sorted(ag.concepts['home.kitchen']), ['fridge'])  # beer banned, spoon critic-dropped


class AuditTests(unittest.TestCase):
    def test_normalize_persian_letters_and_invisible_marks(self):
        self.assertEqual(quality.normalize('كتاب\u200b ي', 'fa', 'Arab'), 'کتاب ی')
        self.assertEqual(quality.normalize('می\u200cخواهم', 'fa', 'Arab'), 'می\u200cخواهم')   # ZWNJ stays
        self.assertEqual(quality.normalize('a\u200cb', 'de', 'Latn'), 'ab')
        self.assertEqual(quality.normalize('كتاب', 'ar', 'Arab'), 'كتاب')                       # Arabic keeps its letters

    def test_reduplication_is_allowed_only_in_reduplicating_languages(self):
        self.assertEqual(quality.word_problems('chuồn chuồn', 'vi', 'Latn')[0], [])
        self.assertEqual(quality.word_problems('luôn luôn', 'vi', 'Latn')[0], [])
        self.assertIn('repeated word (degenerate text)', quality.word_problems('chuồn chuồn chuồn', 'vi', 'Latn')[0])
        self.assertIn('repeated word (degenerate text)', quality.word_problems('новый новый', 'ru', 'Cyrl')[0])

    def test_word_problems(self):
        e, _ = quality.word_problems('новый новый новый', 'ru', 'Cyrl')
        self.assertIn('repeated word (degenerate text)', e)
        e, _ = quality.word_problems('लaundry', 'hi', 'Deva')
        self.assertTrue(e)
        e, w = quality.word_problems('कुर्सी', 'hi', 'Deva')
        self.assertEqual((e, w), ([], []))
        e, w = quality.word_problems('x' * 60, 'de', 'Latn', trusted=True)
        self.assertEqual(e, [])
        self.assertIn('longer than 48 characters', w)
        self.assertEqual(quality.word_problems('телина', 'ro', None)[0], [])   # no script table: no script check

    def test_audit_and_quarantine(self):
        pack = {'items': {'a.b.door': 'дверь', 'a.b.junk': 'новый новый', 'v_ru_1': 'Привет'}, 'levels': {'a.b.junk': 'A1'},
                'gloss': {'a.b.junk': {'en': 'x'}}, 'pron': {'a': 'b'}}
        res = quality.audit_pack(pack, 'ru', 'Cyrl', {'a.b.door', 'a.b.junk'})
        self.assertEqual([k for k, _ in res['errors']].count('a.b.junk'), 1)
        self.assertIn('pron', [k for k, _ in res['errors']])
        gone = quality.quarantine(pack, res['errors'])
        self.assertEqual(list(gone), ['a.b.junk'])
        self.assertNotIn('a.b.junk', pack['levels'])
        self.assertNotIn('a.b.junk', pack['gloss'])
        self.assertNotIn('pron', pack)

    def test_clean_pack_never_wipes_a_pack(self):
        pack = {'items': {f'a.b.w{i}': 'bad bad' for i in range(10)}}
        changed, gone, note = quality.clean_pack(pack, 'ru', 'Cyrl', {f'a.b.w{i}' for i in range(10)})
        self.assertEqual((len(pack['items']), gone), (10, {}))
        self.assertIn('not removed', note)

    def test_clean_pack_removes_a_few_and_normalizes(self):
        pack = {'items': {'a.b.k': 'كتاب', 'a.b.ok1': 'میز', 'a.b.ok2': 'در', 'a.b.ok3': 'پنجره', 'a.b.bad': 'door door door'}}
        changed, gone, _ = quality.clean_pack(pack, 'fa', 'Arab', set(pack['items']))
        self.assertTrue(changed)
        self.assertEqual(list(gone), ['a.b.bad'])
        self.assertEqual(pack['items']['a.b.k'], 'کتاب')

class SpotcheckTest(unittest.TestCase):
    class Fake:
        def __init__(self, root, bad):
            self.root, self.bad, self.pack, self.lines = root, bad, None, []

        def load_pack(self, code):
            return self.pack

        def save_pack(self, code, pack):
            self.pack = pack

        def critic(self, task, items, drafted_by):
            return None if self.bad is None else {k for k in self.bad if k in items}

        def log(self, line):
            self.lines.append(line)

    def make(self, bad):
        import tempfile
        agent = self.Fake(tempfile.mkdtemp(), bad)
        agent.pack = {'items': {f'a.b.w{i}': f'w{i}' for i in range(60)}, 'ar': {'a.b.w1': 'x'}}
        return agent

    def test_flagged_words_are_quarantined_and_rate_kept(self):
        import spotcheck
        agent = self.make({f'a.b.w{i}' for i in range(60)})
        n = spotcheck.run(agent, {'code': 'xx', 'english': 'Xish'}, {'a.b.w2': 'two'}, n=40)
        self.assertEqual(n, 40)
        self.assertEqual(len(agent.pack['items']), 20)
        self.assertEqual(agent.pack['qa'], {'checked': 40, 'flagged': 40})
        self.assertEqual(spotcheck.error_rate(agent.pack), 1.0)

    def test_no_critic_changes_nothing_and_small_packs_are_skipped(self):
        import spotcheck
        agent = self.make(None)
        self.assertIsNone(spotcheck.run(agent, {'code': 'xx', 'english': 'X'}, {}, n=40))
        self.assertEqual(len(agent.pack['items']), 60)
        agent.pack = {'items': {'a': 'b'}}
        self.assertEqual(spotcheck.run(agent, {'code': 'xx', 'english': 'X'}, {}, n=40), 0)

    def test_sample_carries_meanings(self):
        import spotcheck
        rows = spotcheck.sample({'items': {'a.b.k': 'kitab'}, 'ar': {'a.b.k': 'كتاب'}}, {'a.b.k': 'book'}, 5)
        self.assertEqual(rows['a.b.k'], {'word': 'kitab', 'en': 'book', 'ar': 'كتاب'})


class ListsTest(unittest.TestCase):
    def setUp(self):
        import csv
        import os
        import tempfile
        self.src, self.root = tempfile.mkdtemp(), tempfile.mkdtemp()
        os.makedirs(os.path.join(self.src, 'packs', 'candidates'))
        rows = [('xx_1', 'home', 'kitchen', 'ملعقة', 'kaşık'), ('xx_2', 'home', 'kitchen', 'شوكة', 'çatal'),
                ('xx_3', 'home', 'kitchen', 'سكين', 'bıçak'), ('xx_4', 'verbs', 'past', 'ذهب', 'gitti')]
        with open(os.path.join(self.src, 'packs', 'candidates', 'tr.csv'), 'w', encoding='utf-8', newline='') as f:
            w = csv.writer(f)
            w.writerow(['lang', 'id', 'lvl', 'pos', 'main', 'sub', 'ar', 'target'])
            for i, m, s, ar, word in rows:
                w.writerow(['tr', i, '1', 'n', m, s, ar, word])
        outer = self
        self.pack = {'lang': 'tr', 'names': {}, 'items': {'home.kitchen.spoon': 'kaşık'}}

        class Fake:
            src, root, lines = outer.src, outer.root, []
            by_ar = {'home.kitchen': {'شوكة': 'home.kitchen.fork'}}

            def load_pack(self, code):
                return outer.pack

            def save_pack(self, code, pack):
                outer.pack = pack

            def critic(self, task, items, by):
                return {'xx_3'}

            def time_left(self):
                return True

            def log(self, m):
                self.lines.append(m)
        self.agent = Fake()

    def test_reviewed_words_enter_duplicates_and_rejected_do_not(self):
        import lists
        n = lists.run(self.agent, {'code': 'tr', 'english': 'Turkish'})
        items = self.pack['items']
        self.assertEqual(n, 2)
        self.assertEqual(items['home.kitchen.fork'], 'çatal')       # became the shared concept
        self.assertEqual(items['verbs.past.xx_4'], 'gitti')          # the conjugation section
        self.assertNotIn('bıçak', items.values())                   # rejected by the reviewer
        self.assertEqual(list(items.values()).count('kaşık'), 1)    # the duplicate was not added
        self.assertEqual(self.pack['ar']['verbs.past.xx_4'], 'ذهب')
        self.assertEqual(lists.pending(self.agent, 'tr'), [])   # nothing is reviewed twice
        import os
        self.assertTrue(os.path.exists(os.path.join(self.root, 'packs', 'quarantine', 'tr.json')))

    def test_make_candidates_routes_tense_sentences_and_filters_padding(self):
        import make_candidates as mc
        self.assertEqual(mc.route({'main': 'study', 'sub': 'core_verbs', 'ar': 'يتعلم لغة جديدة ماضٍ جمع'}),
                         ('verbs', 'past', 'يتعلم لغة جديدة'))
        self.assertEqual(mc.route({'main': 'x', 'sub': 'verb_conjugation', 'ar': 'يشرح'}), ('study', 'verbs_daily', 'يشرح'))
        self.assertTrue(mc.leak('fa', 'من ہم'))
        self.assertTrue(mc.leak('ro', 'măr roșu dulce nou'))
        self.assertFalse(mc.leak('ro', 'măr roșu'))


class HandTest(unittest.TestCase):
    def test_hand_words_are_checked_and_merged(self):
        import os
        import tempfile
        import hand
        import json
        src = tempfile.mkdtemp()
        os.makedirs(os.path.join(src, 'packs', 'hand'))
        with open(os.path.join(src, 'packs', 'hand', 'hi.json'), 'w', encoding='utf-8') as f:
            json.dump({'a.b.one': 'एक', 'a.b.two': 'दो', 'a.b.dup': 'दो', 'a.b.latin': 'two', 'a.b.have': 'नया'}, f, ensure_ascii=False)
        pack = {'lang': 'hi', 'names': {}, 'items': {'a.b.have': 'पुराना'}}

        class Fake:
            lines = []

            def load_pack(self, code):
                return pack

            def save_pack(self, code, p):
                pass

            def log(self, m):
                self.lines.append(m)
        Fake.src = src
        n = hand.run(Fake(), {'code': 'hi', 'script': 'Deva'})
        self.assertEqual(n, 2)
        self.assertEqual(list(pack['items'].values()).count('दो'), 1)   # the duplicate text was skipped
        self.assertNotIn('a.b.latin', pack['items'])               # Latin letters in a Devanagari pack
        self.assertEqual(pack['items']['a.b.have'], 'पुराना')   # existing words are never replaced


class HandArabicTest(unittest.TestCase):
    def test_arabic_pack_takes_the_concepts_own_arabic_word(self):
        import tempfile
        import hand
        pack = {'lang': 'ar', 'names': {}, 'items': {'a.b.have': 'قديم'}}

        class Fake:
            src = tempfile.mkdtemp()
            concepts = {'a.b': {'have': {'en': 'x', 'ar': 'جديد'}, 'one': {'en': 'one', 'ar': 'واحد'},
                                'none': {'en': 'none', 'ar': ''}}}

            def load_pack(self, code):
                return pack

            def save_pack(self, code, p):
                pass

            def log(self, m):
                pass
        self.assertEqual(hand.run(Fake(), {'code': 'ar', 'script': 'Arab'}), 1)
        self.assertEqual(pack['items']['a.b.one'], 'واحد')
        self.assertEqual(pack['items']['a.b.have'], 'قديم')


class RouterThinkingTest(unittest.TestCase):
    def test_zero_thinking_budget_with_fallback(self):
        import io
        import urllib.error
        sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
        import router
        calls = []

        def fake_post(url, headers, body, timeout):
            calls.append(body['generationConfig'].get('thinkingConfig'))
            if 'old-model' in url and calls[-1]:
                raise urllib.error.HTTPError(url, 400, 'bad', {}, io.BytesIO(b'{}'))
            return {'candidates': [{'content': {'parts': [{'text': '{}'}]}}]}
        real, router._post = router._post, fake_post
        try:
            p = {'kind': 'gemini', 'url': 'https://x/{model}'}
            router._call(p, 'new-model', 'k', 's', 'p')
            router._call(p, 'old-model', 'k', 's', 'p')
            router._call(p, 'old-model', 'k', 's', 'p')
        finally:
            router._post = real
            router._THINKING_REQUIRED.clear()
        self.assertEqual(calls, [{'thinkingBudget': 0}, {'thinkingBudget': 0}, None, None])


if __name__ == '__main__':
    unittest.main()
