#!/bin/sh
# Compare all four implementations on the shared fixtures.
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
binary="$root/rust/target/release/wordfreq"

if [ ! -x "$binary" ]; then
  cargo build --quiet --release --manifest-path "$root/rust/Cargo.toml"
fi

run_impl() {
  impl=$1
  shift
  case "$impl" in
    python) python3 "$root/python/wordfreq.py" "$@" ;;
    ruby) ruby "$root/ruby/wordfreq.rb" "$@" ;;
    node) node "$root/node/wordfreq.js" "$@" ;;
    rust) "$binary" "$@" ;;
    *) echo "unknown implementation: $impl" >&2; exit 2 ;;
  esac
}

failed=0
checked=0

for fixture in "$root"/testdata/*.txt; do
  name=$(basename "$fixture")
  reference_text=$(run_impl python "$fixture")
  reference_json=$(run_impl python "$fixture" --json)
  reference_top=$(run_impl python "$fixture" --top 2)

  for impl in ruby node rust; do
    if [ "$(run_impl "$impl" "$fixture")" != "$reference_text" ]; then
      echo "text mismatch: $impl $name"
      failed=1
    fi
    if [ "$(run_impl "$impl" "$fixture" --json)" != "$reference_json" ]; then
      echo "json mismatch: $impl $name"
      failed=1
    fi
    if [ "$(run_impl "$impl" "$fixture" --top 2)" != "$reference_top" ]; then
      echo "--top mismatch: $impl $name"
      failed=1
    fi
    checked=$((checked + 3))
  done
done

if [ "$failed" -eq 0 ]; then
  echo "parity OK: $checked comparisons across 4 implementations"
fi
exit "$failed"
