"""Word statistics for a text. Standard library only.

  python3 textstats.py < file.txt
"""
import re
import sys
from collections import Counter

WORD = re.compile(r"[a-z0-9']+")


def words(text: str) -> list[str]:
    return WORD.findall(text.lower())


def word_count(text: str) -> int:
    return len(words(text))


def top_words(text: str, n: int) -> list[str]:
    """The n most common words of text, most common first, ties in alphabetical order."""
    counts = Counter(words(text))
    ranked = sorted(counts, key=lambda w: (-counts[w], w))
    return ranked[:n]


if __name__ == "__main__":
    print(word_count(sys.stdin.read()))
