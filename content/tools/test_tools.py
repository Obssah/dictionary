"""Tests for the content tools. Run: python3 -m unittest discover -s content/tools

The made-up "Harari" here is alphabet letters in order, never real words.
"""
import contextlib
import datetime
import io
import shutil
import sqlite3
import sys
import tempfile
import unicodedata
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from openpyxl import load_workbook

import audio
import build_pack
import build_template
import readers
import rehearse
from rehearse import record
import speaker
import validate

TEMPLATE = build_template.OUT / "harari-content-template.xlsx"


class Tools(unittest.TestCase):
    def setUp(self):
        self.dir = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.dir)

    def workbook(self, change):
        wb = load_workbook(TEMPLATE)
        ws = wb["Words"]
        heads = {c.value: c.column for c in ws[1]}
        change(lambda row, **cells: [ws.cell(row, heads[k]).__setattr__("value", v) for k, v in cells.items()])
        wb.save(self.dir / "w.xlsx")
        return self.dir / "w.xlsx"

    def filled(self):
        good = dict(harari_ethiopic="ሀሁሂ", harari_latin="hahuhi", harari_status="approved", reviewer="Test Reviewer", notes="private remark")
        return self.workbook(lambda put: (put(2, **good, translation_status="approved"), put(3, **good), put(4, **{**good, "harari_ethiopic": "ለሉሊ", "harari_latin": "laluli", "harari_status": "reviewed"})))

    def test_template_is_blank_and_valid(self):
        problems, rows, approved = validate.check(TEMPLATE, template=True)
        self.assertEqual((problems, approved), ([], 0))
        self.assertGreater(rows, 1000)

    def test_mistakes_are_found(self):
        path = self.workbook(lambda put: (put(3, id="W0001"), put(4, english=None), put(5, part_of_speech="thing"), put(6, harari_ethiopic="abc"),
                                          put(7, harari_status="approved"), put(8, harari_latin="ሀ"), put(9, audio_file="x.mp3"), put(10, amharic="ሰላም ")))
        text = "\n".join(validate.check(path)[0])
        for part in ("used twice", "“english” is empty", "“thing”", "no Ethiopic", "no reviewer", "contains Ethiopic", "W0001_f.wav"):
            self.assertIn(part, text)

    def full(self):
        """A workbook that is filled in and approved, with stand-in letters. Returns it with a way to reach its cells."""
        rehearse.fill_in(self.dir / "full.xlsx")
        wb = load_workbook(self.dir / "full.xlsx")
        heads = {s: {c.value: c.column for c in wb[s][1]} for s in validate.SHEETS}
        return wb, lambda sheet, n, column: wb[sheet].cell(n, heads[sheet][column])

    def said(self, wb):
        wb.save(self.dir / "said.xlsx")
        return "\n".join(validate.check(self.dir / "said.xlsx")[0]), "\n".join(validate.look(self.dir / "said.xlsx"))

    def test_what_nobody_can_see_is_put_right(self):
        wb, cell = self.full()
        # Excel keeps the dropdowns where this library does not find them.
        for ws in wb: ws.data_validations.dataValidation = []
        latin, sentence = "ḥaḥuḥi", cell("Sentences", 2, "harari_ethiopic").value
        cell("Words", 4, "harari_latin").value = f" {unicodedata.normalize('NFD', latin)}\u200b "
        cell("Sentences", 2, "harari_ethiopic").value = sentence.replace(" ", "\u00a0 ")
        cell("Words", 5, "harari_status").value = "Approved "
        wb["Words"].cell(1, 30).value = " "
        self.assertEqual(self.said(wb), ("", ""))
        key = self.dir / "k"
        build_pack.new_key(key)
        folder, _ = build_pack.build(self.dir / "said.xlsx", key, "2027.01.1", self.dir)
        db = sqlite3.connect(folder / "content.sqlite")
        texts = {r[0] for r in db.execute("SELECT value FROM text WHERE language = 'har'")}
        self.assertLessEqual({latin, sentence}, texts)
        self.assertTrue(all(t == validate.clean(t) for t in texts))
        db.close()

    def test_mistakes_of_tired_people_are_found(self):
        wb, cell = self.full()
        mistakes = [
            ("harari_latin", "h\u0430hu", "“а” (Cyrillic)"), ("harari_ethiopic", "ሀሁha", "“h” (Latin)"), ("harari_arabic", "haha", "“h” (Latin)"), ("harari_latin", "-", "has no letters"),
            ("harari_latin", datetime.datetime(2027, 3, 1), "is a date"), ("harari_latin", "=I3", "is a formula"), ("harari_latin", "#NAME?", "error of the spreadsheet"), ("harari_latin", "ha\nhu", "two lines"),
            ("harari_latin", "ha / hu", "has “/”"), ("audio_file", "W0001_f.wav", "belongs to another row"), ("reviewer", " ", "no reviewer name")]
        for n, (column, value, _) in enumerate(mistakes, 10): cell("Words", n, column).value = value
        cell("Words", 304, "english").value = "lamp"
        cell("Sentences", 2, "harari_ethiopic").value = "ሀሁ፡ሂሃ"
        problems, _ = self.said(wb)
        for n, (_, _, message) in enumerate(mistakes, 10):
            with self.subTest(message): self.assertIn(message, "\n".join(p for p in problems.splitlines() if p.startswith(f"Words row {n}:")))
        self.assertIn("Words row 304: has no id", problems)
        self.assertIn("has ፡ between words", problems)

    def test_columns_that_moved_are_found(self):
        for column, where, message in (("english", 0, "“english” of"), ("harari_ethiopic", 1, "begin with different sounds"), ("both", 1, "Did the Harari in Words move up or down a row?")):
            wb, cell = self.full()
            for c in ("harari_ethiopic", "harari_latin") if column == "both" else (column,):
                values = [cell("Words", n, c).value for n in range(2, 304)]
                for n, v in zip(range(2, 304), values[1:] + values[:1]): cell("Words", n, c).value = v
            with self.subTest(column): self.assertIn(message, self.said(wb)[where])
        wb, cell = self.full()
        for n in range(11, 15):
            for c in ("harari_ethiopic", "harari_latin"): cell("Words", n, c).value = cell("Words", 10, c).value
        self.assertIn("Was it copied down?", self.said(wb)[0])

    def test_a_person_is_asked_about_what_may_be_right(self):
        wb, cell = self.full()
        cell("Words", 2, "english").value = "hi there"
        cell("Words", 3, "harari_status").value = "reviewed"
        cell("Words", 4, "translation_status").value = "draft"
        cell("Words", 6, "harari_latin").value += "?"
        cell("Words", 1, "reviewer").offset(0, 1).value = "phone of the speaker"
        wb["Proverbs"].delete_rows(5)
        cell("Alphabet", 2, "example_word_ethiopic").value = "ለሉሊ"
        problems, asked = self.said(wb)
        self.assertEqual(problems, "")
        for part in ("“english” was “hello” and is now “hi there”", "1 filled row is not approved, so the app will not have it: W0002", "of 1 approved row are not approved", "Is somebody not sure? W0005",
                     "added column “phone of the speaker” will not be in the app", "Proverbs: P0004 from the first workbook is gone", "Alphabet: the example word does not have the letter in it: A0001"):
            with self.subTest(part): self.assertIn(part, asked)

    def test_names_stay_out_of_the_app(self):
        """Anybody can open a pack. Only people in the credits agreed to be named."""
        wb, cell = self.full()
        cell("Words", 2, "reviewer").value = "Secret Reviewer"
        cell("Culture notes", 2, "your_source").value, cell("Culture notes", 3, "your_source").value = "Secret Aunt", "Open Uncle"
        cell("Words", 1, "reviewer").offset(0, 1).value, cell("Words", 2, "reviewer").offset(0, 1).value = "phone", "Secret Number"
        cell("Words", 2, "notes").value = "Secret Remark"
        wb.save(self.dir / "w.xlsx")
        (self.dir / "credits.txt").write_text("Open Uncle\n", "utf-8")
        build_pack.new_key(self.dir / "k")
        folder, _ = build_pack.build(self.dir / "w.xlsx", self.dir / "k", "2027.01.1", self.dir, credits=self.dir / "credits.txt")
        data = (folder / "content.sqlite").read_bytes()
        self.assertNotIn(b"Secret", data)
        self.assertEqual(data.count(b"Open Uncle"), 2)

    def test_template_check_refuses_harari(self):
        path = self.workbook(lambda put: put(2, harari_ethiopic="ሀሁሂ"))
        self.assertTrue(any("must be empty" in p for p in validate.check(path, template=True)[0]))

    def test_recordings(self):
        cases = {"W0001_f.wav": ({}, None), "W0002_f.wav": (dict(peak=1), "too loud"), "W0003_f.wav": (dict(peak=0), "silent"), "W0004_m.wav": (dict(rate=44100), "44100 Hz"),
                 "W0005_m.wav": (dict(quiet=0), "no silence"), "W0006_m.wav": (dict(seconds=0.5, quiet=0.2), "0.5 seconds"), "hello.wav": ({}, "name should")}
        for name, (options, expected) in cases.items():
            record(self.dir / name, **options)
            found = " ".join(audio.check(self.dir / name))
            self.assertIn(expected, found) if expected else self.assertEqual(found, "")

    def test_pack_holds_only_approved_content(self):
        public = build_pack.new_key(self.dir / "key")
        folder, count = build_pack.build(self.filled(), self.dir / "key", "2027.01.1", self.dir / "packs")
        self.assertEqual(count, 2)
        self.assertEqual(build_pack.check(folder, public), [])
        with sqlite3.connect(folder / "content.sqlite") as db:
            self.assertEqual([r[0] for r in db.execute("SELECT id FROM item ORDER BY id")], ["W0001", "W0002"])
            languages = lambda i: {r[0] for r in db.execute("SELECT language FROM text WHERE item_id=?", (i,))}
            self.assertEqual(languages("W0001"), {"en", "am", "om", "har"})
            self.assertEqual(languages("W0002"), {"en", "har"}, "translations that are still drafts stay out")
        db.close()
        self.assertNotIn(b"private remark", (folder / "content.sqlite").read_bytes())

    def test_sample_pack(self):
        count = build_pack.build_sample(self.dir / "sample")
        self.assertGreater(count, 1000)
        db = sqlite3.connect(self.dir / "sample" / "content.sqlite")
        self.assertEqual(dict(db.execute("SELECT key, value FROM meta")), {"version": "sample", "sample": "1", "credits": ""})
        words = [r[0] for r in db.execute("SELECT value FROM text JOIN item ON item.id = item_id WHERE kind='word' AND language='har' AND script='Ethi'")]
        self.assertGreaterEqual(len(set(words)), len(words) - 5)
        for (text,) in db.execute("SELECT value FROM text WHERE language='har' AND script='Ethi'"):
            for word in text.split():
                self.assertTrue(all(ord(b) == ord(a) + 1 for a, b in zip(word, word[1:])), f"{word} is not alphabet order")
        db.close()

    @unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg is not installed")
    def test_the_last_step(self):
        """Stand-ins out, checked content in, and nothing left of the old pack."""
        app = self.dir / "app"
        build_pack.build_sample(app / "assets" / "content")
        public, folder = rehearse.make(self.dir)
        with self.assertRaisesRegex(SystemExit, "signature"):
            build_pack.install(folder, build_pack.new_key(self.dir / "other"), app)
        with self.assertRaisesRegex(SystemExit, "app folder"):
            build_pack.install(folder, public, self.dir)
        (app / "assets" / "content" / "audio").mkdir()
        (app / "assets" / "content" / "audio" / "W0099_f.opus").write_bytes(b"old")
        self.assertEqual(build_pack.install(folder, public, app), 2)
        self.assertEqual(sorted(p.name for p in (app / "assets" / "content" / "audio").iterdir()), ["W0001_f.opus", "W0002_m.opus"])
        db = sqlite3.connect(app / "assets" / "content" / "content.sqlite")
        self.assertEqual(dict(db.execute("SELECT key, value FROM meta")), {"version": "2027.01.1", "sample": "0", "credits": "Rehearsal Reader\nRehearsal Voice"})
        db.close()

    def test_word_by_word_must_match(self):
        wb = load_workbook(TEMPLATE)
        ws = wb["Sentences"]
        heads = {c.value: c.column for c in ws[1]}
        for row, text in ((2, "one | two"), (3, "one")):
            ws.cell(row, heads["harari_ethiopic"]).value = "ሀሁሂ ለሉሊ"
            ws.cell(row, heads["word_by_word"]).value = text
        wb.save(self.dir / "w.xlsx")
        self.assertEqual(len([p for p in validate.check(self.dir / "w.xlsx")[0] if "word_by_word" in p]), 1)

    def test_damaged_or_forged_packs_are_refused(self):
        public = build_pack.new_key(self.dir / "key")
        folder, _ = build_pack.build(self.filled(), self.dir / "key", "2027.01.1", self.dir / "packs")
        other = build_pack.new_key(self.dir / "other")
        self.assertEqual(build_pack.check(folder, other), ["the signature is not valid"])
        with open(folder / "content.sqlite", "ab") as f: f.write(b"x")
        (folder / "extra.txt").write_text("x")
        self.assertEqual(build_pack.check(folder, public), ["extra.txt: not listed", "content.sqlite: missing or changed"])

    def test_nothing_is_published_by_mistake(self):
        build_pack.new_key(self.dir / "key")
        with self.assertRaisesRegex(SystemExit, "nothing to publish"):
            build_pack.build(TEMPLATE, self.dir / "key", "2027.01.1", self.dir / "packs")
        book = self.filled()
        build_pack.build(book, self.dir / "key", "2027.01.1", self.dir / "packs")
        with self.assertRaisesRegex(SystemExit, "exists already"):
            build_pack.build(book, self.dir / "key", "2027.01.1", self.dir / "packs")
        with self.assertRaises(FileExistsError):
            build_pack.new_key(self.dir / "key")

    @unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg is not installed")
    def test_pack_with_sound(self):
        public = build_pack.new_key(self.dir / "key")
        for name in ("C001/W0001_f.wav", "C002/W0001_m_slow.wav", "C001/W0003_f.wav"):
            (self.dir / "rec" / name).parent.mkdir(parents=True, exist_ok=True)
            record(self.dir / "rec" / name)
        with contextlib.redirect_stdout(io.StringIO()) as said: folder, _ = build_pack.build(self.filled(), self.dir / "key", "2027.01.1", self.dir / "packs", self.dir / "rec")
        self.assertIn("recordings without an approved row, which the app will not have (1): W0003_f.wav", said.getvalue())
        self.assertEqual(sorted(p.name for p in (folder / "audio").iterdir()), ["W0001_f.opus", "W0001_m_slow.opus"])
        self.assertEqual(build_pack.check(folder, public), [])
        db = sqlite3.connect(folder / "content.sqlite")
        self.assertEqual(db.execute("SELECT file, consent_id FROM audio ORDER BY file").fetchall(), [("audio/W0001_f.opus", "C001"), ("audio/W0001_m_slow.opus", "C002")])
        db.close()
        # A speaker withdraws: their folder is deleted, and the next pack does not have their voice.
        shutil.rmtree(self.dir / "rec" / "C001")
        folder, _ = build_pack.build(self.filled(), self.dir / "key", "2027.01.2", self.dir / "packs", self.dir / "rec")
        self.assertEqual([p.name for p in (folder / "audio").iterdir()], ["W0001_m_slow.opus"])

    def test_recordings_under_a_wrong_name_are_found(self):
        folder = self.dir / "rec"
        for name in ("C001/W0001_f.wav", "C001/W0002_f.wav", "C001/W0003_m.wav", "C002/W0001_m.wav"):
            (folder / name).parent.mkdir(parents=True, exist_ok=True)
            record(folder / name)
        shutil.copy(folder / "C002/W0001_m.wav", folder / "C002/W0005_m.wav")
        self.assertEqual(audio.collect(folder)[1], ["C002/W0005_m.wav: the same recording as C002/W0001_m.wav", "C001: one speaker has one voice, but W0003_m.wav is not named like the others"])

    def test_credits_hold_names_and_nothing_else(self):
        names = self.dir / "credits.txt"
        names.write_text("# note\n\n Test Reader \nTest Voice, reader 2027\n", "utf-8")
        self.assertEqual(build_pack.read_credits(names), ["Test Reader", "Test Voice, reader 2027"])
        for contact in ("Test Voice 0911 000 000", "voice@example.com"):
            names.write_text(contact, "utf-8")
            with self.assertRaisesRegex(SystemExit, "contact details"): build_pack.read_credits(names)

    def test_recordings_need_consent(self):
        for name in ("W0001_f.wav", "Anna/W0001_m.wav", "C001/W0002_f.wav", "C002/W0002_f.wav", "C001/W0003_f.mp3"):
            (self.dir / "rec" / name).parent.mkdir(parents=True, exist_ok=True)
            record(self.dir / "rec" / name)
        files, problems = audio.collect(self.dir / "rec")
        self.assertEqual(len(files), 1)
        self.assertEqual([p.split(":")[0] for p in problems], ["Anna/W0001_m.wav", "C001/W0003_f.mp3", "C002/W0002_f.wav", "W0001_f.wav"])
        build_pack.new_key(self.dir / "key")
        with self.assertRaisesRegex(SystemExit, "consent form"):
            build_pack.build(self.filled(), self.dir / "key", "2027.01.1", self.dir / "packs", self.dir / "rec")


class Readers(unittest.TestCase):
    """The corrections here are single letters, so nobody takes them for real ones."""

    def setUp(self):
        self.root = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.root)
        for part in ("store", "app/lib", "app/android/app/src/main/res", "app/ios/WordWidget"): shutil.copytree(readers.ROOT / part, self.root / part)
        self.book = self.root / "harari-content.xlsx"
        shutil.copy(TEMPLATE, self.book)
        readers.make(self.root, self.book)
        self.before = self.files()

    def files(self): return {str(p.relative_to(self.root)): p.read_bytes() for p in self.root.rglob("*") if p.is_file() and p.suffix != ".xlsx"}

    def fill(self, name, texts, finished=()):
        path = self.root / f"content/readers/{name}.xlsx"
        wb = load_workbook(path)
        for ws in wb.worksheets[1:]:
            for row in ws.iter_rows(min_row=2):
                if row[0].value in texts: row[4].value = texts.pop(row[0].value)
        for row in wb["Start here"].iter_rows():
            if row[0].value in finished: row[1].value = readers.YES
        self.assertEqual(texts, {}, "these rows do not exist")
        wb.save(path)
        return path

    def meanings(self, sheet="Words"):
        ws = load_workbook(self.book)[sheet]
        heads = [c.value for c in ws[1]]
        return {r[0]: dict(zip(heads, r)) for r in ws.iter_rows(min_row=2, values_only=True)}

    def test_an_untouched_sheet_changes_nothing(self):
        for name in ("amharic", "afaan-oromo"): readers.apply(self.fill(name, {}), self.root, self.book)
        self.assertEqual(self.files(), self.before)
        self.assertEqual(self.meanings()["W0001"]["translation_status"], "draft")

    def test_corrections_reach_every_place(self):
        texts = {"skip": "ሀ “ሁ”", "wordsToReview/other": "{n} ሂ", "unitTitle/U02": "ሃ", "phone/widget_empty": "ሄ & ህ", "store/full": "ሀ\n\n• ለ", "W0001": "ሆ", "S0001": "ለ"}
        done, *_ = readers.apply(self.fill("amharic", dict(texts)), self.root, self.book)
        self.assertEqual({k: v for c in done.values() for k, v in c.items()}, texts)
        now = {r.id: r.draft for rows in readers.current(self.root, self.book, "amharic").values() for r in rows}
        for key in ("skip", "wordsToReview/other", "unitTitle/U02", "W0001", "S0001"): self.assertEqual(now[key], texts[key])
        files = self.files()
        self.assertIn("ሄ &amp; ህ", files["app/android/app/src/main/res/values-am/strings.xml"].decode())
        self.assertIn('case "am": return "ሄ & ህ"', files["app/ios/WordWidget/WordWidget.swift"].decode())
        self.assertEqual({f for f in files if files[f] != self.before[f]}, {"store/am/full.txt", "app/lib/l10n/app_am.arb", "app/android/app/src/main/res/values-am/strings.xml", "app/ios/WordWidget/WordWidget.swift"})
        # The same file a second time does no harm.
        self.assertEqual(sum(map(len, readers.apply(self.root / "content/readers/amharic.xlsx", self.root, self.book)[0].values())), 0)

    def test_apostrophes_and_the_calendar_in_afaan_oromo(self):
        readers.apply(self.fill("afaan-oromo", {"flutter/okButtonLabel": "a'b", "flutter/narrowWeekdays": "a b c d e f g", "flutter/weekdays": "aa b c d e f g", "phone/widget_name": "x'y"}), self.root, self.book)
        files = self.files()
        self.assertIn(r"okButtonLabel => 'a\'b';", files["app/lib/core/oromo.dart"].decode())
        self.assertIn("const ['a', 'b', 'c', 'd', 'e', 'f', 'g']", files["app/lib/core/oromo.dart"].decode())
        now = {r.id: r.draft for r in readers.current(self.root, self.book, "afaan_oromo")[readers.APP]}
        self.assertEqual((now["flutter/okButtonLabel"], now["phone/widget_name"]), ("a'b", "x'y"))
        self.assertEqual((now["flutter/narrowWeekdays"], now["flutter/weekdays"]), ("a b c d e f g", "aa b c d e f g"))
        self.assertIn(r">x\'y<", files["app/android/app/src/main/res/values-om/strings.xml"].decode())

    def test_meanings_are_approved_when_both_languages_are_read(self):
        readers.apply(self.fill("amharic", {}, ["Words"]), self.root, self.book)
        self.assertEqual({r["translation_status"] for r in self.meanings().values()}, {"draft"})
        readers.apply(self.fill("afaan-oromo", {}, ["Words"]), self.root, self.book)
        self.assertEqual({r["translation_status"] for r in self.meanings().values()}, {"approved"})
        self.assertEqual({r["translation_status"] for r in self.meanings("Sentences").values()}, {"draft"})
        self.assertEqual(validate.check(self.book)[0], [])

    def test_one_mistake_stops_everything_and_says_where(self):
        path = self.fill("amharic", {"skip": "ሀ", "wordsToReview/other": "ሂ", "close": "abc", "store/short": "ሀ" * 81, "stepOf": "ከ{total} {n} {"})
        with self.assertRaises(ValueError) as e: readers.apply(path, self.root, self.book)
        for part in ("(wordsToReview/other): must keep {n}", "(close): has no Ethiopic letters", "(store/short): is 81 characters long", "(stepOf): has a curly bracket too many"): self.assertIn(part, str(e.exception))
        self.assertEqual(self.files(), self.before)

    def test_a_draft_that_changed_meanwhile_is_not_overwritten(self):
        path = self.fill("amharic", {"skip": "ሀ"})
        arb = self.root / "app/lib/l10n/app_am.arb"
        arb.write_text(arb.read_text("utf-8").replace('"skip": "እለፍ"', '"skip": "ሁ"'), "utf-8")
        with self.assertRaisesRegex(ValueError, "the draft was changed"): readers.apply(path, self.root, self.book)

    def returned(self, change, name="amharic"):
        path = self.root / f"content/readers/{name}.xlsx"
        wb = load_workbook(path)
        change(wb)
        path = path.with_name("copy.xlsx")
        wb.save(path)
        return readers.apply(path, self.root, self.book)

    def test_a_file_that_came_back_untidy_is_understood(self):
        def change(wb):
            start, words = wb["Start here"], wb["Words"]
            for row in start.iter_rows():
                if row[0].value == "Words": row[1].value = "Yes "
                if row[0].value == "Sentences": row[1].value = "half of it"
                if row[0].value == readers.SAY_YOU["amharic"]: row[1].value = "ሀሁ"
            words["E1"].value = "Your text "
            # Corrected in the draft itself, and in the right place with a line break and a hidden mark.
            words["D3"].value, words["E4"].value, words["F5"].value = "ሀሁ", " ሂ\nሃ\u200b", "a doubt"
            words.insert_cols(3)
            words["C1"].value = "my column"
        done, finished, notes = self.returned(change)
        self.assertEqual((done["Words"], finished), ({"W0002": "ሀሁ", "W0003": "ሂ ሃ"}, ["Words"]))
        for part in ("first question: “ሀሁ”", "Sentences: the reader wrote “half of it”", "(W0004), comment: a doubt"): self.assertIn(part, "\n".join(notes))

    def test_what_nobody_read_is_not_approved(self):
        def change(wb):
            wb["Words"].delete_rows(5)
            for row in wb["Start here"].iter_rows():
                if row[0].value == "Words": row[1].value = readers.YES
        self.assertIn("Words: not read yet, because this file did not have them or they changed after it was made: W0004", self.returned(change)[2])
        readers.apply(self.fill("afaan-oromo", {}, ["Words"]), self.root, self.book)
        self.assertEqual([i for i, r in self.meanings().items() if r["translation_status"] != "approved"], ["W0004"])

    def test_answers_that_are_no_translation_are_refused(self):
        def change(wb):
            ws = wb["Words"]
            for n, v in enumerate(["OK", "sirrii.", "ሰ", datetime.datetime(2027, 1, 5), "=A2"], 3): ws.cell(n, 5).value = v
            for n in range(20, 26): ws.cell(n + 1, 5).value = ws.cell(n, 4).value
        with self.assertRaises(ValueError) as e: self.returned(change, "afaan-oromo")
        for part in ("row 3 (W0002): says “OK”", "row 4 (W0003): says “sirrii.”", "row 5 (W0004): has letters of another language: “ሰ”", "row 6 (W0005): is a date", "row 7 (W0006): is a formula", "Did the column move up or down?"): self.assertIn(part, str(e.exception))
        self.assertEqual(self.files(), self.before)
        for change, message in ((lambda wb: setattr(wb["Words"], "title", "x"), "“Words” is missing"), (lambda wb: wb["Words"].delete_cols(5), "“your_text” is missing"), (lambda wb: wb.remove(wb["Start here"]), "“Start here” is missing")):
            with self.assertRaisesRegex(ValueError, message): self.returned(change)
        with self.assertRaisesRegex(ValueError, "save it as .xlsx"): readers.apply(readers.ROOT / "README.md", self.root, self.book)

    def test_quotation_marks_on_the_home_screen(self):
        done, *_ = readers.apply(self.fill("afaan-oromo", {"phone/widget_empty": 'a "b"'}), self.root, self.book)
        self.assertIn(r'a \"b\"<', self.files()["app/android/app/src/main/res/values-om/strings.xml"].decode())
        self.assertEqual(sum(map(len, readers.apply(self.root / "content/readers/afaan-oromo.xlsx", self.root, self.book)[0].values())), 0)

    def test_the_sheets_in_the_repository_match_the_app(self):
        self.assertEqual(readers.stale(), [], "run: python3 content/tools/readers.py make")


class Speaker(unittest.TestCase):
    """The simple list for a Harari speaker. The "Harari" is letters in order."""

    def setUp(self):
        self.dir = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.dir)
        self.book = self.dir / "harari-content.xlsx"
        shutil.copy(TEMPLATE, self.book)

    def back(self, change, workbook=None):
        wb = load_workbook(speaker.OUT)
        rows = {r[0].value: r for s in ("Words", "Sentences") for r in wb[s].iter_rows() if r[0].value}
        change(wb, rows)
        wb.save(self.dir / "back.xlsx")
        return speaker.apply(self.dir / "back.xlsx", workbook or self.book)

    def row(self, key):
        return next(r for s in ("Words", "Sentences") for _, r, _ in validate.read(load_workbook(self.book)[s], s) if r["id"] == key)

    def test_the_list_matches_the_workbook(self):
        speaker.make(self.dir / "new.xlsx")
        was, now = ([[c.value for c in r] for ws in load_workbook(p) for r in ws] for p in (speaker.OUT, self.dir / "new.xlsx"))
        self.assertEqual(was, now, "run: python3 content/tools/speaker.py make")
        self.assertEqual(sum(1 for r in was if r[0] and r[0][0] in "WS" and r[0][1:].isdigit()), 402)
        self.assertTrue(all(not any(r[4:]) for r in was if r[0] and r[0][1:].isdigit()), "the list must be empty")

    def test_harari_comes_back_as_a_draft(self):
        def change(wb, rows):
            rows["W0001"][4].value, rows["W0001"][5].value = " ሀሁሂ ", "hahuhi"
            rows["W0002"][4].value = "laluli"  # in the other column
            rows["W0003"][4].value, rows["W0003"][5].value = "ḥaḥu", "ሐሑ"  # the two changed places
            rows["W0004"][6].value = "nobody says this"
            rows["S0001"][4].value = "ሀሁሂ ለሉሊ"
        count, notes = self.back(change)
        self.assertEqual((count, [n for n in notes if "comment" in n]), (4, ["Words row 6 (W0004), comment: nobody says this"]))
        self.assertEqual([self.row(i)[c] for i, c in (("W0001", "harari_ethiopic"), ("W0002", "harari_latin"), ("W0003", "harari_ethiopic"), ("W0003", "harari_latin"), ("S0001", "harari_ethiopic"), ("W0004", "notes"))], ["ሀሁሂ", "laluli", "ሐሑ", "ḥaḥu", "ሀሁሂ ለሉሊ", "nobody says this"])
        self.assertEqual(self.row("W0001")["harari_status"], "draft")
        self.assertEqual(validate.check(self.book)[0], [])
        # A second speaker does not replace the words of the first.
        count, notes = self.back(lambda wb, rows: setattr(rows["W0001"][5], "value", "xaxu"))
        self.assertEqual((count, self.row("W0001")["harari_latin"]), (0, "hahuhi"))
        self.assertIn("already has “hahuhi”, and this file says “xaxu”", notes[0])

    def test_a_file_that_would_do_harm_is_refused(self):
        before = self.book.read_bytes()
        def sorted_alone(wb, rows): rows["W0005"][1].value, rows["W0005"][5].value = "please", "ha"
        def ids_gone(wb, rows): rows["W0005"][5].value, rows["W0005"][0].value = "ha", None
        def a_date(wb, rows): rows["W0005"][5].value = datetime.datetime(2027, 1, 5)
        def mixed(wb, rows): rows["W0005"][5].value = "h\u0430"
        for change, message in ((sorted_alone, "the English is “please”, but W0005 is “goodbye”"), (ids_gone, "the id is gone"), (a_date, "is a number or a date"), (mixed, "Cyrillic"), (lambda wb, rows: wb.remove(wb["Words"]), "“Words” is missing"), (lambda wb, rows: wb["Words"].delete_cols(5), "is missing")):
            with self.subTest(message), self.assertRaisesRegex(ValueError, message): self.back(change)
        with self.assertRaisesRegex(ValueError, "No Harari belongs in this repository"): self.back(lambda wb, rows: None, TEMPLATE)
        self.assertEqual(self.book.read_bytes(), before)


if __name__ == "__main__":
    unittest.main()
