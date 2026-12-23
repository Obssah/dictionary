"""Rehearse the last step before a release: a filled-in workbook and recordings become a signed pack inside the app.

    python3 content/tools/rehearse.py /tmp/rehearsal
Then test the app with it:
    cd app && flutter test --dart-define=REHEARSAL=/tmp/rehearsal

The "Harari" is alphabet letters in order and the "voices" are a plain tone, so nothing here can be taken for real content.
"""
import math
import sys
import wave
from pathlib import Path

from openpyxl import load_workbook

import build_pack
import build_template
import sample


def record(path, peak=0.35, rate=48000, seconds=1.4, quiet=0.4):
    """A tone with silence around it, as the recording guide asks."""
    data = bytearray()
    for i in range(int(rate * seconds)):
        t = i / rate
        v = peak * math.sin(2 * math.pi * 220 * t) if quiet < t < seconds - quiet else 0
        data += int(v * (2**23 - 1)).to_bytes(3, "little", signed=True)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1), w.setsampwidth(3), w.setframerate(rate), w.writeframes(bytes(data))


def fill_in(path, only=None, draft=None):
    """Fill in and approve the workbook as the team will.

    only: the ids to approve, for a pack where most content is still missing.
    """
    fill = sample.Sample()
    wb = load_workbook(build_template.OUT / "harari-content-template.xlsx")
    for name, kind in build_pack.KINDS.items():
        ws = wb[name]
        heads = [c.value for c in ws[1]]
        for cells in ws.iter_rows(min_row=2):
            row = {h: str(c.value) for h, c in zip(heads, cells) if c.value not in (None, "")}
            if not row.get("id") or (only and row["id"] not in only) or not fill.fill(kind, row): continue
            row.update(reviewer="Rehearsal", harari_status="approved")
            # A letter that Harari does not use must not be taught.
            if kind == "letter": row["used_in_harari"] = "no" if row["family"] == "ሠ" else "yes"
            if kind == "note": row["your_note"] = "Text for the rehearsal."
            # One translation stays a draft, to prove that the app never shows it.
            if "translation_status" in heads: row["translation_status"] = "draft" if row["id"] == draft else "approved"
            for h, c in zip(heads, cells):
                if h in row and str(c.value) != row[h]: c.value = row[h]
    wb.save(path)


def make(folder, only=None):
    """Fill in the workbook, record two words and build the pack. Returns (public key, pack folder)."""
    folder = Path(folder)
    fill_in(folder / "filled.xlsx", only, draft="W0002")
    for name in ("C001/W0001_f.wav", "C002/W0002_m.wav"):
        (folder / "recordings" / name).parent.mkdir(parents=True, exist_ok=True)
        record(folder / "recordings" / name)
    (folder / "credits.txt").write_text("# Only people who ticked “Show my name”\nRehearsal Reader\nRehearsal Voice\n", "utf-8")
    public = build_pack.new_key(folder / "rehearsal.key")
    return public, build_pack.build(folder / "filled.xlsx", folder / "rehearsal.key", "2027.01.1", folder / "packs", folder / "recordings", folder / "credits.txt")[0]


if __name__ == "__main__":
    if len(sys.argv) != 2: raise SystemExit(__doc__)
    out = Path(sys.argv[1])
    if out.exists(): raise SystemExit(f"{out} exists already. Choose a new folder.")
    # A full workbook, and an early one with a handful of words from two units.
    for name, only in (("full", None), ("early", {"W0001", "W0002", "W0003", "W0061", "S0001", "A0001", "A0002", "D0001"})):
        (out / name / "app" / "assets" / "content").mkdir(parents=True)
        key, pack = make(out / name, only)
        print(build_pack.install(pack, key, out / name / "app"), "recordings and a pack are in", out / name / "app")
