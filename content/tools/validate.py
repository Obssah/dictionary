"""Check a filled-in workbook, or the blank template.

Usage: python3 content/tools/validate.py [workbook.xlsx] [--template]
It names problems, which stop a pack from being built, and things to look at, which do not.
--template also checks that every Harari cell is empty and that the CSV files match.
"""
import csv
import datetime
import re
import sys
import unicodedata
from collections import Counter
from pathlib import Path

from openpyxl import load_workbook

import drafts
from build_template import LISTS, OUT, PREFIX, SHEETS

BLANK = OUT / "harari-content-template.xlsx"
ETHIOPIC = re.compile(r"[\u1200-\u139F\u2D80-\u2DDF\uAB01-\uAB2E]")
# Never seen, and brought in by copying from web pages and chats. The two joiners have a use in Arabic script only.
UNSEEN = re.compile("[\u00ad\u200b\u200e\u200f\u202a-\u202e\u2060-\u2069\ufeff]")
JOINERS = re.compile("[\u200c\u200d]")
SCRIPTS = {"harari_latin": "LATIN", "correct_latin": "LATIN", "harari_arabic": "ARABIC"}
FORMS = ("harari_ethiopic", "harari_latin", "harari_arabic", "plural_ethiopic")


def script_of(column): return "ETHIOPIC" if column.endswith("_ethiopic") else SCRIPTS.get(column)


def clean(value, allowed=None):
    """The text of a cell without what nobody can see: odd spaces, hidden marks, letters in two parts. Capitals in a list do not matter."""
    text = "" if value is None else str(value)
    text = unicodedata.normalize("NFC", UNSEEN.sub("", text))
    if not re.search("[\u0600-\u08ff]", text): text = JOINERS.sub("", text)
    text = re.sub(r"[^\S\n]+", " ", re.sub(r"\r\n?|[\u2028\u2029\v\f]", "\n", text))
    text = re.sub(r" ?\n ?", "\n", text).strip()
    return next((v for v in LISTS[allowed] if v.casefold() == text.casefold()), text) if allowed else text


def read(sheet, name):
    """Every row with something in it, as (row number, {column: text}, {column: what the cell holds}). Columns that people added are left out."""
    cols, rows = SHEETS[name], sheet.iter_rows(values_only=True)
    next(rows)
    for n, values in enumerate(rows, 2):
        raw = dict(zip([c[0] for c in cols], values))
        row = {h: clean(raw.get(h), lst) for h, _, _, lst in cols}
        if any(row.values()): yield n, row, raw


def headings(sheet):
    found = [clean(v) for v in next(sheet.iter_rows(max_row=1, values_only=True), ())]
    while found and not found[-1]: found.pop()
    return found


def wrong_letters(column, text):
    """Letters of another script, such as a Russian “а” that looks like the Latin one."""
    script = script_of(column)
    # A modifier letter, such as ʿ, belongs to Latin spelling as well.
    ok = (script, "MODIFIER") if script == "LATIN" else (script,)
    return [c for c in text if c.isalpha() and not unicodedata.name(c, "").startswith(ok)]


def cell_problems(column, text, raw, english, one_word):
    """What a person must put right in one cell."""
    if isinstance(raw, (datetime.date, datetime.time)): yield "is a date. Write it as text"; return
    if text.startswith("="): yield "is a formula. Write the text itself"; return
    if re.fullmatch(r"#[A-Z/0]+[!?]?A?", text): yield f"holds an error of the spreadsheet: {text}"; return
    if column == "amharic" and not ETHIOPIC.search(text): yield "has no Ethiopic letters"
    if column in ("english", "amharic", "afaan_oromo", *FORMS) and "\n" in text: yield "has two lines. Write one form, and put others in “variants” or “notes”"
    if not (script := script_of(column)): return
    if script == "LATIN" and ETHIOPIC.search(text): yield "contains Ethiopic letters"
    elif script == "ETHIOPIC" and not ETHIOPIC.search(text): yield "has no Ethiopic letters"
    elif strange := wrong_letters(column, text): yield f"has a letter of another script: {' '.join(f'“{c}” ({unicodedata.name(c, "unknown").split()[0].capitalize()})' for c in dict.fromkeys(strange))}"
    elif not any(c.isalpha() for c in text): yield f"has no letters: “{text}”. Leave it empty if the answer is not known"
    if script == "ETHIOPIC" and "\u1361" in text: yield "has ፡ between words. The app needs spaces"
    if column in FORMS and (between := [c for c in ("/;,|፣፤،" if one_word else "/|") if c in text]) and not re.search("[/;,|]", english): yield f"has “{between[0]}”. Write one form, and put others in “variants” or “notes”"


def check(path, template=False):
    """Returns (problems, how many rows, how many approved)."""
    wb = load_workbook(path)
    problems, seen, approved = [], set(), 0
    missing = [s for s in ["Read me", *SHEETS, "Lists"] if s not in wb.sheetnames]
    if missing: return [f"Missing sheets: {', '.join(missing)}"], 0, 0
    first = template_rows()
    for name, cols in SHEETS.items():
        ws, heads = wb[name], [c[0] for c in cols]
        if headings(ws)[:len(heads)] != heads:
            problems.append(f"{name}: the column headings have changed"); continue
        table, above = [], []
        for n, row, raw in read(ws, name):
            table.append(["" if raw.get(h) is None else str(raw[h]) for h in heads])
            at = f"{name} row {n}"
            if not row["id"]: problems.append(f"{at}: has no id. Give it the next free one"); continue
            if not re.fullmatch(PREFIX[name] + r"\d{4}", row["id"]): problems.append(f"{at}: id “{row['id']}” is not valid")
            if row["id"] in seen: problems.append(f"{at}: id {row['id']} is used twice")
            seen.add(row["id"])
            for h, kind, _, lst in cols:
                v = row[h]
                if kind == "d" and not v: problems.append(f"{at}: “{h}” is empty")
                if not v: continue
                if lst and v not in LISTS[lst]: problems.append(f"{at}: “{v}” is not in the list for “{h}”")
                problems += [f"{at}: “{h}” {p}" for p in cell_problems(h, v, raw[h], row.get("english", ""), name == "Words")]
                if h == "audio_file":
                    if not re.fullmatch(r"[A-Z]\d{4}_[fm](_slow)?\.(wav|flac)", v): problems.append(f"{at}: audio file should look like W0001_f.wav")
                    elif v[:5] != row["id"]: problems.append(f"{at}: the audio file {v} belongs to another row")
                if template:
                    # The template is ours, so it has to be tidy itself. In other people's copies, clean() does it for them.
                    if str(raw[h]) != v: problems.append(f"{at}: “{h}” has a stray space or hidden letters")
                    if kind in "ho": problems.append(f"{at}: “{h}” must be empty in the template")
            if row.get("word_by_word") and len(row["word_by_word"].split("|")) != len(row["harari_ethiopic"].split()):
                problems.append(f"{at}: “word_by_word” needs one meaning for each Harari word, separated by |")
            if row["harari_status"] in ("reviewed", "approved"):
                approved += row["harari_status"] == "approved"
                if not row["reviewer"]: problems.append(f"{at}: {row['harari_status']} but no reviewer name")
                empty = [h for h, k, *_ in cols if k == "h" and h in ("harari_ethiopic", "harari_latin", "your_answer", "used_in_harari", "your_note") and not row[h]]
                if empty: problems.append(f"{at}: {row['harari_status']} but {', '.join(empty)} is empty")
            # Pulling the corner of a cell down copies it into every row below. Two alike may be right, so look() asks about those.
            if name in ("Words", "Sentences"):
                above = [*above[-2:], (row["harari_ethiopic"] or row["harari_latin"], row["english"])]
                if above[-1][0] and len(above) == 3 and len({h for h, _ in above}) == 1 and len({e for _, e in above}) == 3: problems.append(f"{at}: has the same Harari as the two rows above it. Was it copied down?")
        problems += moved(name, {r["id"]: r for _, r, _ in read(ws, name)}, first[name])
        if template:
            # A dropdown is only a help. Excel, Google Sheets and LibreOffice each keep it in their own way, so only the template is checked.
            ruled = {re.match("[A-Z]+", rng.coord)[0] for dv in ws.data_validations.dataValidation for rng in dv.sqref.ranges}
            problems += [f"{name}: “{h}” has lost its dropdown" for i, (h, _, _, lst) in enumerate(cols) if lst and chr(65 + i) not in ruled]
            with open(OUT / "csv" / f"{name.lower().replace(' ', '-')}.csv", encoding="utf-8-sig", newline="") as f:
                got = list(csv.reader(f))
            if got != [heads, *table]: problems.append(f"{name}: the CSV file does not match the workbook")
    return problems, len(seen), approved


def template_rows():
    """The blank workbook, as {sheet: {id: row}}."""
    wb = load_workbook(BLANK, read_only=True)
    return {name: {r["id"]: r for _, r, _ in read(wb[name], name)} for name in SHEETS}


def moved(name, rows, first):
    """When one column is sorted or pushed down by itself, every word gets the meaning of another. Then values stand at the ids of others."""
    problems = []
    for h, kind, _, lst in SHEETS[name]:
        if kind != "d" or lst or h == "id": continue
        home = Counter(r[h] for r in first.values())
        away = [i for i, r in rows.items() if i in first and r[h] and r[h] != first[i][h] and home[r[h]] == 1]
        if len(away) >= 3: problems.append(f"{name}: “{h}” of {len(away)} rows now stands at another id, first at {away[0]}. Was one column sorted or moved by itself? Go back to an older copy")
    return problems


def skeleton(text):
    """The first letter of a Latin spelling, without its marks."""
    letters = [c for c in unicodedata.normalize("NFD", text.casefold()) if c.isalpha() and "a" <= c <= "z"]
    return letters[0] if letters else ""


def few(ids, most=8):
    ids = list(ids)
    return ", ".join(ids[:most]) + (f" and {len(ids) - most} more" if len(ids) > most else "")


def look(path):
    """What may be right, but a person should look at. It does not stop a pack."""
    wb = load_workbook(path, read_only=True)
    if any(s not in wb.sheetnames for s in SHEETS): return []
    first, notes = template_rows(), []
    book = {name: {r["id"]: r for _, r, _ in read(wb[name], name) if r["id"]} for name in SHEETS}
    for name, cols in SHEETS.items():
        rows = book[name]
        if lost := [i for i in first[name] if i not in rows]: notes.append(f"{name}: {few(lost)} from the first workbook {'is' if len(lost) == 1 else 'are'} gone")
        if own := headings(wb[name])[len(cols):]: notes.append(f"{name}: the added column{'s' if len(own) > 1 else ''} {', '.join(f'“{h}”' for h in own if h)} will not be in the app")
        answers = [h for h, k, *_ in cols if k == "h"]
        if waits := [i for i, r in rows.items() if r["harari_status"] != "approved" and any(r[h] for h in answers)]: notes.append(f"{name}: {len(waits)} filled row{'s are' if len(waits) > 1 else ' is'} not approved, so the app will not have {'them' if len(waits) > 1 else 'it'}: {few(waits)}")
        if unread := [i for i, r in rows.items() if r["harari_status"] == "approved" and r.get("translation_status", "approved") != "approved"]: notes.append(f"{name}: the Amharic and Afaan Oromo of {len(unread)} approved row{'s' if len(unread) > 1 else ''} are not approved, so the app will not show them: {few(unread)}")
        for h, kind, *_ in cols:
            if kind != "d" or h == "id": continue
            changed = [i for i, r in rows.items() if i in first[name] and r[h] and r[h] != first[name][i][h]]
            if h in ("amharic", "afaan_oromo") and len(changed) > 3: notes.append(f"{name}: “{h}” was corrected in {len(changed)} rows"); continue
            notes += [f"{name} {i}: “{h}” was “{first[name][i][h]}” and is now “{rows[i][h]}”" for i in changed[:10]]
            if len(changed) > 10: notes.append(f"{name}: “{h}” was changed in {len(changed) - 10} more rows")
        for h in FORMS[:2]:
            unsure = [i for i, r in rows.items() if re.search("[?\u1367]", r.get(h, "")) and "?" not in r.get("english", "?")]
            if unsure: notes.append(f"{name}: “{h}” has a question mark, but the English has none. Is somebody not sure? {few(unsure)}")

    words, meanings = book["Words"], {}
    for i, r in words.items():
        if r["harari_ethiopic"]: meanings.setdefault(r["harari_ethiopic"], []).append(i)
    for form, ids in meanings.items():
        if len(ids) > 1: notes.append(f"Words: {form} is the Harari for {' and '.join(f'“{words[i]['english']}” ({i})' for i in ids[:4])}. Is that right?")

    # The sentences say what each word means. Do the words agree?
    known, other = {r["english"].casefold() for r in words.values()}, []
    for i, r in book["Sentences"].items():
        parts, meant = r["harari_ethiopic"].split(), [m.strip().casefold() for m in r["word_by_word"].split("|")]
        if len(parts) != len(meant): continue
        for part, meaning in zip(parts, meant):
            here = [words[w]["english"].casefold() for w in meanings.get(part.strip("?!.,፧።፣"), [])]
            if here and meaning in known and meaning not in here: other.append(f"{part} is “{meaning}” in {i}, but “{here[0]}” in Words")
    if other: notes += other[:5] + ([f"and {len(other) - 5} more like this. Did the Harari in Words move up or down a row?"] if len(other) > 5 else [])

    # The same word twice, in Ethiopic and in Latin. When one column has slipped, they no longer begin alike.
    sounds = {base: skeleton(latin) for base, latin, _ in drafts.LETTERS}
    for r in book["Latin spelling"].values():
        if r["your_answer"] == "change" and r["correct_latin"] and len(r["ethiopic"]) == 1: sounds[r["ethiopic"]] = skeleton(r["correct_latin"])
    for name in SHEETS:
        pairs = {i: (r["harari_ethiopic"], r["harari_latin"]) for i, r in book[name].items() if r.get("harari_ethiopic") and r.get("harari_latin")}
        unlike = []
        for i, (ethiopic, latin) in pairs.items():
            letter = next((c for c in ethiopic if ETHIOPIC.match(c)), None)
            begins = sounds.get(chr(0x1200 + (ord(letter) - 0x1200) // 8 * 8)) if letter and ord(letter) < 0x1380 else None
            if begins and begins != "a" and skeleton(latin) != begins: unlike.append(i)
        if unlike: notes.append(f"{name}: the Ethiopic and the Latin begin with different sounds in {len(unlike)} of {len(pairs)} rows: {few(unlike)}." + (" Did one of the two columns move up or down?" if len(unlike) > 5 and len(unlike) * 3 > len(pairs) else ""))
    if wrong := [r["id"] for r in book["Alphabet"].values() if r["example_word_ethiopic"] and r["letter"] not in r["example_word_ethiopic"]]:
        notes.append(f"Alphabet: the example word does not have the letter in it: {few(wrong)}")
    return notes


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if a != "--template"]
    path = Path(args[0]) if args else BLANK
    problems, total, approved = check(path, "--template" in sys.argv)
    notes = look(path)
    if notes: print("\n".join(["Please look at these. They may be right:", *(f"  {n}" for n in notes[:60]), ""]))
    for p in problems[:100]: print(p)
    if len(problems) > 100: print(f"and {len(problems) - 100} more")
    print(f"{total} rows, {approved} approved, {len(problems)} problems, {len(notes)} to look at")
    sys.exit(bool(problems))
