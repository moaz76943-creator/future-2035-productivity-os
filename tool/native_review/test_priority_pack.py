import unittest

import priority_pack as pp


class PriorityPackTest(unittest.TestCase):
    def test_every_question_maps_all_four_decisions(self):
        for cat, question in pp.QUESTIONS.items():
            if cat == "hand_nonlive_ipa_range_letters":
                continue  # owner/mechanical only, not a reviewer row
            for word in ("accept", "replace", "reject", "note"):
                self.assertIn(word, question, cat)

    def test_impact_orders_learner_surfaces(self):
        content = pp.impact("content_banned_term_hit", "words:W1", "x",
                            section="words")
        sentence = pp.impact("arb_identical_to_english", "notifTitle",
                             "A long English sentence {count} here ok")
        label = pp.impact("arb_identical_to_english", "homeTab", "Home")
        brand = pp.impact("arb_no_own_script", "appName", "Deep Focus")
        self.assertGreater(content, sentence)
        self.assertGreater(sentence, label)
        self.assertGreater(label, brand)

    def test_expected_periodic_counts_sum(self):
        self.assertEqual(pp.EXPECTED["arb_identical_to_english"], 719)
        self.assertEqual(sum(pp.EXPECTED.values()) - 719, 308)


if __name__ == "__main__":
    unittest.main()
