"""Check a filled-in workbook, or the blank template.

Usage: python3 content/tools/validate.py [workbook.xlsx] [--template]
--template also checks that every Harari cell is empty and that the CSV files match.
"""
import csv
import re
import sys
import unicodedata
from pathlib import Path

from openpyxl import load_workbook

from build_template import LISTS, OUT, PREFIX, SHEETS

ETHIOPIC = re.compile(r"[\u1200-\u139F\u2D80-\u2DDF\uAB01-\uAB2E]")


def check(path, template=False):
    wb = load_workbook(path)
    problems, seen, approved = [], set(), 0
    missing = [s for s in ["Read me", *SHEETS, "Lists"] if s not in wb.sheetnames]
    if missing: return [f"Missing sheets: {', '.join(missing)}"], 0, 0
    for name, cols in SHEETS.items():
        ws = wb[name]
        heads = [c.value for c in ws[1]]
        if heads != [c[0] for c in cols]:
            problems.append(f"{name}: the column headings have changed"); continue
        ruled = {str(r).rstrip("0123456789") for dv in ws.data_validations.dataValidation for rng in dv.sqref.ranges for r in [rng.coord.split(":")[0]]}
        table = []
        for n, values in enumerate(ws.iter_rows(min_row=2, values_only=True), 2):
            if not any(values): continue
            row = dict(zip(heads, ["" if v is None else str(v) for v in values]))
            table.append(list(row.values()))
            at = f"{name} row {n}"
            if not re.fullmatch(PREFIX[name] + r"\d{4}", row["id"]): problems.append(f"{at}: id “{row['id']}” is not valid")
            if row["id"] in seen: problems.append(f"{at}: id {row['id']} is used twice")
            seen.add(row["id"])
            for i, (h, kind, _, lst) in enumerate(cols):
                v = row[h]
                if kind == "d" and not v.strip(): problems.append(f"{at}: “{h}” is empty")
                if v != v.strip(): problems.append(f"{at}: “{h}” has a space at the start or end")
                if unicodedata.normalize("NFC", v) != v: problems.append(f"{at}: “{h}” is not in standard Unicode form (NFC)")
                if lst and v and v not in LISTS[lst]: problems.append(f"{at}: “{v}” is not in the list for “{h}”")
                if lst and n == 2 and not any(chr(65 + i) == r for r in ruled): problems.append(f"{name}: “{h}” has lost its dropdown")
                if (h.endswith("_ethiopic") or h == "amharic") and v and not ETHIOPIC.search(v): problems.append(f"{at}: “{h}” has no Ethiopic letters")
                if h == "harari_latin" and ETHIOPIC.search(v): problems.append(f"{at}: “harari_latin” contains Ethiopic letters")
                if h == "audio_file" and v and not re.fullmatch(r"[A-Z]\d{4}_[fm](_slow)?\.(wav|flac)", v): problems.append(f"{at}: audio file should look like W0001_f.wav")
                if template and kind in "ho" and v: problems.append(f"{at}: “{h}” must be empty in the template")
            if row.get("word_by_word") and len(row["word_by_word"].split("|")) != len(row["harari_ethiopic"].split()):
                problems.append(f"{at}: “word_by_word” needs one meaning for each Harari word, separated by |")
            if row["harari_status"] in ("reviewed", "approved"):
                approved += row["harari_status"] == "approved"
                if not row["reviewer"]: problems.append(f"{at}: {row['harari_status']} but no reviewer name")
                empty = [h for h, k, *_ in cols if k == "h" and h in ("harari_ethiopic", "harari_latin", "your_answer", "used_in_harari", "your_note") and not row[h]]
                if empty: problems.append(f"{at}: {row['harari_status']} but {', '.join(empty)} is empty")
        if template:
            with open(OUT / "csv" / f"{name.lower().replace(' ', '-')}.csv", encoding="utf-8-sig", newline="") as f:
                got = list(csv.reader(f))
            if got != [heads, *table]: problems.append(f"{name}: the CSV file does not match the workbook")
    return problems, len(seen), approved


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if a != "--template"]
    path = Path(args[0]) if args else OUT / "harari-content-template.xlsx"
    problems, total, approved = check(path, "--template" in sys.argv)
    for p in problems[:100]: print(p)
    print(f"{total} rows, {approved} approved, {len(problems)} problems")
    sys.exit(bool(problems))
