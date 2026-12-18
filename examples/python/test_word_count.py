import unittest

from word_count import count_words


class WordCountTests(unittest.TestCase):
    def test_counts_words_without_distinguishing_case(self):
        self.assertEqual(count_words("Build test BUILD"), {"build": 2, "test": 1})

    def test_whitespace_contains_no_words(self):
        self.assertEqual(count_words(" \n\t"), {})
