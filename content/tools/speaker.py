"""One simple list for a Harari speaker: the words and sentences, and an empty place for the Harari.

Make it:           python3 content/tools/speaker.py make
Bring one back:    python3 content/tools/speaker.py apply FILE.xlsx --workbook ../harari-data/harari-content.xlsx

What comes back goes into the workbook as a draft. A reviewer still reads and approves every row there.
Nothing is changed while the file has a mistake in it, and Harari that is already in the workbook is never replaced.
"""
import argparse
import shutil
import sys
import tempfile
import zipfile
from pathlib import Path

from openpyxl import Workbook, load_workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils.exceptions import InvalidFileException
from openpyxl.worksheet.page import PageMargins

import validate
from drafts import UNITS
from validate import clean

ROOT = Path(__file__).resolve().parents[2]
TEMPLATE = ROOT / "content/templates/harari-content-template.xlsx"
OUT = ROOT / "content/speakers/harari-words.xlsx"
HEADS = ["id", "English", "Amharic", "Afaan Oromo", "Harari in ፊደል", "Harari in abc", "Comment"]
WIDTHS = [8, 34, 28, 28, 34, 34, 28]
ETHIOPIC, LATIN, COMMENT = 4, 5, 6
START = [
    ("Harari Dictionary: words to translate", True),
    ("Thank you for helping. We are making a free app that teaches Harari. It has no Harari in it yet. That comes from you.", False),
    ("", False),
    ("1. Go to the sheet “Words”. Write the Harari in the yellow cells, in ፊደል, in abc, or in both.", False),
    ("2. Write what you say at home. Everyday words are best.", False),
    ("3. Not sure? Leave it empty and go on. An empty cell is better than a guess.", False),
    ("4. Please do not use a computer translator, a website or a dictionary. We want your Harari.", False),
    ("5. Two ways to say it? Write the one you use most. Put the other in “Comment”, and who says it.", False),
    ("6. The English is what we mean. A computer wrote the Amharic and the Afaan Oromo, so they may be wrong.", False),
    ("7. You do not have to finish. The first 30 words already help. Then come the sentences.", False),
]


def said(row): return row["english"] + (f"\n(said to {row['addressed_to']})" if row.get("addressed_to", "anyone") != "anyone" else "")


def rows(workbook):
    book = load_workbook(workbook)
    return {s: [r for _, r, _ in validate.read(book[s], s)] for s in ("Words", "Sentences")}


def make(out=OUT, workbook=TEMPLATE):
    line, wrap = Border(*[Side(style="thin", color="DEDACF")] * 4), Alignment(wrap_text=True, vertical="center")
    wb = Workbook()
    ws = wb.active
    ws.title = "Start here"
    ws.column_dimensions["A"].width = 100
    for text, big in START: ws.append([text])
    for cell, (_, big) in zip(ws["A"], START): cell.alignment, cell.font = wrap, Font(size=18 if big else 13, bold=big)
    for sheet, found in rows(workbook).items():
        ws = wb.create_sheet(sheet)
        ws.append(HEADS)
        unit = None
        for r in found:
            if r["unit"] != unit:
                unit = r["unit"]
                ws.append([None, f"{int(unit[1:])}. {dict(UNITS)[unit]}"])
                for c in ws[ws.max_row][:len(HEADS)]: c.font, c.fill = Font(bold=True, size=13, color="00665C"), PatternFill("solid", fgColor="E3F1EE")
                ws.row_dimensions[ws.max_row].height = 24
            ws.append([r["id"], said(r), r["amharic"], r["afaan_oromo"]])
            ws.row_dimensions[ws.max_row].height = 26 if sheet == "Words" else 48
            for n, c in enumerate(ws[ws.max_row][:len(HEADS)] if ws.max_column >= len(HEADS) else [], 0):
                c.alignment, c.border, c.number_format, c.font = wrap, line, "@", Font(size=9 if n == 0 else 12, color="6B665A" if n == 0 else "1C1B17")
                if n in (ETHIOPIC, LATIN): c.fill = PatternFill("solid", fgColor="FDF0CF")
        for letter, width in zip("ABCDEFG", WIDTHS): ws.column_dimensions[letter].width = width
        for c in ws[1]: c.font, c.fill, c.alignment = Font(bold=True, color="FFFFFF", size=12), PatternFill("solid", fgColor="00665C"), wrap
        ws.freeze_panes = "C2"
        ws.page_setup.fitToWidth, ws.page_setup.fitToHeight = 1, 0
        ws.sheet_properties.pageSetUpPr.fitToPage, ws.print_title_rows = True, "1:1"
    for ws in wb: ws.page_setup.paperSize, ws.page_setup.orientation, ws.page_margins = 9, "landscape", PageMargins(0.4, 0.4, 0.4, 0.4)
    out.parent.mkdir(parents=True, exist_ok=True)
    wb.save(out)


def script(text): return "ethiopic" if any(validate.ETHIOPIC.match(c) for c in text) else "latin"


def apply(path, workbook):
    """Returns (rows filled in, what a person must read). Raises ValueError with every mistake, and then changes nothing."""
    # This repository is for everyone, and holds no Harari. See docs/decisions/0010.
    if Path(workbook).resolve().is_relative_to(ROOT): raise ValueError("Use the workbook in harari-data. No Harari belongs in this repository.")
    try: book = load_workbook(path)
    except (InvalidFileException, zipfile.BadZipFile): raise ValueError("This is not an Excel file. Open it, and save it as .xlsx.")
    problems, notes, new, known = [], [], {}, rows(workbook)
    for sheet, found in known.items():
        if sheet not in book.sheetnames: problems.append(f"The sheet “{sheet}” is missing, or has another name"); continue
        lines = book[sheet].iter_rows(values_only=True)
        heads = [clean(h).casefold() for h in next(lines, ())]
        if missing := [h for h in HEADS if h.casefold() not in heads]: problems.append(f"{sheet}: the column {', '.join(f'“{h}”' for h in missing)} is missing, or has another name"); continue
        at, by_id = [heads.index(h.casefold()) for h in HEADS], {r["id"]: r for r in found}
        for n, values in enumerate(lines, 2):
            key, english, _, _, ethiopic, latin, comment = (clean(values[i]) for i in at)
            where, row = f"{sheet} row {n} ({key})", by_id.get(key)
            if not (ethiopic or latin or comment): continue
            if not row: problems.append(f"{where}: {'this id is not in the workbook' if key else 'the id is gone, so nobody knows which word this is'}"); continue
            # If one column was sorted alone, every word would get the Harari of another.
            if english.split("\n")[0] != row["english"]: problems.append(f"{where}: the English is “{english}”, but {key} is “{row['english']}”"); continue
            for text in (values[at[ETHIOPIC]], values[at[LATIN]]):
                if text is not None and not isinstance(text, str): problems.append(f"{where}: “{text}” is a number or a date. Write the word itself")
            # Written in the other column: the letters say where it belongs.
            if ethiopic and not latin and script(ethiopic) == "latin": ethiopic, latin = "", ethiopic
            elif latin and not ethiopic and script(latin) == "ethiopic": ethiopic, latin = latin, ""
            elif ethiopic and latin and script(ethiopic) == "latin" and script(latin) == "ethiopic": ethiopic, latin = latin, ethiopic
            cells = {}
            for column, text in (("harari_ethiopic", ethiopic), ("harari_latin", latin)):
                if not text or text == row[column]: continue
                if row[column]: notes.append(f"{where}: the workbook already has “{row[column]}”, and this file says “{text}”. The workbook was not changed")
                else: cells[column] = text
            if comment and comment not in row["notes"]:
                notes.append(f"{where}, comment: {comment}")
                cells["notes"] = f"{row['notes']}; {comment}".strip("; ")
            if cells: new[key] = (sheet, cells)
    if problems: raise ValueError("\n".join(problems))
    if not new: return 0, notes
    target = load_workbook(workbook)
    for sheet in known:
        ws = target[sheet]
        heads = {c.value: c.column for c in ws[1]}
        for n in range(2, ws.max_row + 1):
            _, cells = new.get(ws.cell(n, heads["id"]).value, (None, {}))
            for column, text in cells.items(): ws.cell(n, heads[column]).value = text
            if cells.keys() - {"notes"}:
                status = ws.cell(n, heads["harari_status"])
                if status.value and clean(status.value) != "draft": notes.append(f"{sheet} row {n}: was “{status.value}”. It has new Harari, so it is a draft again")
                status.value = "draft"
    with tempfile.TemporaryDirectory() as folder:
        trial = Path(folder) / "trial.xlsx"
        target.save(trial)
        before = set(validate.check(workbook)[0])
        if worse := [p for p in validate.check(trial)[0] if p not in before]: raise ValueError("\n".join(worse))
        notes += [n for n in validate.look(trial) if "is not approved" not in n and "are not approved" not in n]
        shutil.copy(trial, workbook)
    return sum(bool(c.keys() - {"notes"}) for _, c in new.values()), notes


if __name__ == "__main__":
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("what", choices=["make", "apply"]); a.add_argument("file", nargs="?", type=Path); a.add_argument("--workbook", type=Path)
    o = a.parse_args()
    if o.what == "make": make(); print(f"The list is {OUT.relative_to(ROOT)}.")
    else:
        if not o.file or not o.workbook: a.error("say which file, and --workbook with the workbook in harari-data")
        try: count, notes = apply(o.file, o.workbook)
        except ValueError as e: sys.exit(f"Nothing was changed.\n{e}")
        print(f"{count} rows have Harari now, as drafts. A reviewer reads and approves them in the workbook.")
        if notes: print("\nPlease read:", *notes, sep="\n- ")
