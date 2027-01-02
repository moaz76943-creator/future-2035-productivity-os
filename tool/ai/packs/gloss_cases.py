"""Offline pack integration cases re-exported from test_gloss."""
import os
import sys
import tempfile
import unittest


def scratch(case):
    work = tempfile.TemporaryDirectory()
    case.addCleanup(work.cleanup)
    return work.name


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
        agent = self.Fake(scratch(self), bad)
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
        self.src, self.root = scratch(self), scratch(self)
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
        import hand
        import json
        src = scratch(self)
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
        import hand
        pack = {'lang': 'ar', 'names': {}, 'items': {'a.b.have': 'قديم'}}


        directory = scratch(self)

        class Fake:
            src = directory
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
