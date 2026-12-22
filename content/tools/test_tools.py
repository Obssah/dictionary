"""Tests for the content tools. Run: python3 -m unittest discover -s content/tools

The made-up "Harari" here is alphabet letters in order, never real words.
"""
import shutil
import sqlite3
import sys
import tempfile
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
        return self.workbook(lambda put: (put(2, **good, translation_status="approved"), put(3, **good), put(4, **{**good, "harari_status": "reviewed"})))

    def test_template_is_blank_and_valid(self):
        problems, rows, approved = validate.check(TEMPLATE, template=True)
        self.assertEqual((problems, approved), ([], 0))
        self.assertGreater(rows, 1000)

    def test_mistakes_are_found(self):
        path = self.workbook(lambda put: (put(3, id="W0001"), put(4, english=None), put(5, part_of_speech="thing"), put(6, harari_ethiopic="abc"),
                                          put(7, harari_status="approved"), put(8, harari_latin="ሀ"), put(9, audio_file="x.mp3"), put(10, amharic="ሰላም ")))
        text = "\n".join(validate.check(path)[0])
        for part in ("used twice", "“english” is empty", "“thing”", "no Ethiopic", "no reviewer", "contains Ethiopic", "W0001_f.wav", "space at"):
            self.assertIn(part, text)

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
        folder, _ = build_pack.build(self.filled(), self.dir / "key", "2027.01.1", self.dir / "packs", self.dir / "rec")
        self.assertEqual(sorted(p.name for p in (folder / "audio").iterdir()), ["W0001_f.opus", "W0001_m_slow.opus"])
        self.assertEqual(build_pack.check(folder, public), [])
        db = sqlite3.connect(folder / "content.sqlite")
        self.assertEqual(db.execute("SELECT file, consent_id FROM audio ORDER BY file").fetchall(), [("audio/W0001_f.opus", "C001"), ("audio/W0001_m_slow.opus", "C002")])
        db.close()
        # A speaker withdraws: their folder is deleted, and the next pack does not have their voice.
        shutil.rmtree(self.dir / "rec" / "C001")
        folder, _ = build_pack.build(self.filled(), self.dir / "key", "2027.01.2", self.dir / "packs", self.dir / "rec")
        self.assertEqual([p.name for p in (folder / "audio").iterdir()], ["W0001_m_slow.opus"])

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
        done, _ = readers.apply(self.fill("amharic", dict(texts)), self.root, self.book)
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

    def test_the_sheets_in_the_repository_match_the_app(self):
        self.assertEqual(readers.stale(), [], "run: python3 content/tools/readers.py make")


if __name__ == "__main__":
    unittest.main()
