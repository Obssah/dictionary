"""Sheets for the native readers of Amharic and Afaan Oromo, and the way back into the app.

Make the sheets:   python3 content/tools/readers.py make [--workbook harari-content.xlsx]
Bring one back:    python3 content/tools/readers.py apply content/readers/amharic.xlsx [--workbook harari-content.xlsx]
                   then: cd app && flutter gen-l10n && flutter test

A reader writes only where the draft is wrong. Nothing is changed while the file has a mistake in it.
"""
import argparse
import datetime
import html
import json
import re
import sys
import unicodedata
from collections import namedtuple
from pathlib import Path

from openpyxl import Workbook, load_workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.worksheet.datavalidation import DataValidation

ROOT = Path(__file__).resolve().parents[2]
TEMPLATE = ROOT / "content/templates/harari-content-template.xlsx"
LANGUAGES = {"amharic": "am", "afaan_oromo": "om"}
HEADS = ["id", "where", "english", "draft", "your_text", "comment"]
WIDTHS = [30, 24, 46, 46, 46, 34]
APP, SHEETS = "App texts", ["App texts", "Words", "Sentences"]
YES = "yes, all of it"
Row = namedtuple("Row", "id where english draft")
AREAS = {"first_run": "First start", "learn": "Learn and lessons", "dictionary": "Dictionary", "practice": "Practice", "culture": "Culture", "me": "Me and settings"}
STORE = {"short": "App store, one line, 80 characters at most", "full": "App store, long text"}
LONGEST = {"store/short": 80, "store/full": 4000}
SAY_YOU = {
    "amharic": "The drafts speak to one man (አንተ, ቀጥል). Women will use the app too. Should it say እርስዎ instead, or avoid the question? If you change it, change it everywhere.",
    "afaan_oromo": "Which way of writing is best for most readers? The drafts follow common Qubee spelling.",
}


def branches(text):
    """"{n, plural, =1{a} other{b}}" as ("{n, plural, ", [("=1", "a"), ("other", "b")]), or None for plain text."""
    head = re.match(r"\{\w+, (?:plural|select), ", text)
    if not head: return None
    found, name, depth, body = [], "", 0, ""
    for c in text[head.end():-1]:
        if c == "}":
            depth -= 1
            if depth == 0: found.append((name.strip(), body)); name = body = ""; continue
        if depth: body += c
        elif c != "{": name += c
        if c == "{": depth += 1
    return head[0], found


def join(head, found): return head + " ".join(f"{n}{{{b}}}" for n, b in found) + "}"


def unphone(text): return html.unescape(text).replace("\\'", "'")


def undart(text): return re.sub(r"\\(.)", r"\1", text)


# The days of the week that Flutter does not have in Afaan Oromo.
DAYS = [
    ("narrowWeekdays", "Calendar: first letters, Sunday first", "S M T W T F S"),
    ("weekdays", "Your progress, for a screen reader: Sunday first", "Sunday Monday Tuesday Wednesday Thursday Friday Saturday"),
]


class App:
    """The texts of the app in one language, wherever they are written."""

    def __init__(self, root, language):
        self.code, lib = LANGUAGES[language], root / "app/lib"
        self.arb, res = lib / f"l10n/app_{self.code}.arb", root / "app/android/app/src/main/res"
        self.english, self.own = (json.loads(p.read_text("utf-8")) for p in (lib / "l10n/app_en.arb", self.arb))
        # The texts for the app stores have limits: characters, counted by the store.
        self.store, self.store_english = root / "store" / self.code, root / "store/en"
        self.strings, self.swift = res / f"values-{self.code}/strings.xml", root / "app/ios/WordWidget/WordWidget.swift"
        self.dart = lib / "core/oromo.dart" if self.code == "om" else None
        self.android_english = dict(re.findall(r'<string name="(\w+)">(.*?)</string>', (res / "values/strings.xml").read_text("utf-8")))
        self.used = {}
        for f in sorted(lib.rglob("*.dart")):
            if "l10n" in f.parts: continue
            for key in re.findall(r"\bt(?:exts)?\.(\w+)", f.read_text("utf-8")): self.used.setdefault(key, AREAS.get(f.parent.name, "In many places"))

    def rows(self):
        for key, english in self.english.items():
            if key.startswith("@"): continue
            where, parts, own = self.used.get(key, "In many places"), branches(english), branches(self.own[key])
            if not parts: yield Row(key, where, english, self.own[key]); continue
            mine = dict(own[1])
            for name, body in parts[1]:
                # Afaan Oromo often has one form for one and for many. Then there is only one to read.
                if name in mine and re.sub(r"\{\w+\}", "", body).strip(): yield Row(f"{key}/{name}", where, body, mine[name])
        for name, text in re.findall(r'<string name="(\w+)">(.*?)</string>', self.strings.read_text("utf-8")):
            yield Row(f"phone/{name}", "Home-screen widget", unphone(self.android_english[name]), unphone(text))
        for name, where in STORE.items():
            yield Row(f"store/{name}", where, *((d / f"{name}.txt").read_text("utf-8").strip() for d in (self.store_english, self.store)))
        if self.dart:
            dart = self.dart.read_text("utf-8")
            for name, english in (("okButtonLabel", "OK"), ("closeButtonLabel", "Close"), ("cancelButtonLabel", "Cancel"), ("backButtonTooltip", "Back")):
                yield Row(f"flutter/{name}", "In many places", english, undart(re.search(rf"{name} => '(.*?)';", dart)[1]))
            for name, where, english in DAYS:
                days = re.search(rf"{name} (?:=> const|=) \[(.*?)\]", dart)[1]
                yield Row(f"flutter/{name}", where, english, " ".join(re.findall(r"'(.*?)'", days)))

    def put(self, changes):
        dart = self.dart.read_text("utf-8") if self.dart else ""
        strings, swift = self.strings.read_text("utf-8"), self.swift.read_text("utf-8")
        for key, text in changes.items():
            place, _, name = key.partition("/")
            if place == "phone":
                old = re.search(rf'(<string name="{name}">)(.*?)</string>', strings)[2]
                safe = text.replace("&", "&amp;").replace("<", "&lt;").replace("'", "\\'")
                strings = strings.replace(f'<string name="{name}">{old}</string>', f'<string name="{name}">{safe}</string>')
                if name == "widget_empty": swift = re.sub(rf'(case "{self.code}": return ").*?"', lambda m: m[1] + text.replace('"', '\\"') + '"', swift)
            elif place == "store": (self.store / f"{name}.txt").write_text(text + "\n", "utf-8")
            elif place == "flutter":
                quote = lambda v: "'" + v.replace("\\", "\\\\").replace("'", "\\'") + "'"
                if name in [d[0] for d in DAYS]: dart = re.sub(rf"({name} (?:=> const|=) )\[.*?\]", lambda m: f"{m[1]}[{', '.join(map(quote, text.split()))}]", dart)
                else: dart = re.sub(rf"{name} => '.*?';", lambda _: f"{name} => {quote(text)};", dart)
            elif name:
                head, found = branches(self.own[place])
                self.own[place] = join(head, [(n, text if n == name else b) for n, b in found])
            else: self.own[key] = text
        self.arb.write_text(json.dumps(self.own, ensure_ascii=False, indent=1) + "\n", "utf-8")
        self.strings.write_text(strings, "utf-8")
        self.swift.write_text(swift, "utf-8")
        if self.dart: self.dart.write_text(dart, "utf-8")


def content_rows(book, sheet, language):
    ws = book[sheet]
    heads = [c.value for c in ws[1]]
    for values in ws.iter_rows(min_row=2, values_only=True):
        r = dict(zip(heads, values))
        if r["id"]: yield Row(r["id"], f"{r['topic']}, {r['part_of_speech']}" if sheet == "Words" else f"Said to {r['addressed_to']}", r["english"], r[language] or "")


def current(root, workbook, language):
    book = load_workbook(workbook)
    return {APP: list(App(root, language).rows()), **{s: list(content_rows(book, s, language)) for s in SHEETS[1:]}}


def make(root=ROOT, workbook=TEMPLATE, out=None):
    out = out or root / "content/readers"
    out.mkdir(parents=True, exist_ok=True)
    line, wrap = Border(*[Side(style="thin", color="DEDACF")] * 4), Alignment(wrap_text=True, vertical="top")
    for language in LANGUAGES:
        title, wb = "Amharic" if language == "amharic" else "Afaan Oromo", Workbook()
        ws = wb.active
        ws.title = "Start here"
        rows = [
            (f"Harari Dictionary: {title} to read", ""),
            (f"Thank you for reading. The {title} in the app was drafted by a computer, and no native reader has seen it. Please make it sound right.", ""),
            ("", ""),
            ("1. Read the column “draft” and compare it with “english”.", ""),
            ("2. If it is right, leave “your_text” empty.", ""),
            ("3. If not, write the whole correct text in “your_text”.", ""),
            ("4. Keep words in curly brackets, such as {n}, as they are. The app puts a number or a word there.", ""),
            ("5. Short is good: many texts are buttons. Everyday words are better than formal ones.", ""),
            ("6. Questions and doubts go in “comment”. There is no Harari to check here.", ""),
            ("", ""),
            ("First decide this, and write your answer on the right:", ""),
            (SAY_YOU[language], ""),
            ("", ""),
            ("When you have read a whole sheet, choose “yes” on the right:", ""),
            *[(s, "") for s in SHEETS],
        ]
        for r in rows: ws.append(r)
        ws.column_dimensions["A"].width, ws.column_dimensions["B"].width = 90, 46
        for row in ws.iter_rows():
            for c in row: c.alignment, c.font = wrap, Font(size=12)
        ws["A1"].font = Font(size=16, bold=True)
        choice = DataValidation(type="list", formula1=f'"{YES}"', allow_blank=True)
        ws.add_data_validation(choice)
        for n, row in enumerate(rows, 1):
            if row[0] in (SAY_YOU[language], *SHEETS): ws.cell(n, 2).fill, ws.cell(n, 2).border = PatternFill("solid", fgColor="FDF0CF"), line
            if row[0] in SHEETS: choice.add(ws.cell(n, 2))
        for sheet, found in current(root, workbook, language).items():
            ws = wb.create_sheet(sheet)
            ws.append(HEADS)
            for r in found: ws.append([*r, None, None])
            for letter, width in zip("ABCDEF", WIDTHS): ws.column_dimensions[letter].width = width
            for c in ws[1]: c.font, c.fill = Font(bold=True, color="FFFFFF"), PatternFill("solid", fgColor="00665C")
            for row in ws.iter_rows(min_row=2):
                for c in row: c.alignment, c.border, c.number_format = wrap, line, "@"
                for c in row[4:]: c.fill = PatternFill("solid", fgColor="FDF0CF")
            ws.freeze_panes = "A2"
            # Some people read on paper.
            ws.page_setup.orientation, ws.page_setup.fitToWidth, ws.page_setup.fitToHeight = "landscape", 1, 0
            ws.sheet_properties.pageSetUpPr.fitToPage, ws.print_title_rows = True, "1:1"
        wb.save(out / f"{language.replace('_', '-')}.xlsx")


def apply(path, root=ROOT, workbook=TEMPLATE):
    """Returns (changed texts, finished sheets). Raises ValueError with every mistake, and then changes nothing."""
    language = path.stem.replace("-", "_")
    if language not in LANGUAGES: raise ValueError("The file must be called amharic.xlsx or afaan-oromo.xlsx.")
    book, now, problems, changes = load_workbook(path), current(root, workbook, language), [], {}
    finished = [r[0] for r in book["Start here"].iter_rows(values_only=True) if r[0] in SHEETS and r[1] == YES]
    marks = lambda text: sorted(re.findall(r"\{\w+\}", text))
    for sheet in SHEETS:
        ws, known, changes[sheet] = book[sheet], {r.id: r for r in now[sheet]}, {}
        if [c.value for c in ws[1]][:6] != HEADS: problems.append(f"{sheet}: the headings have changed"); continue
        for n, values in enumerate(ws.iter_rows(min_row=2, max_col=6, values_only=True), 2):
            key, _, english, draft, text, _ = ("" if v is None else str(v) for v in values)
            text, at = unicodedata.normalize("NFC", text.strip()), f"{sheet} row {n} ({key})"
            if not text: continue
            if key not in known: problems.append(f"{at}: this text is not in the app any more"); continue
            row = known[key]
            if text == row.draft: continue
            if (row.english, row.draft) != (english, draft): problems.append(f"{at}: the draft was changed after this file was made. It is now “{row.draft}”"); continue
            if marks(text) != marks(english): problems.append(f"{at}: must keep {' '.join(marks(english)) or 'out curly brackets'}")
            elif re.sub(r"\{\w+\}", "", text).count("{") or re.sub(r"\{\w+\}", "", text).count("}"): problems.append(f"{at}: has a curly bracket too many")
            elif language == "amharic" and not re.search("[\u1200-\u137f]", text): problems.append(f"{at}: has no Ethiopic letters")
            elif key in [f"flutter/{d[0]}" for d in DAYS] and len(text.split()) != 7: problems.append(f"{at}: needs seven days with spaces between them")
            elif len(text) > LONGEST.get(key, 9999): problems.append(f"{at}: is {len(text)} characters long. {LONGEST[key]} is the most")
            else: changes[sheet][key] = text
    if problems: raise ValueError("\n".join(problems))

    if changes[APP]: App(root, language).put(changes[APP])
    log = workbook.with_name("translations-read.json") if workbook != TEMPLATE else root / "content/readers/translations-read.json"
    read = json.loads(log.read_text("utf-8")) if log.exists() else {}
    for sheet in finished: read.setdefault(sheet, {})[language] = datetime.date.today().isoformat()
    if finished: log.write_text(json.dumps(read, indent=1, sort_keys=True) + "\n", "utf-8")
    wb, touched = load_workbook(workbook), False
    for sheet in SHEETS[1:]:
        ws, both = wb[sheet], len(read.get(sheet, {})) == len(LANGUAGES)
        heads = {c.value: c.column for c in ws[1]}
        for n in range(2, ws.max_row + 1):
            text = changes[sheet].get(ws.cell(n, 1).value)
            if text: ws.cell(n, heads[language]).value, touched = text, True
            # The app shows a meaning only when both languages have been read.
            if both and ws.cell(n, 1).value and ws.cell(n, heads["translation_status"]).value != "approved": ws.cell(n, heads["translation_status"]).value, touched = "approved", True
    if touched: wb.save(workbook)
    return changes, finished


def stale(root=ROOT, workbook=TEMPLATE):
    """Sheets that were made before a text in the app changed."""
    old = []
    for language in LANGUAGES:
        book = load_workbook(root / f"content/readers/{language.replace('_', '-')}.xlsx", read_only=True)
        for sheet, rows in current(root, workbook, language).items():
            if [tuple(v or "" for v in r) for r in book[sheet].iter_rows(min_row=2, max_col=4, values_only=True)] != [tuple(r) for r in rows]: old.append(f"{language}: {sheet}")
    return old


if __name__ == "__main__":
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("what", choices=["make", "apply", "check"]); a.add_argument("file", nargs="?", type=Path); a.add_argument("--workbook", type=Path, default=TEMPLATE)
    o = a.parse_args()
    if o.what == "make": make(workbook=o.workbook); print("The sheets are in content/readers.")
    elif o.what == "check":
        if old := stale(): sys.exit(f"Out of date: {', '.join(old)}. Run: python3 content/tools/readers.py make")
        print("The sheets match the app.")
    else:
        if not o.file: a.error("say which file")
        if o.workbook == TEMPLATE: print("Note: words and sentences go into the blank template. For the workbook in harari-data, add --workbook.")
        try: done, finished = apply(o.file, workbook=o.workbook)
        except ValueError as e: sys.exit(f"Nothing was changed.\n{e}")
        print(", ".join(f"{s}: {len(c)} changed" for s, c in done.items()), "| read to the end:", ", ".join(finished) or "none")
