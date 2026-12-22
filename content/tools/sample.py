"""Stand-in text for building and testing the app before real Harari exists.

Every stand-in is a run of letters from one row of the Ethiopic alphabet, in order: ሀሁሂ, ለሉሊላ.
It is never a word. A pack made with this is marked as a sample, and the app says so on every screen.
"""
import re

import drafts

ROWS = [(ord(base), latin) for base, latin, _ in drafts.LETTERS]
VOWELS = [v[1] for v in drafts.VOWELS[:7]]


def letters(n):
    """The n-th stand-in, as (Ethiopic, Latin). The first 495 are all different."""
    n %= 495
    length = 3
    while n >= (8 - length) * 33:
        n -= (8 - length) * 33
        length += 1
    (base, consonant), start = ROWS[n % 33], n // 33
    forms = range(start, start + length)
    return "".join(chr(base + f) for f in forms), "".join(consonant + VOWELS[f] for f in forms)


class Sample:
    def __init__(self):
        self.known = {}

    def word(self, meaning):
        return letters(self.known.setdefault(meaning.lower(), len(self.known)))

    def fill(self, kind, row):
        """Put stand-ins into the empty Harari cells of a row."""
        if kind == "spelling": return False
        if kind == "letter":
            base, form = ord(row["family"]), int(row["form"])
            latin = dict(ROWS).get(base)
            if latin is None or ord(row["letter"]) != base + form - 1: return False
            row["sound"] = latin + VOWELS[form - 1]
        elif kind == "proverb":
            return False
        elif kind != "note":
            whole = kind in ("word", "verb_form")
            parts = [row["verb"] + row["tense"] + row["person"] if kind == "verb_form" else row["english"]] if whole else re.findall(r"[\w']+", row["english"])[:6]
            pairs = [self.word(p) for p in parts]
            row["harari_ethiopic"], row["harari_latin"] = (" ".join(p[i] for p in pairs) for i in (0, 1))
            if kind == "sentence": row["word_by_word"] = " | ".join(parts)
        row["reviewer"] = "sample"
        return True
