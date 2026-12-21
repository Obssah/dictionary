"""Create the blank workbook and matching CSV files.

Usage: python3 content/tools/build_template.py
This overwrites content/templates. Never run it on a copy that people have started to fill in.
"""
import csv
from pathlib import Path

from openpyxl import Workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter as L
from openpyxl.worksheet.datavalidation import DataValidation

import drafts as D

OUT = Path(__file__).resolve().parent.parent / "templates"
GRID = Border(*[Side(style="thin", color="DEDACF")] * 4)
HEAD, FILL, OPTIONAL, REVIEW = "00665C", "FDF0CF", "F5F2EB", "E5E8F8"

LISTS = {
    "status": ["draft", "reviewed", "approved"],
    "pos": ["noun", "verb", "adjective", "adverb", "number", "phrase", "particle", "conjunction", "preposition"],
    "gender": ["masculine", "feminine", "both", "none", "not sure"],
    "tone": ["neutral", "informal", "respectful", "religious"],
    "addressed": ["anyone", "a man", "a woman", "an elder", "a child", "a group"],
    "tense": ["present", "past", "command"],
    "used": ["yes", "no", "loanwords only", "not sure"],
    "agree": ["confirm", "change", "not used in Harari"],
    "unit": [u for u, _ in D.UNITS],
}
# Column kinds: d = already filled in, h = Harari to add, o = optional, r = review. (name, kind, width, list)
HARARI = [("harari_ethiopic", "h", 24, None), ("harari_latin", "h", 22, None)]
REV = [("harari_status", "r", 14, "status"), ("reviewer", "r", 18, None)]
TR = [("translation_status", "r", 17, "status")]
SHEETS = {
    "Latin spelling": [("id", "d", 9, None), ("kind", "d", 12, None), ("ethiopic", "d", 24, None), ("proposed_latin", "d", 18, None), ("sound", "d", 36, None),
                       ("your_answer", "h", 18, "agree"), ("correct_latin", "h", 16, None), ("example_word_ethiopic", "h", 24, None), ("example_meaning", "h", 22, None), ("notes", "o", 30, None)] + REV,
    "Words": [("id", "d", 9, None), ("unit", "d", 7, "unit"), ("topic", "d", 24, None), ("english", "d", 26, None), ("part_of_speech", "d", 15, "pos"), ("amharic", "d", 22, None), ("afaan_oromo", "d", 22, None)]
             + HARARI + [("harari_arabic", "o", 18, None), ("gender", "h", 13, "gender"), ("plural_ethiopic", "h", 20, None), ("verb_root", "o", 14, None), ("tone", "h", 13, "tone"), ("variants", "o", 22, None), ("notes", "o", 30, None), ("audio_file", "o", 20, None)] + TR + REV,
    "Sentences": [("id", "d", 9, None), ("unit", "d", 7, "unit"), ("english", "d", 34, None), ("addressed_to", "d", 13, "addressed"), ("amharic", "d", 34, None), ("afaan_oromo", "d", 34, None)]
                 + HARARI + [("word_by_word", "h", 34, None), ("literal_meaning", "o", 30, None), ("tone", "h", 13, "tone"), ("notes", "o", 30, None), ("audio_file", "o", 20, None)] + TR + REV,
    "Verb forms": [("id", "d", 9, None), ("verb", "d", 12, None), ("tense", "d", 11, "tense"), ("person", "d", 20, None), ("english", "d", 30, None)] + HARARI + [("notes", "o", 30, None), ("audio_file", "o", 20, None)] + REV,
    "Grammar": [("id", "d", 9, None), ("category", "d", 16, None), ("english", "d", 36, None)] + HARARI + [("word_by_word", "o", 30, None), ("notes", "o", 36, None), ("audio_file", "o", 20, None)] + REV,
    "Alphabet": [("id", "d", 9, None), ("letter", "d", 9, None), ("unicode", "d", 10, None), ("family", "d", 9, None), ("form", "d", 7, None),
                 ("used_in_harari", "h", 16, "used"), ("sound", "h", 16, None), ("example_word_ethiopic", "h", 24, None), ("example_meaning", "h", 22, None), ("audio_file", "o", 20, None)] + REV,
    "Dialogues": [("id", "d", 9, None), ("dialogue", "d", 26, None), ("line", "d", 7, None), ("speaker", "d", 9, None), ("english", "d", 40, None)] + HARARI + [("tone", "h", 13, "tone"), ("notes", "o", 30, None), ("audio_file", "o", 20, None)] + REV,
    "Culture notes": [("id", "d", 9, None), ("title", "d", 24, None), ("question_for_you", "d", 48, None), ("what_we_know", "d", 48, None), ("your_note", "h", 60, None), ("harari_words_to_teach", "o", 28, None), ("your_source", "h", 24, None)] + REV,
    "Proverbs": [("id", "d", 9, None), ("theme_idea", "d", 20, None)] + HARARI + [("literal_meaning", "h", 34, None), ("what_it_teaches", "h", 34, None), ("when_to_say_it", "o", 30, None), ("tone", "h", 13, "tone"), ("audio_file", "o", 20, None)] + REV,
}


def english(verb, tense, person):
    who = person.split(" (")[0]
    third = who in ("he", "she")
    if tense == "command":
        return ("be ready" if verb == "be" else verb) + "!"
    if verb == "be":
        word = {"I": ("am", "was"), "he": ("is", "was"), "she": ("is", "was")}.get(who, ("are", "were"))[tense == "past"]
        return f"{who} {word}"
    s, past = D.VERBS[verb][:2]
    return f"{who} {past if tense == 'past' else s if third else verb}"


def rows():
    units = dict(D.UNITS)
    data = {}
    data["Latin spelling"] = [["consonant", e, l, s] for e, l, s in D.LETTERS] + [["vowel or rule", e, l, s] for e, l, s in D.VOWELS]
    data["Words"] = [[u, units[u], *w.split("|")] for u, t in D.WORDS.items() for w in t.splitlines()]
    data["Sentences"] = [[u, *w.split("|")] for u, t in D.SENTENCES.items() for w in t.splitlines()]
    data["Verb forms"] = [["to " + v, t, p, english(v, t, p)] for v in D.VERBS for t in LISTS["tense"] for p in (D.COMMAND if t == "command" else D.PERSONS)]
    data["Grammar"] = [[c, e] for c, items in D.GRAMMAR.items() for e in items]
    letters = [(b, i + 1, chr(ord(b) + i)) for b, _, _ in D.LETTERS for i in range(7)] + [(r[0], n, c) for r in D.LABIAL for n, c in enumerate(r, 1)]
    data["Alphabet"] = [[c, f"U+{ord(c):04X}", b, n] for b, n, c in letters]
    data["Dialogues"] = [[t, n, "AB"[(n - 1) % 2], e] for t, lines in D.DIALOGUES.items() for n, e in enumerate(lines, 1)]
    data["Culture notes"] = [list(c) for c in D.CULTURE]
    data["Proverbs"] = [[p] for p in D.PROVERBS]
    return data


PREFIX = {"Latin spelling": "L", "Words": "W", "Sentences": "S", "Verb forms": "V", "Grammar": "G", "Alphabet": "A", "Dialogues": "D", "Culture notes": "C", "Proverbs": "P"}
README = [
    ("Harari content workbook", "title"),
    ("Thank you for sharing your language. Only native speakers fill in the Harari columns. Please do not use AI, machine translation or websites for them.", ""),
    ("", ""),
    ("Start here", "head"),
    ("1. Fill in the sheet “Latin spelling” first and agree it with the other reviewers. Every other sheet uses it.", ""),
    ("2. Then fill in Words for unit U01, followed by Sentences for U01. Finish one unit before starting the next.", ""),
    ("3. Leave a cell empty if you are not sure, and say why in “notes”. An empty cell is better than a guess.", ""),
    ("", ""),
    ("Colours", "head"),
    ("Yellow: please fill in", FILL), ("Grey: optional", OPTIONAL), ("Blue: for the reviewer", REVIEW), ("White: already filled in. Please do not change the id.", ""),
    ("", ""),
    ("Status", "head"),
    ("draft: written, nobody has checked it yet", ""), ("reviewed: a second native speaker has checked it", ""), ("approved: ready for learners. A reviewer name is required.", ""),
    ("", ""),
    ("Amharic and Afaan Oromo are drafts. A native reader must check them too. Please correct them freely.", ""),
    ("Full guide: HOW-TO-FILL.md, next to this file.", ""),
]


def build():
    wb = Workbook()
    ws = wb.active
    ws.title = "Read me"
    ws.column_dimensions["A"].width = 110
    for i, (text, style) in enumerate(README, 1):
        c = ws.cell(i, 1, text)
        c.alignment = Alignment(wrap_text=True, vertical="top")
        if style == "title": c.font = Font(name="Calibri", bold=True, size=20)
        elif style == "head": c.font = Font(name="Calibri", bold=True, size=13)
        elif style: c.fill = PatternFill("solid", fgColor=style)
    csv_dir = OUT / "csv"
    csv_dir.mkdir(parents=True, exist_ok=True)
    data = rows()
    lists = wb.create_sheet("Lists")
    refs = {}
    for i, (name, values) in enumerate(LISTS.items(), 1):
        lists.cell(1, i, name).font = Font(name="Calibri", bold=True)
        for r, v in enumerate(values, 2):
            lists.cell(r, i, v)
        lists.column_dimensions[L(i)].width = 18
        refs[name] = f"Lists!${L(i)}$2:${L(i)}${len(values) + 1}"
    for name, cols in SHEETS.items():
        ws = wb.create_sheet(name, len(wb.sheetnames) - 1)
        heads = [c[0] for c in cols]
        filled = []
        for n, row in enumerate(data[name], 1):
            cells = dict(zip([c[0] for c in cols if c[1] == "d"], [f"{PREFIX[name]}{n:04d}", *row], strict=True))
            for s in ("translation_status", "harari_status"):
                if s in heads: cells[s] = "draft"
            filled.append([cells.get(h, "") for h in heads])
        ws.append(heads)
        for row in filled:
            ws.append([v if v != "" else None for v in row])
        last = len(filled) + 1
        for i, (h, kind, width, lst) in enumerate(cols, 1):
            ws.column_dimensions[L(i)].width = width
            top = ws.cell(1, i)
            top.font, top.fill = Font(name="Calibri", bold=True, color="FFFFFF"), PatternFill("solid", fgColor=HEAD)
            top.alignment = Alignment(vertical="center")
            fill = {"h": FILL, "o": OPTIONAL, "r": REVIEW}.get(kind)
            ethiopic = "ethiopic" in h or h in ("amharic", "letter", "family")
            for r in range(2, last + 1):
                c = ws.cell(r, i)
                c.alignment = Alignment(wrap_text=True, vertical="top", readingOrder=2 if h == "harari_arabic" else 0)
                if kind != "d" and not (kind == "r" and h.endswith("_status")): c.number_format = "@"
                c.border = GRID
                if fill: c.fill = PatternFill("solid", fgColor=fill)
                if ethiopic: c.font = Font(name="Noto Sans Ethiopic", size=13)
            if lst:
                dv = DataValidation(type="list", formula1=refs[lst], allow_blank=True, showErrorMessage=True, errorTitle="Choose from the list", error="Please pick one of the values in the list.")
                ws.add_data_validation(dv)
                dv.add(f"{L(i)}2:{L(i)}{last + 500}")
        ws.row_dimensions[1].height = 24
        freeze = {"Words": "E2", "Sentences": "D2", "Verb forms": "F2", "Grammar": "D2", "Alphabet": "C2"}.get(name, "C2")
        ws.freeze_panes = freeze
        ws.auto_filter.ref = f"A1:{L(len(cols))}{last}"
        ws.sheet_properties.tabColor = HEAD
        with open(csv_dir / f"{name.lower().replace(' ', '-')}.csv", "w", encoding="utf-8-sig", newline="") as f:
            csv.writer(f).writerows([heads, *filled])
    wb.save(OUT / "harari-content-template.xlsx")
    print({k: len(v) for k, v in data.items()})


if __name__ == "__main__":
    build()
