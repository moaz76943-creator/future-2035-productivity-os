import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import freq_candidates as fc  # noqa: E402


class FreqCandidatesTest(unittest.TestCase):
    def test_skips_known_function_and_bad_words(self):
        src = tempfile.mkdtemp()
        os.makedirs(src + '/packs/hand')
        with open(src + '/packs/hand/a.csv', 'w', encoding='utf-8') as stream:
            stream.write('branch,en,ar\nhome.x,table,طاولة\n')
        ranked = ['the', 'table', 'chair', 'x1', 'Chair', 'window', 'chair']
        words, rej = fc.pick(src, 5, ranked=ranked)
        self.assertEqual(words, ['chair', 'window'])
        self.assertEqual(rej['already in the app'], 2)
        self.assertEqual(rej['function word'], 1)

    def test_topics_and_inflections(self):
        ranked = ['government', 'river', 'rivers', 'walk', 'walking', 'war', 'garden']
        words, rej = fc.pick(tempfile.mkdtemp(), 9, ranked=ranked)
        self.assertEqual(words, ['river', 'walk', 'garden'])
        self.assertEqual(rej['excluded topic'], 2)
        self.assertEqual(rej['inflected form'], 2)

    def test_skip_offset(self):
        words, _ = fc.pick(tempfile.mkdtemp(), 2, skip=1, ranked=['apple', 'river', 'cloud', 'stone'])
        self.assertEqual(words, ['river', 'cloud'])


if __name__ == '__main__':
    unittest.main()
