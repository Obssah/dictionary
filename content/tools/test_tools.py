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
        self.assertEqual(dict(db.execute("SELECT key, value FROM meta")), {"version": "sample", "sample": "1"})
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
        self.assertEqual(dict(db.execute("SELECT key, value FROM meta")), {"version": "2027.01.1", "sample": "0"})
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


if __name__ == "__main__":
    unittest.main()
