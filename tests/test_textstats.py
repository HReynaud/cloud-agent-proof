import unittest

import textstats


class Words(unittest.TestCase):
    def test_words_are_lowercase_and_skip_punctuation(self):
        self.assertEqual(textstats.words("It's a Test, a test!"), ["it's", "a", "test", "a", "test"])

    def test_word_count(self):
        self.assertEqual(textstats.word_count("one two  three\n"), 3)
        self.assertEqual(textstats.word_count(""), 0)


class TopWords(unittest.TestCase):  # the proof's issue (deploy/prove.sh): they fail until the cloud-agent adds top_words
    def test_most_common_first(self):
        self.assertEqual(textstats.top_words("b a c b a b", 2), ["b", "a"])

    def test_ties_in_alphabetical_order(self):
        self.assertEqual(textstats.top_words("pear fig apple fig apple", 3), ["apple", "fig", "pear"])

    def test_counts_words_as_words_does(self):
        self.assertEqual(textstats.top_words("It's it's a", 1), ["it's"])

    def test_fewer_words_than_n(self):
        self.assertEqual(textstats.top_words("one", 5), ["one"])
        self.assertEqual(textstats.top_words("", 3), [])
