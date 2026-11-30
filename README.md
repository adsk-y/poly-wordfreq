# poly-wordfreq

One small tool, **four independent implementations**: Python, Ruby, Node.js and Rust.
All four read the same specification, the same fixtures, and must produce byte-identical
output. There are no third-party runtime dependencies in any language.

## Specification

- Tokens are maximal runs of ASCII letters and digits (`[A-Za-z0-9]+`). Every other byte,
  including all non-ASCII bytes, is a separator. Tokens are lowercased.
- Output is one `token<TAB>count` line per token, sorted by count descending, then by token
  ascending (ASCII byte order).
- `--top N` keeps only the first N lines (`0` means unlimited).
- `--json` prints a JSON array of `[token, count]` pairs **in the same sorted order**.
- Input comes from stdin, or from one or more files given as positional arguments.
- Bad options or unreadable files exit `2`; help exits `0`.

The fixtures live in `testdata/`. For example, `café` is deliberately tokenized as `caf`:
`é` is a separator, because the spec is ASCII-only.

## Run each implementation

```sh
printf 'Hello hello, WORLD!' | python3 python/wordfreq.py
printf 'Hello hello, WORLD!' | ruby ruby/wordfreq.rb
printf 'Hello hello, WORLD!' | node node/wordfreq.js
printf 'Hello hello, WORLD!' | (cd rust && cargo run --quiet)
```

`--top`, `--json` and file paths work the same way everywhere:

```sh
python3 python/wordfreq.py testdata/simple.txt --top 2 --json
```

## Tests

Each language pins the expected output in its own unit tests:

```sh
python3 -m unittest discover -s python -p 'test_*.py' -v
ruby ruby/test_wordfreq.rb
node --test node/wordfreq.test.js
cargo test --manifest-path rust/Cargo.toml
```

Then check that all four agree:

```sh
cargo build --release --manifest-path rust/Cargo.toml
sh scripts/check-parity.sh
```

The parity script uses the Python implementation as the reference and compares text, JSON
and `--top 2` output for every fixture against Ruby, Node.js and Rust. Python's own unit
tests pin the absolute expected values.

## Why four languages

This is a teaching/demo project about cross-language specifications: a shared behaviour
is written down once and verified against independent implementations, so a change in one
language cannot silently drift away from the others.

## License

MIT — see [LICENSE](LICENSE).
