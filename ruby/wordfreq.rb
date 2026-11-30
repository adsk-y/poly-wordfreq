# frozen_string_literal: true

require 'json'

# Independent Ruby implementation of the poly-wordfreq specification.
module Wordfreq
  def self.count_tokens(text)
    counts = Hash.new(0)
    text.scan(/[A-Za-z0-9]+/).each { |token| counts[token.downcase] += 1 }
    counts
  end

  def self.ranked(counts, top = 0)
    items = counts.sort_by { |word, count| [-count, word] }
    top.positive? ? items.first(top) : items
  end

  def self.format_text(counts, top = 0)
    ranked(counts, top).map { |word, count| "#{word}\t#{count}\n" }.join
  end

  def self.format_json(counts, top = 0)
    JSON.generate(ranked(counts, top)) + "\n"
  end
end

if $PROGRAM_NAME == __FILE__
  top = 0
  as_json = false
  paths = []
  args = ARGV.dup

  until args.empty?
    arg = args.shift
    case arg
    when '--json'
      as_json = true
    when '--top'
      value = args.shift
      if value.nil? || !/\A\d+\z/.match?(value)
        warn 'error: --top needs a non-negative integer'
        exit 2
      end
      top = value.to_i
    when '--help'
      puts 'usage: wordfreq.rb [--top N] [--json] [FILE ...]'
      exit 0
    else
      if arg.start_with?('-')
        warn "error: unknown option #{arg}"
        exit 2
      end
      paths << arg
    end
  end

  begin
    text = if paths.empty?
             $stdin.read
           else
             paths.map { |path| File.read(path, encoding: 'UTF-8') }.join
           end
  rescue StandardError => e
    warn "error: #{e.message}"
    exit 2
  end

  counts = Wordfreq.count_tokens(text)
  print(as_json ? Wordfreq.format_json(counts, top) : Wordfreq.format_text(counts, top))
end
