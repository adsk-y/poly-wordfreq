import unittest

from wordfreq import count_tokens, format_json, format_text, main


class WordfreqTests(unittest.TestCase):
    def test_simple_pins_exact_output(self):
        counts = count_tokens("Hello hello, WORLD! hello 42 42\n")
        self.assertEqual(format_text(counts), "hello\t3\n42\t2\nworld\t1\n")
        self.assertEqual(format_json(counts), '[["hello",3],["42",2],["world",1]]\n')

    def test_ties_are_sorted_alphabetically(self):
        counts = count_tokens("b a a c b c d\n")
        self.assertEqual(format_text(counts), "a\t2\nb\t2\nc\t2\nd\t1\n")

    def test_non_ascii_bytes_are_separators(self):
        counts = count_tokens("café naïve 日本語 café\n")
        self.assertEqual(format_text(counts), "caf\t2\nna\t1\nve\t1\n")

    def test_top_limit(self):
        counts = count_tokens("b a a c b c d\n")
        self.assertEqual(format_text(counts, 2), "a\t2\nb\t2\n")
        self.assertEqual(format_json(counts, 2), '[["a",2],["b",2]]\n')

    def test_empty_input(self):
        self.assertEqual(format_text(count_tokens("")), "")
        self.assertEqual(format_json(count_tokens("")), "[]\n")

    def test_cli_rejects_unknown_option(self):
        self.assertEqual(main(["--bogus"]), 2)


if __name__ == "__main__":
    unittest.main()
