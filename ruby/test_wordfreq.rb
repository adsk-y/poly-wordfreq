# frozen_string_literal: true

require 'minitest/autorun'
require_relative 'wordfreq'

class WordfreqTest < Minitest::Test
  def test_simple_pins_exact_output
    counts = Wordfreq.count_tokens("Hello hello, WORLD! hello 42 42\n")
    assert_equal "hello\t3\n42\t2\nworld\t1\n", Wordfreq.format_text(counts)
    assert_equal "[[\"hello\",3],[\"42\",2],[\"world\",1]]\n", Wordfreq.format_json(counts)
  end

  def test_ties_are_sorted_alphabetically
    counts = Wordfreq.count_tokens("b a a c b c d\n")
    assert_equal "a\t2\nb\t2\nc\t2\nd\t1\n", Wordfreq.format_text(counts)
  end

  def test_non_ascii_bytes_are_separators
    counts = Wordfreq.count_tokens("café naïve 日本語 café\n")
    assert_equal "caf\t2\nna\t1\nve\t1\n", Wordfreq.format_text(counts)
  end

  def test_top_limit
    counts = Wordfreq.count_tokens("b a a c b c d\n")
    assert_equal "a\t2\nb\t2\n", Wordfreq.format_text(counts, 2)
    assert_equal "[[\"a\",2],[\"b\",2]]\n", Wordfreq.format_json(counts, 2)
  end

  def test_empty_input
    assert_equal '', Wordfreq.format_text(Wordfreq.count_tokens(''))
    assert_equal "[]\n", Wordfreq.format_json(Wordfreq.count_tokens(''))
  end
end
