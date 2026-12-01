"""Word statistics for a text. Standard library only.

  python3 textstats.py < file.txt
"""
import re
import sys

WORD = re.compile(r"[a-z0-9']+")


def words(text: str) -> list[str]:
    return WORD.findall(text.lower())


def word_count(text: str) -> int:
    return len(words(text))


if __name__ == "__main__":
    print(word_count(sys.stdin.read()))
