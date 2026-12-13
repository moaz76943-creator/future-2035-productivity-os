"""hand_removals: cells listed in packs/hand/remove.csv are quarantined and never re-added."""
import os, sys, tempfile, unittest
sys.path.insert(0, os.path.dirname(__file__))
import purge, hand


class T(unittest.TestCase):
    def test_removals_keys(self):
        d = tempfile.mkdtemp(); os.makedirs(d + '/packs/hand')
        with open(d + '/packs/hand/remove.csv', 'w', encoding='utf-8') as stream:
            stream.write('lang,branch,en,reason\nsw,life.feelings,hopeful,x\n')
        self.assertEqual(purge.hand_removals(d), {'sw': {'life.feelings.' + hand.concept_id('hopeful')}})


if __name__ == '__main__':
    unittest.main()
