#!/usr/bin/env python3
"""Count ASCII word tokens; the reference implementation of poly-wordfreq."""

from __future__ import annotations

import json
import re
import sys
from collections import Counter
from pathlib import Path

TOKEN_RE = re.compile(r"[A-Za-z0-9]+")


def count_tokens(text: str) -> Counter[str]:
    return Counter(match.group(0).lower() for match in TOKEN_RE.finditer(text))


def ranked(counts: Counter[str], top: int = 0) -> list[tuple[str, int]]:
    items = sorted(counts.items(), key=lambda item: (-item[1], item[0]))
    return items[:top] if top > 0 else items


def format_text(counts: Counter[str], top: int = 0) -> str:
    return "".join(f"{word}\t{count}\n" for word, count in ranked(counts, top))


def format_json(counts: Counter[str], top: int = 0) -> str:
    return json.dumps(ranked(counts, top), separators=(",", ":")) + "\n"


def read_text(paths: list[str]) -> str:
    if not paths:
        return sys.stdin.read()
    return "".join(Path(path).read_text(encoding="utf-8") for path in paths)


def main(argv: list[str] | None = None) -> int:
    args = list(sys.argv[1:] if argv is None else argv)
    top = 0
    as_json = False
    paths: list[str] = []

    index = 0
    while index < len(args):
        arg = args[index]
        if arg == "--json":
            as_json = True
        elif arg == "--top":
            index += 1
            if index >= len(args) or not args[index].isdigit():
                print("error: --top needs a non-negative integer", file=sys.stderr)
                return 2
            top = int(args[index])
        elif arg == "--help":
            print("usage: wordfreq.py [--top N] [--json] [FILE ...]")
            return 0
        elif arg.startswith("-"):
            print(f"error: unknown option {arg}", file=sys.stderr)
            return 2
        else:
            paths.append(arg)
        index += 1

    try:
        text = read_text(paths)
    except OSError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2

    counts = count_tokens(text)
    sys.stdout.write(format_json(counts, top) if as_json else format_text(counts, top))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
