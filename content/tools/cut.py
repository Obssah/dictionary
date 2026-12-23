"""Record a whole list in one go, and cut it into one file for each word.

1. The list to read:   python3 content/tools/cut.py list U01 --workbook ../harari-data/harari-content.xlsx --out ../harari-data/sessions/U01
                       makes U01.html to read from or print, and U01.tsv, which remembers the order.
2. Record. For each line: twice at normal speed, then once slowly. Be quiet for two seconds after every time.
3. Cut:                python3 content/tools/cut.py cut session.wav ../harari-data/sessions/U01.tsv --speaker C001 --voice f --recordings ../harari-data/recordings
4. Listen to every file on the page it makes, with the text in front of you.

If the recording is out of step with the list, nothing is cut. The tool then writes a label file. Open the recording and the
labels in Audacity (File, Import, Labels), correct them, export them, and run step 3 again with --labels FILE.
Labels: “W0001” is the one to use, “W0001 slow” the slow one. Every other label is left out.
"""
import argparse
import array
import csv
import html
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import audio
import build_pack
import validate
from validate import few

RATE, FRAME = 8000, 80  # To look for silence: 10 milliseconds at a time.
PAUSE = 0.9  # A longer silence ends one time and begins the next. Shorter ones are inside a sentence.
CLICK = 0.08  # Shorter than any word: a click of the mouse or the lips.
BEFORE, AFTER = 0.35, 0.45  # Silence kept around a word.


def chosen(what, workbook):
    """The approved rows of a unit, a sheet, or ids such as W0001-W0010,S0003."""
    published = [r for r in build_pack.rows_to_publish(workbook) if r["id"][0] in "WSVGADP" and r.get("used_in_harari") != "no"]
    letters, found = {s.casefold(): p for s, p in validate.PREFIX.items()}, []
    for part in (p.strip() for p in what.split(",")):
        first, _, last = part.upper().partition("-")
        if re.fullmatch(r"U\d\d", part.upper()): some = [r for r in published if r.get("unit") == part.upper()]
        elif part.casefold() in letters: some = [r for r in published if r["id"][0] == letters[part.casefold()]]
        elif re.fullmatch(r"[A-Z]\d{4}", first): some = [r for r in published if first <= r["id"] <= (last or first) and r["id"][0] == first[0]]
        else: raise ValueError(f"“{part}” is not a unit such as U01, a sheet such as Alphabet, or an id such as W0001")
        if not some: raise ValueError(f"No approved rows in “{part}”. Only approved rows are recorded")
        found += [r for r in some if r not in found]
    return found


def write_list(rows, out):
    out = Path(out)
    out.parent.mkdir(parents=True, exist_ok=True)
    lines = [(r["id"], r.get("harari_ethiopic") or r.get("letter", ""), r.get("harari_latin", ""), r.get("english") or r.get("literal_meaning") or r.get("sound", "")) for r in rows]
    with open(out.with_suffix(".tsv"), "w", encoding="utf-8", newline="") as f: csv.writer(f, delimiter="\t", lineterminator="\n").writerows(lines)
    body = "".join(f'<tr><td>{n}</td><td><b lang="har">{html.escape(e)}</b><span>{html.escape(l)}</span></td><td>{html.escape(m)}</td><td>{i}</td></tr>' for n, (i, e, l, m) in enumerate(lines, 1))
    out.with_suffix(".html").write_text(page(f"To read aloud: {out.stem}", f"""<ol class="how"><li>Say each line <b>twice</b> as you would to a friend, then <b>once slowly</b>.</li><li>After <b>every</b> time, be quiet while you count to two.</li>
<li>A mistake? Be quiet, and say it again. Tell the person who records, so they can note the number.</li></ol><table>{body}</table>"""), "utf-8")
    return len(lines)


def page(title, body): return f"""<!DOCTYPE html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>{html.escape(title)}</title>
<style>body{{font:18px/1.5 "Noto Sans","Noto Sans Ethiopic",sans-serif;max-width:60rem;margin:2rem auto;padding:0 1rem;color:#1c1b17}}table{{border-collapse:collapse;width:100%}}tr{{break-inside:avoid;border-bottom:1px solid #dedacf}}
td{{padding:.6rem .5rem;vertical-align:middle}}td:first-child,td:last-child{{color:#6b665a;font-size:.8em}}td b{{font-size:1.7em;font-weight:600;display:block}}td span{{display:block}}audio{{height:2.2rem;width:13rem;max-width:100%;display:block;margin:.2rem 0}}.how b{{font-size:1em}}</style>
<h1>{html.escape(title)}</h1>{body}</html>"""


def read_list(path):
    with open(path, encoding="utf-8", newline="") as f: rows = [r for r in csv.reader(f, delimiter="\t") if r]
    if not rows or any(len(r) != 4 or not re.fullmatch(r"[A-Z]\d{4}", r[0]) for r in rows): raise ValueError(f"{path} is not a list from “cut.py list”")
    return rows


def ffmpeg(*command):
    done = subprocess.run(["ffmpeg", "-v", "error", "-nostdin", *map(str, command)], capture_output=True)
    if done.returncode: raise ValueError(f"ffmpeg cannot read this: {done.stderr.decode(errors='replace').strip()[:300]}")
    return done.stdout


def levels(path):
    """How loud every 10 milliseconds are, in decibels."""
    # Below 90 Hz there is no speech, but there are lorries and fridges.
    samples = array.array("h", ffmpeg("-i", path, "-af", "highpass=f=90", "-ac", "1", "-ar", RATE, "-f", "s16le", "-"))
    if sys.byteorder == "big": samples.byteswap()
    return [20 * math.log10(max(math.sqrt(sum(s * s for s in samples[i:i + FRAME]) / FRAME) / 32768, 1e-4)) for i in range(0, len(samples) - FRAME + 1, FRAME)]


def sounds(loud, pause=PAUSE):
    """Every time somebody spoke, as (start, end) in seconds."""
    ordered = sorted(loud)
    if not ordered: raise ValueError("The recording is empty")
    # Quiet is what most silences are like, and speech is what the loud parts are like.
    quiet, speech = ordered[len(ordered) // 5], ordered[int(len(ordered) * 0.97)]
    if speech - quiet < 20: raise ValueError(f"The voice is only {speech - quiet:.0f} dB louder than the room. Record again in a quieter place, or closer to the microphone")
    limit, step = quiet + max(8, (speech - quiet) * 0.3), FRAME / RATE
    runs = []
    for n, level in enumerate(loud):
        if level < limit: continue
        if runs and n - runs[-1][1] <= 0.25 / step: runs[-1][1] = n + 1
        else: runs.append([n, n + 1])
    # Clicks go before the pieces are joined, or a click between two words would make one of them.
    runs = [r for r in runs if (r[1] - r[0]) * step >= CLICK]
    joined = []
    for a, b in runs:
        if joined and (a - joined[-1][1]) * step < pause: joined[-1][1] = b
        else: joined.append([a, b])
    return [(a * step, b * step) for a, b in joined]


def in_step(ids, found):
    """What does not fit between the list and the recording. The slow one tells: it is the longest of its three."""
    problems = []
    if len(found) != 3 * len(ids): problems.append(f"The list has {len(ids)} lines, so {3 * len(ids)} sounds are expected. The recording has {len(found)}")
    for n, i in enumerate(ids):
        lengths = [b - a for a, b in found[3 * n:3 * n + 3]]
        if len(lengths) == 3 and lengths[2] <= max(lengths[:2]):
            at = found[3 * n][0]
            problems.append(f"At {int(at // 60)}:{at % 60:04.1f} or a little before, the order is lost: where {i} should be, the third sound is not the slow one")
            if len(found) != 3 * len(ids): break  # After the first slip, everything is out of step.
    return problems


def label(ids, found):
    names = [n for i in ids for n in (f"{i} first", i, f"{i} slow")]
    return [(a, b, names[n] if n < len(names) else "extra") for n, (a, b) in enumerate(found)]


def write_labels(path, labels): Path(path).write_text("".join(f"{a:.3f}\t{b:.3f}\t{name}\n" for a, b, name in labels), "utf-8")


def read_labels(path, ids):
    labels, problems, seen = [], [], set()
    for n, line in enumerate(Path(path).read_text("utf-8-sig").splitlines(), 1):
        if not line.strip() or line.startswith("\\"): continue  # Audacity puts a second line for frequencies.
        try: a, b, name = line.split("\t", 2); a, b = float(a.replace(",", ".")), float(b.replace(",", "."))
        except ValueError: problems.append(f"Line {n}: “{line}” should be start, end and name, with tabs between them"); continue
        name = " ".join(name.split())
        if m := re.fullmatch(r"([A-Za-z]\d{4})( slow| first)?", name, re.I):
            name = m[1].upper() + (m[2] or "").lower()
            if m[1].upper() not in ids: problems.append(f"Line {n}: {m[1]} is not in the list")
            if name in seen: problems.append(f"Line {n}: “{name}” is there twice. Keep one")
            if b <= a: problems.append(f"Line {n}: “{name}” has no length. Draw it over the whole word")
            seen.add(name)
        labels.append((a, b, name))
    if problems: raise ValueError("\n".join(problems))
    return labels


def cut_one(session, a, b, target, end):
    """One word, made as loud as the guide asks. Returns what is wrong with it."""
    a, length = max(0, a - BEFORE), min(b + AFTER, end) - max(0, a - BEFORE)
    piece = ["-ss", f"{a:.3f}", "-t", f"{length:.3f}", "-i", session, "-ac", "1", "-ar", "48000"]
    raw = array.array("i", ffmpeg(*piece, "-f", "s32le", "-"))
    if sys.byteorder == "big": raw.byteswap()
    peak = audio.decibels(max(map(abs, raw), default=0) / 2**31)
    if peak > -0.2: return "too loud when it was recorded, so it crackles"
    if peak < -36: return f"too quiet when it was recorded (peak {peak:.0f} dB)"
    ffmpeg(*piece, "-af", f"volume={-6 - peak:.2f}dB,afade=t=in:d=0.02,afade=t=out:st={max(0, length - 0.02):.3f}:d=0.02", "-map_metadata", "-1", "-c:a", "pcm_s24le", "-y", target)
    return "; ".join(p.split(": ", 1)[1] for p in audio.check(target))


def listening(rows, folder, voice, out):
    """A page to hear every new file with its text."""
    here, body = Path(out).resolve().parent, ""
    for n, (i, ethiopic, latin, meaning) in enumerate(rows, 1):
        files = [f for f in (folder / f"{i}_{voice}.wav", folder / f"{i}_{voice}_slow.wav") if f.exists()]
        play = "".join(f'<audio controls preload="none" src="{html.escape(Path(os.path.relpath(f.resolve(), here)).as_posix())}"></audio>' for f in files) or "no file"
        body += f'<tr><td>{n}</td><td><b lang="har">{html.escape(ethiopic)}</b><span>{html.escape(latin)}</span></td><td>{html.escape(meaning)}</td><td>{play}</td><td>{i}</td></tr>'
    Path(out).write_text(page(f"Listen: {folder.name}, {Path(out).stem}", f"<p>Is it the right word, clear, and whole? Normal speed is above, slow below. Write down the ids that are wrong.</p><table>{body}</table>"), "utf-8")


def cut(session, listed, speaker, voice, recordings, labels=None, pause=PAUSE, replace=False):
    """Returns (files written, what must be recorded again, what to know). Raises ValueError, and then writes only the labels."""
    session, rows, folder = Path(session), read_list(listed), Path(recordings) / speaker
    if not audio.CONSENT.fullmatch(speaker): raise ValueError("The speaker is the number of the consent form, such as C001. No recording without one")
    if voice not in ("f", "m"): raise ValueError("The voice is f or m")
    if not session.is_file(): raise ValueError(f"{session} does not exist")
    if Path(recordings).resolve() in session.resolve().parents: raise ValueError("Keep the long recording outside the folder “recordings”, for example in “sessions”")
    ids, notes = [r[0] for r in rows], []
    loud = levels(session)
    end = len(loud) * FRAME / RATE
    if labels: marked = read_labels(labels, ids)
    else:
        found = sounds(loud, pause)
        marked, problems = label(ids, found), in_step(ids, found)
        if problems:
            draft = session.with_suffix(".labels.txt")
            write_labels(draft, marked)
            raise ValueError("\n".join([*problems[:12], f"The labels are in {draft}. Correct them in Audacity, and run this again with --labels. The first lines of this help say how."]))
    by, jobs, again = {name: (a, b) for a, b, name in marked}, [], []
    for i in ids:
        for name, target in ((i, f"{i}_{voice}.wav"), (f"{i} slow", f"{i}_{voice}_slow.wav")):
            # The first time stands in when the second one is no good.
            tries = [by[n] for n in ((i, f"{i} first") if name == i else (name,)) if n in by]
            if tries: jobs.append((name, target, tries))
            elif name == i or not labels: again.append(f"{name}: not in the recording")
    if there := [t for _, t, _ in jobs if (folder / t).exists()]:
        if not replace: raise ValueError(f"{folder} has {few(there)} already. Add --replace to put the new ones in their place")
    with tempfile.TemporaryDirectory() as work:
        def one(job):
            name, target, tries = job
            wrong = cut_one(session, *tries[0], Path(work) / target, end)
            if wrong and tries[1:] and not cut_one(session, *tries[1], Path(work) / target, end): return name, target, "", f"{name}: the first time is used. The second: {wrong}"
            return name, target, wrong, None
        with ThreadPoolExecutor(os.cpu_count()) as pool: done = list(pool.map(one, jobs))
        good = [target for _, target, wrong, _ in done if not wrong]
        again += [f"{name}: {wrong}" for name, _, wrong, _ in done if wrong]
        notes += [note for *_, note in done if note]
        folder.mkdir(parents=True, exist_ok=True)
        for target in good: shutil.move(Path(work) / target, folder / target)
    if not labels: write_labels(session.with_suffix(".labels.txt"), marked)
    listening(rows, folder, voice, session.with_suffix(".html"))
    return good, again, notes


if __name__ == "__main__":
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parts = a.add_subparsers(dest="what", required=True)
    p = parts.add_parser("list"); p.add_argument("rows", help="U01, Alphabet, or W0001-W0010,S0003"); p.add_argument("--workbook", type=Path, required=True); p.add_argument("--out", type=Path, required=True)
    p = parts.add_parser("cut"); p.add_argument("session", type=Path); p.add_argument("list", type=Path); p.add_argument("--speaker", required=True); p.add_argument("--voice", required=True)
    p.add_argument("--recordings", type=Path, required=True); p.add_argument("--labels", type=Path); p.add_argument("--pause", type=float, default=PAUSE); p.add_argument("--replace", action="store_true")
    o = a.parse_args()
    try:
        if o.what == "list": print(f"{write_list(chosen(o.rows, o.workbook), o.out)} lines to read are in {o.out.with_suffix('.html')}.")
        else:
            good, again, notes = cut(o.session, o.list, o.speaker, o.voice, o.recordings, o.labels, o.pause, o.replace)
            print(f"{len(good)} files are in {o.recordings / o.speaker}.", *notes, sep="\n")
            if again: print("\nRecord these again:", *again, sep="\n- ")
            print(f"\nNow listen to every one: open {o.session.with_suffix('.html')}")
    except ValueError as e: sys.exit(f"Nothing was cut.\n{e}")
