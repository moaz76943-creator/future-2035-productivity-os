import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pick  # noqa: E402


class PickTest(unittest.TestCase):
    def test_hand_keys_and_order(self):
        src = tempfile.mkdtemp()
        os.makedirs(src + '/packs/hand')
        with open(src + '/packs/hand/core_9.csv', 'w', encoding='utf-8') as stream:
            stream.write('branch,en,pl\nhome.x,good morning,dzień dobry\nhome.x,hi,\n')
        self.assertEqual(pick.hand_keys(src, 'pl'), {'home.x.good_morning'})
        self.assertEqual(pick.hand_keys(src, 'de'), set())
        concepts = {'home.x': {'good_morning': {'en': 'good morning'}, 'cup': {'en': 'cup'},
                               'beer': {'en': 'beer'}, 'swim_suit': {'en': 'swimsuit'},
                               'gone': {'en': 'x', 'ar': 'خنزير'}, 'big_table': {'en': 'big table'}}}
        got = pick.todo_for_branch(concepts, 'home.x', {}, pick.hand_keys(src, 'pl'), 10)
        self.assertEqual(list(got), ['cup', 'big_table'])  # hand word, banned English and Arabic skipped; common first
        self.assertEqual(list(pick.todo_for_branch(concepts, 'home.x', {'home.x.cup': 'tasse'}, set(), 1)), ['big_table'])

    def test_thinnest_branch_first(self):
        concepts = {'a.rich': {'one': {'en': 'one'}}, 'b.poor': {'two': {'en': 'two'}}}
        order = pick.branch_order(concepts, {'a.rich.one': 'x', 'a.rich.more': 'y'}, tempfile.mkdtemp())
        self.assertEqual(order, ['b.poor', 'a.rich'])


if __name__ == '__main__':
    unittest.main()
